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
    if (trimmedUrl.isEmpty || trimmedKey.isEmpty) {
      return 'Supabase URL or anon key is empty';
    }
    if (trimmedUrl.toUpperCase().contains('REPLACE') ||
        trimmedKey.toUpperCase().contains('REPLACE')) {
      return 'Supabase configuration still contains REPLACE placeholders';
    }
    final uri = Uri.tryParse(trimmedUrl);
    final host = uri?.host.toLowerCase() ?? '';
    if (uri == null ||
        !uri.isScheme('https') ||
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

  static Future<SupabaseBootstrapResult> initialize({
    required AppCheckService appCheck,
    String? url,
    String? anonKey,
  }) async {
    final resolvedUrl = url ?? AppConfig.supabaseUrl;
    final resolvedKey = anonKey ?? AppConfig.supabaseAnonKey;
    final placeholder = SupabaseConfigValidator.placeholderReason(
      url: resolvedUrl,
      anonKey: resolvedKey,
    );
    if (placeholder != null) {
      return SupabaseBootstrapResult(
        availability: SupabaseAvailability.notConfigured,
        debugMessage: placeholder,
      );
    }

    try {
      await Supabase.initialize(
        url: resolvedUrl.trim(),
        publishableKey: resolvedKey.trim(),
      );
      final activation = await appCheck.activate();
      return SupabaseBootstrapResult(
        availability: SupabaseAvailability.ready,
        appCheckNote: activation.note,
      );
    } catch (error) {
      return SupabaseBootstrapResult(
        availability: SupabaseAvailability.failed,
        debugMessage: error.toString(),
      );
    }
  }
}
