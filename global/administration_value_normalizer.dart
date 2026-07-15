/// Normalizes administration values so boolean-like values are always
/// lowercase "true" or "false" (backend and app convention).
/// Use at all ingestion points: API response, cache read, and before API update.
library;

/// Returns true if [value] is a boolean or string "true"/"false" (any case).
bool isBooleanLikeAdministrationValue(dynamic value) {
  if (value == null) return false;
  if (value is bool) return true;
  final s = value.toString().trim().toLowerCase();
  return s == 'true' || s == 'false';
}

/// Normalizes [value] for administrations: if it's boolean-like, returns
/// lowercase "true" or "false"; otherwise returns [value] as string (unchanged).
String normalizeAdministrationValue(dynamic value) {
  if (value == null) return '';
  if (value is bool) return value ? 'true' : 'false';
  final s = value.toString().trim();
  final lower = s.toLowerCase();
  if (lower == 'true' || lower == 'false') return lower;
  return s;
}

/// Normalizes an administration map in-place: ensures [administrationValue]
/// and [value] (cache key) are lowercase "true"/"false" when boolean-like.
/// Accepts both camelCase and snake_case value keys.
/// Returns the same [map] for chaining.
Map<String, dynamic> normalizeAdministrationMap(Map<String, dynamic> map) {
  final valueKey = map.containsKey('administrationValue')
      ? 'administrationValue'
      : (map.containsKey('administration_value') ? 'administration_value' : null);
  final altKey = map.containsKey('value') ? 'value' : null;

  if (valueKey != null) {
    final v = map[valueKey];
    if (isBooleanLikeAdministrationValue(v)) {
      map[valueKey] = normalizeAdministrationValue(v);
    }
  }
  if (altKey != null && altKey != valueKey) {
    final v = map[altKey];
    if (isBooleanLikeAdministrationValue(v)) {
      map[altKey] = normalizeAdministrationValue(v);
    }
  }
  return map;
}

/// Normalizes a list of administration maps in-place.
void normalizeAdministrationList(List<dynamic> list) {
  for (final e in list) {
    if (e is Map<String, dynamic>) normalizeAdministrationMap(e);
  }
}
