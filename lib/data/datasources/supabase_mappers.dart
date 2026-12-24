/// Helpers converting between Postgres snake_case rows and the camelCase map
/// contract expected by the domain models.
///
/// Models stay independent of the database layer: repositories hand them maps
/// converted with [rowToCamel], while writes convert whitelisted fields with
/// [mapToRow].
Map<String, dynamic> rowToCamel(Map<String, dynamic> row) {
  return <String, dynamic>{
    for (final entry in row.entries)
      _camelKey(entry.key): _convertValue(entry.value, toCamel: true),
  };
}

Map<String, dynamic> mapToRow(Map<String, dynamic> map) {
  return <String, dynamic>{
    for (final entry in map.entries)
      _snakeKey(entry.key): _convertValue(entry.value, toCamel: false),
  };
}

Object? _convertValue(Object? value, {required bool toCamel}) {
  if (value is Map) {
    final map = value.map(
      (key, item) => MapEntry<String, dynamic>(key.toString(), item),
    );
    return toCamel ? rowToCamel(map) : mapToRow(map);
  }
  if (value is List) {
    return value.map((item) => _convertValue(item, toCamel: toCamel)).toList();
  }
  return value;
}

String _camelKey(String key) {
  if (!key.contains('_')) return key;
  final parts = key.split('_');
  final buffer = StringBuffer(parts.first);
  for (final part in parts.skip(1)) {
    if (part.isEmpty) continue;
    buffer
      ..write(part[0].toUpperCase())
      ..write(part.substring(1));
  }
  return buffer.toString();
}

String _snakeKey(String key) {
  if (key.contains('_')) return key;
  final buffer = StringBuffer();
  for (var i = 0; i < key.length; i++) {
    final char = key[i];
    final upper = char.toUpperCase() == char && char.toLowerCase() != char;
    if (upper && i > 0) buffer.write('_');
    buffer.write(char.toLowerCase());
  }
  return buffer.toString();
}

/// List rows returned by PostgREST, converted to camelCase maps.
List<Map<String, dynamic>> rowsToCamel(List<dynamic> rows) {
  return rows
      .whereType<Map>()
      .map(
        (row) => rowToCamel(
          row.map((key, value) => MapEntry<String, dynamic>('$key', value)),
        ),
      )
      .toList(growable: false);
}
