import '../../core/localization/app_localizations.dart';

/// Parses timestamp values returned by Postgres/Supabase into `DateTime`.
DateTime? parseFirestoreDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  if (value is int) {
    return DateTime.fromMillisecondsSinceEpoch(value);
  }
  try {
    final dynamic dynamicValue = value;
    final converted = dynamicValue.toDate();
    if (converted is DateTime) return converted;
  } catch (_) {
    // Not a timestamp-like object; fall through.
  }
  return null;
}

String? parseNullableString(Object? value) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return null;
}

int parseInt(Object? value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

double? parseNullableDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

bool parseBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true';
  return fallback;
}

List<String> parseStringList(Object? value) {
  if (value is List) {
    return value
        .whereType<Object?>()
        .map((item) => item?.toString().trim() ?? '')
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
  return const <String>[];
}

Map<String, dynamic> parseMap(Object? value) {
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
  return const <String, dynamic>{};
}

/// Preferred language is stored as a stable ISO code.
String languageCode(AppLanguage? language) =>
    language?.code ?? AppLanguage.english.code;

AppLanguage parseLanguage(Object? value) {
  if (value is AppLanguage) return value;
  if (value is String) return AppLanguage.fromCode(value);
  return AppLanguage.english;
}
