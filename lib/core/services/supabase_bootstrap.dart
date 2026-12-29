import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import 'app_check_service.dart';

enum SupabaseAvailability { ready, notConfigured, failed }

class SupabaseBootstrapResult {
  const SupabaseBootstrapResult({
    required this.availability,
    this.debugMessage,
    this.appCheckNote,
  });

  final SupabaseAvailability availability;
  final String? debugMessage;
  final String? appCheckNote;

  bool get isReady => availability == SupabaseAvailability.ready;
  bool get isNotConfigured =>
      availability == SupabaseAvailability.notConfigured;
  bool get isFailed => availability == SupabaseAvailability.failed;
}

/// Pure validation so tests can prove placeholder configuration fails closed
/// without initializing Supabase.
class SupabaseConfigValidator {
  const SupabaseConfigValidator._();

  static String? placeholderReason({
    required String url,
    required String anonKey,
  }) {
    final trimmedUrl = url.trim();
    final trimmedKey = anonKey.trim();
    if (trimmedUrl.isEmpty && trimmedKey.isEmpty) {
      return 'Supabase URL and anon key are empty';
    }
    if (trimmedUrl.isEmpty) {
      return 'Supabase URL is empty';
    }
    if (trimmedKey.isEmpty) {
      return 'Supabase anon key is empty';
    }
    final upperUrl = trimmedUrl.toUpperCase();
    final upperKey = trimmedKey.toUpperCase();
    if (upperUrl.contains('REPLACE') ||
        upperKey.contains('REPLACE') ||
        upperUrl.contains('YOUR_PROJECT') ||
        upperUrl.contains('YOUR-PROJECT') ||
        upperUrl.contains('<') ||
        upperUrl.contains('>') ||
        upperKey.contains('YOUR_') ||
        upperKey.contains('<') ||
        upperKey.contains('>')) {
      return 'Supabase configuration still contains placeholder values';
    }
    if (upperKey.startsWith('SB_SECRET_') ||
        upperKey.startsWith('SERVICE_ROLE')) {
      return 'Never ship the Supabase service_role/secret key in the app';
    }
    final uri = Uri.tryParse(trimmedUrl);
    final host = uri?.host.toLowerCase() ?? '';
    if (uri == null ||
        !uri.isScheme('https') ||
        host.isEmpty ||
        !host.endsWith('.supabase.co') ||
        host == '.supabase.co') {
      return 'Supabase URL is malformed';
    }
    if (!_looksLikeKey(trimmedKey)) {
      return 'Supabase anon key is malformed';
    }
    return null;
  }

  static bool _looksLikeKey(String key) {
    // Newer Supabase projects issue `sb_publishable_...` keys; older projects
    // issue a JWT-shaped anon key with three base64url segments.
    if (key.startsWith('sb_publishable_')) {
      return key.length > 'sb_publishable_'.length;
    }
    final parts = key.split('.');
    if (parts.length != 3 || parts.any((part) => part.isEmpty)) return false;
    final base64Url = RegExp(r'^[A-Za-z0-9_-]+$');
    return parts.every(base64Url.hasMatch) && key.length >= 40;
  }
}

class SupabaseBootstrap {
  const SupabaseBootstrap._();

  static Future<SupabaseBootstrapResult>? _initialization;
  static String? _pendingUrl;
  static String? _pendingKey;

  /// Initializes Supabase once for the lifetime of the isolate. Repeated calls
  /// with the same resolved configuration return the original result instead
  /// of re-initializing the SDK.
  static Future<SupabaseBootstrapResult> initialize({
    required AppCheckService appCheck,
    String? url,
    String? anonKey,
  }) {
    final resolvedUrl = (url ?? AppConfig.supabaseUrl).trim();
    final resolvedKey = (anonKey ?? AppConfig.supabaseAnonKey).trim();
    if (_initialization != null &&
        _pendingUrl == resolvedUrl &&
        _pendingKey == resolvedKey) {
      return _initialization!;
    }
    _pendingUrl = resolvedUrl;
    _pendingKey = resolvedKey;
    final future = _initialize(
      appCheck: appCheck,
      resolvedUrl: resolvedUrl,
      resolvedKey: resolvedKey,
    );
    _initialization = future;
    return future;
  }

  static Future<SupabaseBootstrapResult> _initialize({
    required AppCheckService appCheck,
    required String resolvedUrl,
    required String resolvedKey,
  }) async {
    final placeholder = SupabaseConfigValidator.placeholderReason(
      url: resolvedUrl,
      anonKey: resolvedKey,
    );
    if (placeholder != null) {
      debugPrint('[MGARH] Supabase not configured: $placeholder');
      return SupabaseBootstrapResult(
        availability: SupabaseAvailability.notConfigured,
        debugMessage: placeholder,
      );
    }

    try {
      await Supabase.initialize(url: resolvedUrl, publishableKey: resolvedKey);
      final activation = await appCheck.activate();
      debugPrint(
        '[MGARH] Supabase initialized (host: ${Uri.parse(resolvedUrl).host})',
      );
      return SupabaseBootstrapResult(
        availability: SupabaseAvailability.ready,
        appCheckNote: activation.note,
      );
    } catch (error) {
      final sanitized = _sanitize(error.toString(), resolvedKey);
      debugPrint('[MGARH] Supabase initialization failed: $sanitized');
      return SupabaseBootstrapResult(
        availability: SupabaseAvailability.failed,
        debugMessage: sanitized,
      );
    }
  }

  static String _sanitize(String message, String secret) {
    var sanitized = message;
    if (secret.isNotEmpty) {
      sanitized = sanitized.replaceAll(secret, '[redacted]');
    }
    return sanitized;
  }
}
