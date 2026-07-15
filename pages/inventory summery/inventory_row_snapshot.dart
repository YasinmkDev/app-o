import '../../global/global_vars.dart';

double inventoryToDouble(dynamic value, {double fallback = 0.0}) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

/// Display fields for one API balance row (item joined from globals).
class InventoryRowSnapshot {
  InventoryRowSnapshot({
    required this.barcode,
    required this.category,
    required this.name,
    required this.status,
    required this.quantity,
    required this.description,
    required this.matrix,
    required this.minStock,
    required this.maxStock,
  });

  final String barcode;
  final String category;
  final String name;
  final String status;
  final double quantity;
  final String description;
  final String matrix;
  final String minStock;
  final String maxStock;

  factory InventoryRowSnapshot.fromBalance(dynamic balance) {
    final inv = balance as Map;
    final itemMap = items.firstWhere(
      (e) => e['item_id'] == inv['itemId'],
      orElse: () => <String, dynamic>{},
    );
    final categoryMap = categories.firstWhere(
      (e) => e['menu_category_id'] == itemMap['menu_category_id'],
      orElse: () => <String, dynamic>{},
    );
    final matrixMap = matrixes.firstWhere(
      (e) => e['item_id'] == itemMap['item_id'],
      orElse: () => <String, dynamic>{},
    );
    final b = inventoryToDouble(inv['balance']);
    final stockMin = inventoryToDouble(itemMap['stockmin']);
    final stockMax = inventoryToDouble(itemMap['stockmax']);
    final status = b > stockMax
        ? 'Stock Overload'
        : b < 0
            ? 'Below Zero'
            : b > stockMin
                ? 'Below Minimum'
                : b == 0
                    ? 'Out Of Stock'
                    : 'Stock Ok';
    return InventoryRowSnapshot(
      barcode: (itemMap['barcode'] ?? '').toString(),
      category: (categoryMap['categoryName'] ?? '').toString(),
      name: (itemMap['name'] ?? '').toString(),
      status: status,
      quantity: b,
      description: (itemMap['description'] ?? '').toString(),
      matrix: matrixMap.isNotEmpty
          ? (matrixMap['matrix_atributes_name'] ?? '').toString()
          : '',
      minStock: itemMap.isNotEmpty ? itemMap['stockmin'].toString() : '',
      maxStock: itemMap.isNotEmpty ? itemMap['stockmax'].toString() : '',
    );
  }
}
