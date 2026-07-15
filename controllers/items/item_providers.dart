import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/item.dart';

import '../../repositories/items and modifiers/items_repository.dart';

// Repository provider
final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  return ItemRepository();
});

// Add product notifier
class AddProductNotifier extends AsyncNotifier<Map<String, dynamic>?> {
  @override
  Future<Map<String, dynamic>?> build() async {
    return null;
  }

  Future<void> addProduct(Map<String, dynamic> product) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(itemRepositoryProvider);
      final result = await repository.addProduct(product);

      // If successful and data exists, add to global items list
      if (result['isSuccessful'] == true && result['data'] != null) {
        final itemData = result['data'];
        if (itemData is Map<String, dynamic>) {
          final itemId = itemData['item_id'] ?? itemData['itemId'];
          final existingIndex = items.indexWhere(
            (i) =>
                (i is Map && (i['item_id'] == itemId || i['itemId'] == itemId)),
          );
          if (existingIndex >= 0) {
            items[existingIndex] = itemData;
          } else {
            items.add(itemData);
          }
        }
      }

      state = AsyncValue.data(result);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

final addProductProvider =
    AsyncNotifierProvider<AddProductNotifier, Map<String, dynamic>?>(() {
  return AddProductNotifier();
});

// Update product notifier
class UpdateProductNotifier extends AsyncNotifier<Map<String, dynamic>?> {
  @override
  Future<Map<String, dynamic>?> build() async {
    return null;
  }

  Future<void> updateProduct(Product product) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(itemRepositoryProvider);
      final result = await repository.updateProduct(product);

      // If successful and data exists, update in global items list
      if (result['isSuccessful'] == true && result['data'] != null) {
        final itemData = result['data'];
        if (itemData is Map<String, dynamic>) {
          final itemId =
              itemData['item_id'] ?? itemData['itemId'] ?? product.itemId;
          final existingIndex = items.indexWhere(
            (i) =>
                (i is Map && (i['item_id'] == itemId || i['itemId'] == itemId)),
          );
          if (existingIndex >= 0) {
            items[existingIndex] = itemData;
          } else {
            items.add(itemData);
          }
        }
      }

      state = AsyncValue.data(result);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

final updateProductProvider =
    AsyncNotifierProvider<UpdateProductNotifier, Map<String, dynamic>?>(() {
  return UpdateProductNotifier();
});

// All items and modifiers notifier
class AllItemsNotifier extends AsyncNotifier<List<dynamic>> {
  @override
  Future<List<dynamic>> build() async {
    return await _loadItems();
  }

  Future<List<dynamic>> _loadItems() async {
    final repository = ref.read(itemRepositoryProvider);
    return await repository.getAllItems();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final items = await _loadItems();
      state = AsyncValue.data(items);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final allItemsProvider =
    AsyncNotifierProvider<AllItemsNotifier, List<dynamic>>(() {
  return AllItemsNotifier();
});

// All items and modifiers light notifier
class AllItemsLightNotifier extends AsyncNotifier<List<dynamic>> {
  @override
  Future<List<dynamic>> build() async {
    return await _loadItemsLight();
  }

  Future<List<dynamic>> _loadItemsLight() async {
    final repository = ref.read(itemRepositoryProvider);
    return await repository.getAllItemsLight();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final items = await _loadItemsLight();
      state = AsyncValue.data(items);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final allItemsLightProvider =
    AsyncNotifierProvider<AllItemsLightNotifier, List<dynamic>>(() {
  return AllItemsLightNotifier();
});

// Items from date notifier
class ItemsFromDateNotifier extends AsyncNotifier<List<dynamic>> {
  @override
  Future<List<dynamic>> build() async {
    return [];
  }

  Future<void> loadItemsFromDate(String fromDateTime) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(itemRepositoryProvider);
      final items = await repository.getAllItemsFromDate(fromDateTime);
      state = AsyncValue.data(items);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.data([]);
  }
}

final itemsFromDateProvider =
    AsyncNotifierProvider<ItemsFromDateNotifier, List<dynamic>>(() {
  return ItemsFromDateNotifier();
});
