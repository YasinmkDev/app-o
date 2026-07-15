import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../constants.dart';
import '../../global/global_vars.dart';
import '../../models/order_line.dart';
import '../../services/dio_services/dio_client.dart';
import '../../services/log_service.dart';

/// Repository responsible for all order-related API operations.
///
/// This repository centralizes all order API calls, following the repository pattern
/// used throughout the codebase. It wraps the existing functions from `api_services.dart`
/// to provide a clean, well-organized interface for order operations.
class OrderRepository {
  final DioClient _dio = DioClient();

  /// Helper function to create query parameters (removes null values and adds companyId)
  Map<String, dynamic> _q(Map<String, dynamic> map) {
    final result = <String, dynamic>{...map};
    result.removeWhere((k, v) => v == null);
    result['companyId'] = defaultCompany?["companyId"] ?? nullId;
    return result;
  }

  /// Helper function to create request body (for readability)
  dynamic _body(dynamic mapOrList) => mapOrList;

  /// Helper to parse JSON response
  T _asJson<T>(dynamic data) {
    if (data is T) return data;
    if (data is String && data.isNotEmpty) {
      try {
        return jsonDecode(data) as T;
      } catch (e) {
        throw FormatException('Invalid JSON response from server: $data');
      }
    }
    return data as T;
  }

  /// Helper to save logs
  Future<void> _saveLog(String level, String msg, Object e) =>
      LogService().log(level, msg, stackTrace: e.toString());

  // ============================================================================
  // ORDER OPERATIONS
  // ============================================================================

  /// Creates a new order and returns the created orderId.
  ///
  /// [saleEmployeeId] - ID of the employee making the sale
  /// [branchId] - ID of the branch
  /// [stationId] - ID of the station/terminal
  /// [userId] - ID of the user
  /// [customerId] - ID of the customer (can be nullId)
  /// [orderType] - Type of order
  /// [positionEntryId] - ID of the position entry (can be nullId)
  ///
  /// Returns the orderId if successful, null otherwise.
  Future<String?> createOrder({
    required String saleEmployeeId,
    required String branchId,
    required String stationId,
    required String userId,
    required String customerId,
    required dynamic orderType,
    required dynamic positionEntryId,
    String? note
  }) async {
    print({
      'saleEmployeeId': saleEmployeeId,
      'branchId': branchId,
      'stationId': stationId,
      'userId': userId,
      "companyId":signedBranch?["companyId"]??defaultCompany?["company"]??nullId,
      'customerId': customerId,
      'orderType': orderType,
      'note': note??"",
      'positionEntryId': positionEntryId,
    });
    final url = '/sale-orders/AddNewOrder';
    try {
      final r = await _dio.post(url,
          queryParameters: ({
            'saleEmployeeId': saleEmployeeId,
            'branchId': branchId,
            "companyId":signedBranch?["companyId"]??defaultCompany?["companyId"]??nullId,
            'stationId': stationId,
            'customerId': customerId,
            'positionEntryId': positionEntryId,
            'userId': userId,
            'note': note??"",
            'orderType': orderType,
          }));
      final m = _asJson<Map<String, dynamic>>(r.data);
      print(m);
      if (m['isSuccessful'] == true) {
        orderNo = (m['data']?['order_no'])?.toString();
        return m['data']?['order_id'];
      }
      throw Exception(
          'AddNewOrder failed report error to Cizaro support please ${m}');
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Cancels an order by orderId.
  Future<void> cancelOrder(dynamic orderId) async {
    final url = '/sale-orders/CancelOrder';
    try {
      await _dio.post(url, queryParameters: _q({'orderId': orderId}));
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Holds an order by orderId.
  Future<dynamic> holdOrder(String orderId) async {
    final url = '/sale-orders/HoldOrder';
    try {
      final r = await _dio.post(url, queryParameters: _q({'orderId': orderId}));
      return r.data;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Updates an order status.
  ///
  /// [orderId] - ID of the order
  /// [statusId] - New status ID
  ///
  /// Returns a Map with:
  /// - `isSuccessful`: bool indicating if the operation was successful
  /// - `data`: Map containing the updated order data (including order_status_id)
  /// - `message`: String message from the API
  Future<Map<String, dynamic>> updateOrderStatus(
      dynamic orderId, dynamic statusId) async {
    final url = '/sale-orders/UpdateOrderStatus';
    try {
      final r = await _dio.post(url,
          queryParameters: _q({
            'orderId': orderId,
            'employeeId': signedUser?.employeeId ?? nullId,
            "orderStatusId": statusId
          }));
      print(r.data);

      // Parse response
      final responseData = r.data;
      if (responseData is Map<String, dynamic>) {
        return {
          'isSuccessful': responseData['isSuccessful'] ?? false,
          'data': responseData['data'] ?? {},
          'message': responseData['message'] ?? '',
        };
      }

      // Fallback if response format is unexpected
      return {
        'isSuccessful': r.statusCode == 200,
        'data': {},
        'message': 'Order status updated',
      };
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Updates an order with the provided data.
  ///
  /// [orderData] - Map containing order data to update
  ///
  /// Returns the HTTP status code.
  Future<int> updateOrder(Map<String, dynamic> orderData) async {
    final url = '/sale-orders/editorder';
    try {
      final r = await _dio.put(url, data: _body(orderData));
      return r.statusCode ?? 200;
    } catch (e) {
      await _saveLog('ERROR', 'PUT $url', e);
      rethrow;
    }
  }

  /// Gets the last order for a position and status.
  ///
  /// [positionId] - ID of the position
  /// [statusId] - Status ID to filter by
  /// [context] - BuildContext (kept for compatibility with existing code)
  ///
  /// Returns the order data as a Map.
  Future<Map?> getLastOrderOfPosition(
      dynamic positionId, dynamic statusId, BuildContext context) async {
    final url = '/sale-orders/GetByPositionAndStatus';
    try {
      final r = await _dio.get(url,
          queryParameters: _q({
            'positionEntryId': positionId,
            'statusIds': '0',
            'showLines': true,
            'showPaymentOrder': false,
            'getLast': false,
          }));
      final m = _asJson<Map<String, dynamic>>(r.data);
      return m;
    } catch (e) {
      await _saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  // ============================================================================
  // ORDER LINE OPERATIONS
  // ============================================================================

  /// Saves an order line to the database and returns the generated orderLineId.
  ///
  /// [orderLine] - The OrderLine to save
  ///
  /// Returns the orderLineId if successful, null otherwise.
  Future<String?> saveOrderLine(OrderLine orderLine) async {
    final url = '/sale-orders/AddNewOrderLine';
    final matrixId = orderLine.matrix != null
        ? orderLine.matrix!['r_item_matrix_id']
        : nullId;
    final b = {
      'orderId': orderLine.orderId,
      'itemId': orderLine.itemId,
      'matrixId': matrixId,
      'discountId': nullId,
      'inventoryListId': selectedInventory?['inventoryListId'] ?? nullId,
      'mixMatchId': orderLine.mixMatchId ?? nullId,
      'quantity': orderLine.quantity,
      'customerSplit': orderLine.customerSplit ?? 'Guest-1',
      'isMixMatch': orderLine.isCombo ?? false,
      'validateInventory': false,
      'hasSpecialPrice': false,
    };
    print(b);
    try {
      final r = await _dio.post(url, data: _body(b));
      print(r.data);
      final m = _asJson<Map<String, dynamic>>(r.data);
      return m['isSuccessful'] == true ? (m['data']?['order_lines_id']) : null;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Removes an order line by orderLineId (DEPRECATED).
  ///
  /// **DEPRECATED**: Use [removeOrderLineWithReport] instead.
  /// This method uses the incorrect endpoint path. It will be removed in v2.0.
  ///
  /// [orderLineId] - ID of the order line to remove
  /// [reason] - Reason for removal
  /// [context] - BuildContext (kept for compatibility with existing code)
  ///
  /// Returns the API response as a Map.
  @Deprecated(
    'Use removeOrderLineWithReport instead. '
    'This method uses the wrong endpoint path (/sale-orders/removeOrderLine). '
    'Migrate to removeOrderLineWithReport which uses the correct path (/sale-orders/RemoveOrderline). '
    'This method will be removed in v2.0.'
  )
  Future<Map<String, dynamic>> removeOrderLine(
      dynamic orderLineId, dynamic reason, BuildContext context) async {
    final url = '/sale-orders/removeOrderLine';
    try {
      final r = await _dio.post(url,
          queryParameters: _q({
            'orderLineId': orderLineId,
            'reason': reason,
          }));

      return r.data;
    } catch (e) {
      await _saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    }
  }

  /// Updates an order line.
  ///
  /// [orderLine] - The OrderLine with updated data
  ///
  /// Returns the HTTP status code.
  Future<int> updateOrderLine(OrderLine orderLine) async {
    final url = '/sale-orders/UpdateOrderLine';
    final b = {
      'orderLineId': orderLine.orderLineId,
      'productName': orderLine.name,
      'customerSplit': orderLine.customerSplit,
      'price': orderLine.price,
      'quantity': orderLine.quantity!.toInt(),
    };
    try {
      final r = await _dio.post(url, data: _body(b));
      return r.statusCode ?? 200;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Updates the price of an order line.
  ///
  /// [orderLineId] - ID of the order line
  /// [reason] - Reason for price change
  /// [price] - New price
  /// [productName] - Product name
  /// [quantity] - Quantity
  ///
  /// Returns the HTTP status code.
  Future<int> updateOrderLinePrice({
    required dynamic orderLineId,
    required dynamic reason,
    required dynamic price,
    required dynamic productName,
    required dynamic quantity,
  }) async {
    print({
      'orderLineId': orderLineId,
      'reason': reason,
      'price': price,
      'productName': productName,
      'quantity': quantity,
      'updateAllItemMatrixes': true,
    });
    final url = '/sale-orders/UpdateOrderLinePrice';
    try {
      final r = await _dio.post(url,
          queryParameters: ({
            'orderLineId': orderLineId,
            'reason': reason,
            'price': price,
            'productName': productName,
            'quantity': quantity,
            'updateAllItemMatrixes': true,
          }));
      return r.statusCode ?? 200;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Updates the quantity of an order line.
  ///
  /// [orderLineId] - ID of the order line
  /// [quantity] - New quantity
  /// [cancelToken] - Optional cancel token to cancel the request
  ///
  /// Returns the HTTP status code.
  Future<int> updateOrderLineQuantity(
    dynamic orderLineId,
    int quantity, {
    CancelToken? cancelToken,
  }) async {
    final url = '/sale-orders/updateOrderLineQuantity';
    try {
      final r = await _dio.post(
        url,
        queryParameters: _q({'orderLineId': orderLineId, 'quantity': quantity}),
        cancelToken: cancelToken,
      );
      return r.statusCode ?? 200;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Adds information/note to an order line.
  ///
  /// [description] - Description/note to add
  /// [orderLineId] - ID of the order line
  ///
  /// Returns the API response.
  Future<dynamic> addOrderLineInfo(
      dynamic description, dynamic orderLineId) async {
    final url = '/sale-orders/AddInfo';
    try {
      final r = await _dio.post(url,
          data: _body({
            'orderLineId': orderLineId,
            'description': description,
          }));
      return r.data;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  // ============================================================================
  // MODIFIER OPERATIONS
  // ============================================================================

  /// Adds a modifier to an order line.
  ///
  /// [modifierId] - ID of the modifier to add
  /// [orderLineId] - ID of the order line to attach the modifier to
  ///
  /// Returns the API response.
  Future<dynamic> addModifier(dynamic modifierId, dynamic orderLineId) async {
    final url = '/modifiers/AddModifier';
    try {
      final r = await _dio.post(url,
          data: _body({
            'modifierId': modifierId,
            'orderLineId': orderLineId,
          }));
      return r.data;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Removes a modifier from an order line.
  ///
  /// [modifierId] - ID of the modifier to remove
  /// [orderLineId] - ID of the order line
  ///
  /// Returns the HTTP status code.
  Future<int> removeModifier(dynamic modifierId, dynamic orderLineId) async {
    final url = '/modifiers/removeModifier';
    try {
      final r = await _dio.post(url,
          queryParameters: _q({
            'orderLineId': orderLineId,
            'modifierId': modifierId,
          }));
      return r.statusCode ?? 200;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  // ============================================================================
  // SURCHARGE OPERATIONS
  // ============================================================================

  /// Adds a surcharge to an order.
  ///
  /// [orderId] - ID of the order
  /// [surchargeId] - ID of the surcharge
  /// [surchargeAmount] - Amount of the surcharge
  /// [customerSplit] - Customer split identifier
  ///
  /// Returns true if successful, false otherwise.
  Future<bool> addSurcharge({
    required dynamic orderId,
    required dynamic surchargeId,
    required dynamic surchargeAmount,
    required dynamic customerSplit,
  }) async {
    final url = '/sale-orders/addSurcharge';
    try {
      final r = await _dio.post(url,
          queryParameters: _q({
            'orderId': orderId,
            'surchargeId': surchargeId,
            'surchargeAmount': surchargeAmount,
            'customerSplit': customerSplit,
          }));
      final m = _asJson<Map<String, dynamic>>(r.data);
      return m['isSuccessful'] ?? false;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  // ============================================================================
  // NEW ORDER MANAGEMENT OPERATIONS (v1.3.00+)
  // ============================================================================

  /// Changes the customer assigned to an order and reapplies pricing/discount rules.
  ///
  /// [orderId] - ID of the order to update
  /// [customerId] - ID of the new customer
  ///
  /// Returns a Map containing:
  /// - `isSuccessful`: bool indicating success
  /// - `data`: Updated order data with recalculated totals
  /// - `message`: Optional message from the API
  Future<Map<String, dynamic>> changeCustomer({
    required dynamic orderId,
    required dynamic customerId,
  }) async {
    final url = '/sale-orders/ChangeCustomer';
    try {
      final r = await _dio.post(
        url,
        data: _body({
          'orderId': orderId,
          'customerId': customerId,
        }),
      );
      final m = _asJson<Map<String, dynamic>>(r.data);
      return {
        'isSuccessful': m['isSuccessful'] ?? false,
        'data': m['data'] ?? {},
        'message': m['message'] ?? '',
      };
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Changes the salesperson assigned to an order without changing the table waiter.
  ///
  /// [orderId] - ID of the order to update
  /// [saleEmployeeId] - ID of the new salesperson
  ///
  /// Returns a Map containing:
  /// - `isSuccessful`: bool indicating success
  /// - `data`: Updated order data
  /// - `message`: Optional message from the API
  Future<Map<String, dynamic>> changeSalesman({
    required dynamic orderId,
    required dynamic saleEmployeeId,
  }) async {
    final url = '/sale-orders/ChangeSalesman';
    try {
      final r = await _dio.post(
        url,
        data: _body({
          'orderId': orderId,
          'saleEmployeeId': saleEmployeeId,
        }),
      );
      final m = _asJson<Map<String, dynamic>>(r.data);
      return {
        'isSuccessful': m['isSuccessful'] ?? false,
        'data': m['data'] ?? {},
        'message': m['message'] ?? '',
      };
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Applies a configured discount to an order using the existing discount engine.
  ///
  /// [orderId] - ID of the order
  /// [discountId] - ID of the discount to apply
  ///
  /// Returns a Map containing:
  /// - `isSuccessful`: bool indicating success
  /// - `data`: Updated order with discount line and recalculated totals
  /// - `message`: Optional message from the API
  Future<Map<String, dynamic>> applyDiscount({
    required dynamic orderId,
    required dynamic discountId,
  }) async {
    final url = '/sale-orders/ApplyDiscount';
    try {
      final r = await _dio.post(
        url,
        data: _body({
          'orderId': orderId,
          'discountId': discountId,
        }),
      );
      final m = _asJson<Map<String, dynamic>>(r.data);
      return {
        'isSuccessful': m['isSuccessful'] ?? false,
        'data': m['data'] ?? {},
        'message': m['message'] ?? '',
      };
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Adds a generic product to an order with complete pricing, tax, and cost information.
  ///
  /// [orderId] - ID of the order
  /// [name] - Product name
  /// [quantity] - Quantity
  /// [price] - Unit price (optional, can be calculated)
  /// [priceWithTax] - Price including tax (optional)
  /// [description] - Product description (optional)
  /// [taxId] - Tax classification ID (optional)
  /// [menuCategoryId] - Menu category ID (optional)
  /// [cost] - Product cost (optional)
  /// [barcode] - Product barcode (optional)
  /// [upcSku] - UPC/SKU identifier (optional)
  /// [customerSplit] - Customer split identifier (optional)
  ///
  /// Returns a Map containing:
  /// - `isSuccessful`: bool indicating success
  /// - `data`: Updated order with new line and recalculated totals
  /// - `message`: Optional message from the API
  /// 
  /// **Note**: System parameters are reloaded from the order's company and branch context
  /// to ensure pricing calculations match the configured rules.
  Future<Map<String, dynamic>> addGenericProduct({
    required dynamic orderId,
    required String name,
    required double quantity,
    double? price,
    double? priceWithTax,
    String? description,
    dynamic taxId,
    dynamic menuCategoryId,
    double? cost,
    String? barcode,
    String? upcSku,
    String? customerSplit,
  }) async {
    final url = '/sale-orders/AddGenericProduct';
    try {
      final body = {
        'orderId': orderId,
        'name': name,
        'quantity': quantity,
      };
      if (price != null) body['price'] = price;
      if (priceWithTax != null) body['priceWithTax'] = priceWithTax;
      if (description != null && description.isNotEmpty) {
        body['description'] = description;
      }
      if (taxId != null) body['taxId'] = taxId;
      if (menuCategoryId != null) body['menuCategoryId'] = menuCategoryId;
      if (cost != null) body['cost'] = cost;
      if (barcode != null && barcode.isNotEmpty) body['barcode'] = barcode;
      if (upcSku != null && upcSku.isNotEmpty) body['upcSku'] = upcSku;
      if (customerSplit != null && customerSplit.isNotEmpty) {
        body['customerSplit'] = customerSplit;
      }

      final r = await _dio.post(url, data: _body(body));
      final m = _asJson<Map<String, dynamic>>(r.data);
      return {
        'isSuccessful': m['isSuccessful'] ?? false,
        'data': m['data'] ?? {},
        'message': m['message'] ?? '',
      };
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Removes an order line with optional deletion report.
  ///
  /// [orderLineId] - ID of the order line to remove
  /// [reason] - Reason for removal
  /// [printDeletionReport] - Flag to print deletion report (optional, defaults to false)
  /// [context] - BuildContext (kept for compatibility)
  ///
  /// Returns the API response as a Map.
  Future<Map<String, dynamic>> removeOrderLineWithReport({
    required dynamic orderLineId,
    required dynamic reason,
    bool printDeletionReport = false,
    BuildContext? context,
  }) async {
    final url = '/sale-orders/RemoveOrderline';
    try {
      final r = await _dio.post(url,
          queryParameters: _q({
            'orderLineId': orderLineId,
            'reason': reason,
            'printDeletionReport': printDeletionReport,
          }));

      return r.data is Map
          ? r.data as Map<String, dynamic>
          : {'isSuccessful': false, 'data': r.data};
    } catch (e) {
      await _saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    }
  }
}
