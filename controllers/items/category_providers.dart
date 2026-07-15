import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/categories/category_repository.dart';
import 'package:resturantpos/models/category.dart';

class CategoriesNotifier extends AsyncNotifier<List<dynamic>> {
  String _search = '';
  List<dynamic> _categories = [];

  void setSearch(String value) {
    _search = value;
    state = AsyncValue.data(_filterCategories());
  }

  List<dynamic> _filterCategories() {
    if (_search.isEmpty) return _categories;
    return _categories.where((category) {
      final name = (category['category_name'] ?? '').toString().toLowerCase();
      return name.contains(_search.toLowerCase());
    }).toList();
  }

  @override
  FutureOr<List<dynamic>> build() async {
    // Splash (and other flows) already fill global [categories]; avoid a duplicate API round-trip.
    if (categories.isNotEmpty) {
      _categories = List<dynamic>.from(categories);
      return _filterCategories();
    }
    final categoriesRepo = CategoryRepository();
    _categories = await categoriesRepo.getCategoriesByBranch(
      branchId,
      showPictures: true,
    );
    if (_categories.isNotEmpty) {
      categories
        ..clear()
        ..addAll(_categories);
    }
    return _filterCategories();
  }

  Future<void> refreshData() async {
    state = const AsyncValue.loading();
    try {
      final categoriesRepo = CategoryRepository();
      _categories = await categoriesRepo.getCategoriesByBranch(branchId,
          showPictures: true);
      if (_categories.isNotEmpty) {
        categories
          ..clear()
          ..addAll(_categories);
      }
      state = AsyncValue.data(_filterCategories());
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<Map<String, dynamic>> addCategory(ItemCategory category) async {
    state = const AsyncValue.loading();
    try {
      final repo = CategoryRepository();
      final result = await repo.addCategory(category);
      if (result['isSuccessful'] == true) {
        // If data exists, add to global categories list and local list
        if (result['data'] != null) {
          final categoryData = result['data'];
          if (categoryData is Map<String, dynamic>) {
            final categoryId = categoryData['category_id'] ??
                categoryData['categoryId'] ??
                category.categoryId;
            // Update in global categories list
            final globalIndex = categories.indexWhere(
              (c) => (c is Map &&
                  (c['category_id'] == categoryId ||
                      c['categoryId'] == categoryId)),
            );
            if (globalIndex >= 0) {
              categories[globalIndex] = categoryData;
            } else {
              categories.add(categoryData);
            }
            // Update in local _categories list
            final localIndex = _categories.indexWhere(
              (c) => (c is Map &&
                  (c['category_id'] == categoryId ||
                      c['categoryId'] == categoryId)),
            );
            if (localIndex >= 0) {
              _categories[localIndex] = categoryData;
            } else {
              _categories.add(categoryData);
            }
            state = AsyncValue.data(_filterCategories());
          } else {
            // Fallback: refresh if no data provided
            _categories = await repo.getCategoriesByBranch(branchId,
                showPictures: true);
            state = AsyncValue.data(_filterCategories());
          }
        } else {
          // Fallback: refresh if no data provided
          _categories =
              await repo.getCategoriesByBranch(branchId, showPictures: true);
          state = AsyncValue.data(_filterCategories());
        }
      } else {
        state = AsyncValue.error(
            Exception(result['message'] ?? 'Failed to create category'),
            StackTrace.current);
      }
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateCategory(ItemCategory category) async {
    state = const AsyncValue.loading();
    try {
      final repo = CategoryRepository();
      final result = await repo.updateCategory(category);

      if (result['isSuccessful'] == true) {
        // If data exists, update in global categories list and local list
        if (result['data'] != null) {
          final categoryData = result['data'];
          if (categoryData is Map<String, dynamic>) {
            final categoryId = categoryData['category_id'] ??
                categoryData['categoryId'] ??
                category.categoryId;
            // Update in global categories list
            final globalIndex = categories.indexWhere(
              (c) => (c is Map &&
                  (c['category_id'] == categoryId ||
                      c['categoryId'] == categoryId)),
            );
            if (globalIndex >= 0) {
              categories[globalIndex] = categoryData;
            } else {
              categories.add(categoryData);
            }
            // Update in local _categories list
            final localIndex = _categories.indexWhere(
              (c) => (c is Map &&
                  (c['category_id'] == categoryId ||
                      c['categoryId'] == categoryId)),
            );
            if (localIndex >= 0) {
              _categories[localIndex] = categoryData;
            } else {
              _categories.add(categoryData);
            }
            state = AsyncValue.data(_filterCategories());
          } else {
            // Fallback: refresh if no data provided
            _categories = await repo.getCategoriesByBranch(branchId,
                showPictures: true);
            state = AsyncValue.data(_filterCategories());
          }
        } else {
          // Fallback: refresh if no data provided
          _categories =
              await repo.getCategoriesByBranch(branchId, showPictures: true);
          state = AsyncValue.data(_filterCategories());
        }
      } else {
        state = AsyncValue.error(
            Exception(result['message'] ?? 'Failed to update category'),
            StackTrace.current);
      }
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    state = const AsyncValue.loading();
    try {
      final repo = CategoryRepository();
      final result = await repo.deleteCategory(categoryId);

      if (result['isSuccessful'] == true) {
        // Refresh the category list after successful deletion
        _categories =
            await repo.getCategoriesByBranch(branchId, showPictures: true);
        state = AsyncValue.data(_filterCategories());
      } else {
        state = AsyncValue.error(
            Exception(result['message'] ?? 'Failed to delete category'),
            StackTrace.current);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final categoriesProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<dynamic>>(() {
  return CategoriesNotifier();
});
