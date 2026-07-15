/// Normalizes `/tax/GetAll` (and similar) map shapes used across POS.
abstract final class TaxListHelpers {
  static String taxIdOf(Map<dynamic, dynamic> m) {
    return (m['taxId'] ?? m['tax_id'] ?? '').toString();
  }

  static double percentOf(Map<dynamic, dynamic> m) {
    final v = m['taxValue'] ??
        m['tax_value'] ??
        m['value'] ??
        m['tax'] ??
        m['rate'];
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  /// Primary label for dropdown rows.
  static String nameOf(Map<dynamic, dynamic> m) {
    return (m['taxName'] ?? m['tax_name'] ?? m['name'] ?? '').toString();
  }

  static String menuLabel(Map<dynamic, dynamic> m) {
    final n = nameOf(m);
    if (n.isNotEmpty) return n;
    final id = taxIdOf(m);
    return id.isEmpty ? '—' : id;
  }
}
