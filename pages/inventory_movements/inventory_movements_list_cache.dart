/// In-memory snapshot so [InventoryMovementsListPage] does not refetch on every revisit.
abstract final class InventoryMovementsListCache {
  static String? _branchId;
  static List<Map<String, dynamic>>? _items;

  static bool matches(String branchId) {
    if (_branchId == null || _items == null || branchId.isEmpty) {
      return false;
    }
    return _branchId == branchId;
  }

  static List<Map<String, dynamic>> snapshot() =>
      _items!.map((e) => Map<String, dynamic>.from(e)).toList();

  static void put(String branchId, List<Map<String, dynamic>> items) {
    _branchId = branchId;
    _items = items.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static void clear() {
    _branchId = null;
    _items = null;
  }
}
