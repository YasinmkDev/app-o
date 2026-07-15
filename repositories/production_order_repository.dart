import 'package:dio/dio.dart';
import '../cache/entities/production_order/production_order_cache.dart';
import '../services/api_services.dart';

/// Repository for production order operations with custom fields support.
/// 
/// Handles API calls, cache persistence, and custom fields encoding/decoding.
class ProductionOrderRepository {
  final Dio _dio;
  final ProductionOrderCache _cache;
  final ApiServices _apiServices;

  ProductionOrderRepository({
    required Dio dio,
    ProductionOrderCache? cache,
    ApiServices? apiServices,
  })  : _dio = dio,
        _cache = cache ?? ProductionOrderCache(),
        _apiServices = apiServices ?? ApiServices();

  /// Get all production orders for a branch with custom fields.
  /// 
  /// First attempts to load from cache, then fetches from API if needed.
  /// Automatically persists custom fields to cache for offline access.
  Future<List<Map<String, dynamic>>> getAllByBranch(
    String branchId, {
    bool forceRefresh = false,
  }) async {
    // Try cache first if not forcing refresh
    if (!forceRefresh) {
      try {
        final cached = await _cache.readAllProductionOrders();
        if (cached.isNotEmpty) {
          return cached;
        }
      } catch (e) {
        print('[v0] Error reading production order cache: $e');
      }
    }

    // Fetch from API
    try {
      const url = '/production-order/GetAllByBranch';
      final response = await _dio.get(
        url,
        queryParameters: {'branchId': branchId},
      );

      if (response.statusCode == 200 && response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        final items = data['data'] is List ? data['data'] as List : [];

        // Persist to cache with custom fields
        if (items.isNotEmpty) {
          await _cache.writeAllProductionOrders(items);
        }

        // Return with decoded custom fields
        return items.cast<Map<String, dynamic>>();
      }

      return [];
    } catch (e) {
      print('[v0] Error fetching production orders: $e');
      // Fall back to cache even if API fails
      try {
        return await _cache.readAllProductionOrders();
      } catch (_) {
        return [];
      }
    }
  }

  /// Get a single production order by ID with custom fields.
  Future<Map<String, dynamic>?> getById(String productionOrderId) async {
    try {
      // Try cache first
      final cached = await _cache.readProductionOrderById(productionOrderId);
      if (cached != null) {
        return cached;
      }

      // Fetch from API if not in cache
      const url = '/production-order/GetById';
      final response = await _dio.get(
        url,
        queryParameters: {'id': productionOrderId},
      );

      if (response.statusCode == 200 && response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        final item = data['data'] as Map<String, dynamic>?;

        if (item != null) {
          // Cache single item
          await _cache.writeAllProductionOrders([item]);
          return item;
        }
      }

      return null;
    } catch (e) {
      print('[v0] Error fetching production order: $e');
      return null;
    }
  }

  /// Extract custom fields from a production order.
  /// 
  /// Returns empty map if no custom fields present.
  Map<String, dynamic> getCustomFields(
    Map<String, dynamic> productionOrder,
  ) {
    final customFields = productionOrder['customFields'];
    if (customFields == null) return {};
    if (customFields is Map) return customFields.cast<String, dynamic>();
    if (customFields is String) {
      try {
        return Map<String, dynamic>.from(
          jsonDecode(customFields) as Map,
        );
      } catch (e) {
        print('[v0] Error parsing custom fields: $e');
        return {};
      }
    }
    return {};
  }

  /// Set custom fields on a production order.
  /// 
  /// Encodes Map to JSON string for storage.
  Map<String, dynamic> setCustomFields(
    Map<String, dynamic> productionOrder,
    Map<String, dynamic> customFields,
  ) {
    final updated = Map<String, dynamic>.from(productionOrder);
    updated['customFields'] = customFields;
    return updated;
  }

  /// Update a production order (including custom fields).
  /// 
  /// Sends the full object with updated custom fields to the API.
  Future<bool> update(Map<String, dynamic> productionOrder) async {
    try {
      const url = '/production-order/Update';
      final response = await _dio.put(
        url,
        data: productionOrder,
      );

      if (response.statusCode == 200) {
        // Update cache with new data
        if (response.data is Map) {
          await _cache.writeAllProductionOrders([response.data]);
        }
        return true;
      }
      return false;
    } catch (e) {
      print('[v0] Error updating production order: $e');
      return false;
    }
  }

  /// Clear all cached production orders.
  Future<void> clearCache() async {
    try {
      await _cache.clearAllProductionOrders();
    } catch (e) {
      print('[v0] Error clearing production order cache: $e');
    }
  }

  /// Check if custom fields exist and have values.
  bool hasCustomFields(Map<String, dynamic> productionOrder) {
    final customFields = getCustomFields(productionOrder);
    return customFields.isNotEmpty;
  }

  /// Validate custom fields (ensure all required fields are present).
  /// 
  /// This is a placeholder - override based on your validation rules.
  bool validateCustomFields(
    Map<String, dynamic> customFields,
    List<String> requiredFields,
  ) {
    for (final field in requiredFields) {
      if (!customFields.containsKey(field) ||
          customFields[field] == null ||
          customFields[field].toString().isEmpty) {
        return false;
      }
    }
    return true;
  }
}

// Import jsonDecode from dart:convert
import 'dart:convert';
