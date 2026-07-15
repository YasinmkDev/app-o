import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/models/item.dart';

/// Modifiers embedded on [product] from the menu API (no GetModifiersByItemId needed).
List<dynamic> embeddedModifiersFromProduct(Product product) {
  final raw = product.modifiers;
  if (raw == null || raw.isEmpty) return [];
  return raw.map<dynamic>((e) {
    if (e is Map) {
      return Map<String, dynamic>.from(
          e.map((k, v) => MapEntry(k.toString(), v)));
    }
    return e;
  }).toList();
}

/// Backend / flags say the item uses modifiers but the list might still be loaded via API.
bool productRequestsModifiersFromApi(Product product) {
  return product.hasModifiers == true || product.useModifier == true;
}

/// Catalog map from menu API (same keys as [Product.fromJson] for modifier flags).
bool itemMapRequestsModifiersFromApi(Map<String, dynamic> map) {
  final hm = map['hasModifiers'] ?? map['use_modifiers'] ?? map['useModifier'];
  if (hm is bool) return hm;
  final s = hm?.toString().trim().toLowerCase();
  return s == 'true' || s == '1';
}

/// Seeds the global modifier cache when embedded data exists (for inline / drag-drop zone).
/// Returns the same list for immediate use in dialogs.
List<dynamic> modifiersForProductSyncOrEmpty(Product product) {
  final embedded = embeddedModifiersFromProduct(product);
  if (embedded.isNotEmpty) {
    seedModifiersCacheForItem(product.itemId, embedded);
  }
  return embedded;
}

/// Prefer embedded modifiers; fall back to [loadModifiersForItem] when flags say modifiers exist but list is empty.
Future<List<dynamic>> resolveModifiersForProduct(Product product) async {
  final embedded = modifiersForProductSyncOrEmpty(product);
  if (embedded.isNotEmpty) return embedded;
  if (productRequestsModifiersFromApi(product)) {
    return loadModifiersForItem(product.itemId);
  }
  return [];
}
