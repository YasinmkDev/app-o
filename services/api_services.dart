// api_service_dio.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/administration_value_normalizer.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/administration.dart';
import 'package:resturantpos/models/category.dart';
import 'package:resturantpos/models/employee.dart';
import 'package:resturantpos/models/order_line.dart';
import 'package:dio/dio.dart';
import 'package:resturantpos/models/user.dart';
import 'package:resturantpos/services/dio_services/dio_client.dart';
import 'package:resturantpos/services/dio_services/server_exceptions.dart';
import 'package:resturantpos/services/hive_services.dart';
import 'log_service.dart';

// Custom HTTP client that bypasses SSL verification (for development only)
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

// Helper to get HTTP client
http.Client _getHttpClient() {
  // Bypass SSL verification for development
  HttpOverrides.global = MyHttpOverrides();
  return http.Client();
}

final DioClient dio = DioClient();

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

Future<void> saveLog(String level, String msg, Object e) =>
    LogService().log(level, msg, stackTrace: e.toString());

/// Quick helpers
Map<String, dynamic> q(Map<String, dynamic> m) =>
    m..removeWhere((k, v) => v == null);
dynamic body(dynamic mapOrList) => mapOrList; // for readability

// -----------------------------------------------------------------------------
// AUTH / USERS
// -----------------------------------------------------------------------------
Future<dynamic> getApiAuthKey() async {
  const url = '/security/createtokenByKey/APIKey123';
  try {
    final r = await dio.get(url);
    return r.data;
  } on ServerException catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<bool> loginUser(String userName, String password) async {
  final url = '/user/loginPos';
  try {
    final r = await dio.get(url,
        queryParameters: q({
          'username': userName,
          'password': password,
        }));
    final m = _asJson<Map<String, dynamic>>(r.data);
    return m['isSuccessful'] == true;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<Employee?> loginBackendEmployee(String email, String password) async {
  final url = '/employee/GetByCredentials/$email/$password';
  try {
    final r = await dio.get(url);
    final j = r.data;
    if (j == null) return null;
    if (j is Map && j.isNotEmpty)
      return Employee.fromJson(j.cast<String, dynamic>());
    if (j is List && j.isNotEmpty && j.first is Map) {
      return Employee.fromJson((j.first as Map).cast<String, dynamic>());
    }
    return null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getAllUsersCustom(
    String branchId, int offset, BuildContext ctx) async {
  final url = '/user/GetbyDynamicFilter/$offset';
  try {
    final r = await dio.post(url,
        data: body({
          'conditions': [
            {
              'fieldname': 'branches',
              'operator': 'equals',
              'value': branchId,
              'logicaloperator': ''
            },
          ],
        }));
    final d = r.data;
    return (d is List) ? d : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<User?> getUserById(String id) async {
  final url = '/user/getById?id=$id';
  try {
    final r = await dio.get(url);
    final list = _asJson<List<dynamic>>(r.data);
    if (list.isEmpty) return null;
    return User.fromMap(list.first as Map<String, dynamic>);
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<User?> getUserByEmployee(String employeeId, BuildContext ctx) async {
  final url = '/user/GetByEmployeeId/$employeeId';
  try {
    final r = await dio.get(url);
    final d = r.data;
    if (d is Map && d.isNotEmpty)
      return User.fromMap(d.cast<String, dynamic>());
    return null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// EMPLOYEES / TIMECLOCK
// -----------------------------------------------------------------------------
Future<dynamic> addTimeClockValue(
    Map<String, dynamic> map, BuildContext ctx) async {
  // Per swagger, AddTimeClock takes no query/route params: it binds an
  // EmployeeClockDTO from the JSON body (camelCase field names).
  const url = '/EmployeeTimeClock/AddTimeClock';
  try {
    final r = await dio.post(url, data: body(map));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> getEmployeesByBranch(String branchId, int offset) async {
  final url = '/employee/getAllByBranch?showPicture=true';
  try {
    final r = await dio.get(url, queryParameters: q({'branchId': branchId}));
    final d = r.data;
    print(d);
    return (d is Map && d['isSuccessful'] == true) ? d['data'] : [];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getAllEmployees() async {
  const url = '/employee/getAll';
  try {
    final r = await dio.get(url);
    return (r.data is List) ? r.data as List : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getAllEmployeesFromDate(String date,
    {Options? options}) async {
  final url = '/employee/getAllFromDate/$date';
  try {
    final r = await dio.get(url, options: options);
    return (r.data is List) ? r.data as List : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<Uint8List?> getEmployeeImage(String employeeID, BuildContext ctx) async {
  final url = '/employee/GetEmployeePhotoById/$employeeID';
  try {
    final r = await dio.get(url);
    final d = _asJson<dynamic>(r.data);
    final base64Str = (d is List && d.isNotEmpty) ? d.first : null;
    if (base64Str is String && base64Str.isNotEmpty)
      return base64Decode(base64Str);
    return null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<Employee?> getEmployeeById(String id) async {
  final url = '/employee/getbyid/$id';
  try {
    final r = await dio.get(url);
    final list = _asJson<List<dynamic>>(r.data);
    if (list.isEmpty) return null;
    return Employee.fromJson(list.first);
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<Map<String, dynamic>?> getEmployeeTimeClockById(String id) async {
  final url = '/EmployeeTimeClock/GetByEmployeeId';
  try {
    final r = await dio.get(url, queryParameters: q({'employeeId': id}));
    final d = r.data;
    return (d is Map<String, dynamic>) ? d : null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// ITEMS / INVENTORY / MATRIX / CATEGORIES
// -----------------------------------------------------------------------------
Future<dynamic> getItemByBarcode(String barcode, BuildContext ctx) async {
  final url = '/items/GetItemsByBarcode/$barcode';
  try {
    final r = await dio.get(url);
    final d = r.data;
    if (d is List && d.isNotEmpty) return d.first;
    if (d is Map && d.isNotEmpty) return d;
    return null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getItems(int offset, BuildContext ctx) async {
  final url = '/items/getItems/$offset';
  try {
    final r = await dio.get(url, queryParameters: q({'ShowPicture': true}));
    return (r.data is List) ? r.data as List : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<String> getItemCategoryNameById(
    String categoryId, BuildContext ctx) async {
  final url = '/item_categories/GetCategoryById/$categoryId';
  try {
    final r = await dio.get(url);
    final m = _asJson<Map<String, dynamic>>(r.data);
    return (m['category_name'] as String?) ?? '';
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<ItemCategory> getItemCategoryById(
    String categoryId, BuildContext ctx) async {
  final url = '/item_categories/GetCategoryById/$categoryId';
  try {
    final r = await dio.get(url);
    return ItemCategory.fromJson(_asJson<Map<String, dynamic>>(r.data));
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<dynamic> getInventoryBalance(String itemId, String inventoryListId,
    String matrixId, String branchId) async {
  final url = '/inventory/getBalance';
  try {
    final r = await dio.get(url,
        queryParameters: q({
          'itemId': itemId,
          'inventoryListId': inventoryListId,
          'matrixId': matrixId,
          'branchId': branchId,
        }));
    print(r.data);
    return r.data["isSuccessful"]?r.data["data"]:null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getAllInventoryBalances() async {
  const url = '/inventory_balance/GetAll';
  try {
    final r = await dio.get(url);
    final m = _asJson<Map<String, dynamic>>(r.data);
    return m['isSuccessful'] == true ? (m['data'] ?? []) : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}Future<List<dynamic>> getAllInventoryBalancesByDynamicFilter(itemId) async {
  const url = '/inventory_balance/getByDynamicFilter?offset=0';
  try {
    final r = await dio.post(url,
      data: body({
        "conditions": [
          {
            "fieldname": "item_id",
            "operator": "equals",
            "value": itemId,
            "logicaloperator": ""
          },
        ],
      }),
    );
    final m = _asJson<Map<String, dynamic>>(r.data);
    print(m);
    return m['isSuccessful'] == true ? (m['data'] ?? []) : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getItemInventory(String itemId) async {
  final url = '/items/GetItemInventoryByItemId';
  try {
    final r = await dio.get(url, queryParameters: q({'itemId': itemId}));
    final m = _asJson<Map<String, dynamic>>(r.data);
    return m['isSuccessful'] == true ? (m['data'] as List? ?? []) : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getMatrixByItemId(String itemId) async {
  final url = '/item_matrix/GetMatrixesByItemId';
  try {
    final r = await dio.get(url, queryParameters: q({'itemId': itemId}));
    final d = r.data;
    return (d is List) ? d : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

/// Fetches all records from a `GetByDynamicFilter` POST endpoint using
/// skip/take pagination. Sends an empty filter body so the server returns
/// every record. Stops when a page comes back with fewer items than [pageSize].
/// Fetches all records from a `GetByDynamicFilter` POST endpoint using
/// skip/take pagination. Sends an empty filter body so the server returns
/// every record. Stops when a page comes back with fewer items than [pageSize].
Future<List<dynamic>> fetchAllPaginated(
  String url, {
  int pageSize = 150,
  Map<String, dynamic>? extraQueryParams,
}) async {
  final List<dynamic> all = [];
  int skip = 0;
  while (true) {
    final r = await dio.post(
      url,
      queryParameters: {
        'skip': skip,
        'take': pageSize,
        'returnAll': false,
        ...?extraQueryParams,
      },
      data: {},
    );
    
    List<dynamic> page = [];
    final rawData = r.data;
    
    // Some endpoints return a raw JSON array, others wrap it in { isSuccessful: true, data: [...] }
    if (rawData is List) {
      page = rawData;
    } else if (rawData is Map) {
      if (rawData['isSuccessful'] == true) {
        final dataField = rawData['data'];
        if (dataField is List) {
          page = dataField;
        }
      }
    } else if (rawData is String && rawData.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawData);
        if (decoded is List) {
          page = decoded;
        } else if (decoded is Map && decoded['isSuccessful'] == true) {
          final dataField = decoded['data'];
          if (dataField is List) {
            page = dataField;
          }
        }
      } catch (_) {}
    }

    all.addAll(page);
    if (page.length < pageSize) break;
    skip += pageSize;
    await Future.delayed(const Duration(milliseconds: 100));
  }
  return all;
}

Future<List<dynamic>> getAllMatrix() async {
  const url = '/item_matrix/GetByDynamicFilter';
  try {
    return await fetchAllPaginated(url);
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getMatrixAttributes() async {
  const url = '/matrix_attributes/GetByDynamicFilter';
  try {
    return await fetchAllPaginated(url);
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// ADMINISTRATION
// -----------------------------------------------------------------------------
Future<dynamic> getAdministrationByName(String adName, BuildContext ctx) async {
  // Per swagger the route is `/administration/GetByName?name=&branchId=`
  // (query params, branch-scoped). Calling it as a path segment
  // (`GetByName/{name}`) hits no route and returns 404.
  const url = '/administration/GetByName';
  try {
    final r = await dio.get(url, queryParameters: {
      'name': adName,
      'branchId': branchId,
    });
    dynamic data = r.data;
    if (data is Map && data.containsKey('data')) data = data['data'];
    if (data is List) return data.isNotEmpty ? data.first : null;
    return data; // single Map or null
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future addAdministration(
    Administration administration, BuildContext ctx) async {
  print(administration.toMap());
  print("is the body");
  final url = '/administration/create';
  try {
    final r = await dio.post(url, data: body(administration.toMap()));
    print(r.data);
    print("is the result");
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future updateAdministration(Map administration, String employeeId) async {
  final url = '/administration/updateById';
  final rawValue = administration["administrationValue"];
  final normalizedValue = isBooleanLikeAdministrationValue(rawValue)
      ? normalizeAdministrationValue(rawValue)
      : rawValue?.toString();
  final b = {
    "administrationName": administration["administrationName"],
    "administrationValue": normalizedValue,
    "administrationId": administration["administrationId"],
    "employeeId": employeeId,
    "branchId": nullId,
    "companyId": nullId,
  };
  try {
    final r = await dio.post(url, data: body(b));
    return r.statusCode;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// STATIONS / BRANCHES
// -----------------------------------------------------------------------------
Future<dynamic> getStationById(String stationId, BuildContext ctx) async {
  final url = '/station/getByStationId/$stationId';
  try {
    final r = await dio.get(url);
    final m = _asJson<Map<String, dynamic>>(r.data);
    return m['data'];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<dynamic> getBranchById(String branchId) async {
  final url = '/branch/getById';
  try {
    final r = await dio.get(url, queryParameters: q({'id': branchId}));
    final m = _asJson<Map<String, dynamic>>(r.data);
    return m['isSuccessful'] == true ? m['data'] : null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// ORDERS / ORDER LINES / MODIFIERS
// -----------------------------------------------------------------------------
Future<List<dynamic>> getOrdersByEmployee(
    String employeeId, int offset, BuildContext ctx) async {
  final url = '/sale-orders/getByEmployee/$employeeId/$offset';
  try {
    final r = await dio.get(url);
    return (r.data is List) ? r.data : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}


Future<void> cancelOrder(dynamic orderId) async {
  final url = '/sale-orders/CancelOrder';
  try {
    await dio.post(url, queryParameters: q({'orderId': orderId}));
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> holdOrder(String orderId) async {
  final url = '/sale-orders/HoldOrder';
  try {
    final r = await dio.post(url, queryParameters: q({'orderId': orderId}));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<Map<String, dynamic>> removeOrderLine(
    dynamic orderLineId, dynamic reason, BuildContext ctx) async {
  final url = '/sale-orders/removeOrderLine';
  try {
    final r = await dio.post(url,
        queryParameters: q({
          'orderLineId': orderLineId,
          'reason': reason,
        }));

    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'DELETE $url', e);
    rethrow;
  }
}

Future<int> removeModifier(dynamic modifierId, dynamic orderLineId) async {
  print(modifierId);
  print(orderLineId);
  final url = '/modifiers/removeModifier';
  try {
    final r = await dio.post(url,
        queryParameters: q({
          'orderLineId': orderLineId,
          'modifierId': modifierId,
        }));
    print(r.data);
    print('is the modifier data');
    return r.statusCode ?? 200;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> addOrderLineToDb(OrderLine orderLine) async {
  print('adding orderline');
  final url = '/sale-orders/AddNewOrderLine';
  final matrixId =
      orderLine.matrix != null ? orderLine.matrix!['r_item_matrix_id'] : nullId;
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
  print("is the request");
  try {
    final r = await dio.post(url, data: body(b));
    final m = _asJson<Map<String, dynamic>>(r.data);
    print(m);
    print("is the result");
    return m['isSuccessful'] == true ? (m['data']?['order_lines_id']) : null;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> addItemModifier(
    dynamic itemModifierId, dynamic orderLineId) async {
  final url = '/modifiers/AddModifier';
  try {
    final r = await dio.post(url,
        data: body({
          'modifierId': itemModifierId,
          'orderLineId': orderLineId,
        }));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> addOrderLineInfo(
    dynamic description, dynamic orderLineId) async {
  final url = '/sale-orders/AddInfo';
  try {
    final r = await dio.post(url,
        data: body({
          'orderLineId': orderLineId,
          'description': description,
        }));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<int> updateDbOrder(Map<String, dynamic> map) async {
  final url = '/sale-orders/editorder';
  try {
    final r = await dio.put(url, data: body(map));
    return r.statusCode ?? 200;
  } catch (e) {
    await saveLog('ERROR', 'PUT $url', e);
    rethrow;
  }
}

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
    final r = await dio.post(url, data: body(b));
    return r.statusCode ?? 200;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<int> updateOrderLinePrice(
  dynamic orderLineId,
  dynamic reason,
  dynamic price,
  dynamic productName,
  dynamic quantity,
) async {

  final url = '/sale-orders/UpdateOrderLinePrice';
  try {
    final r = await dio.post(url,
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
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<int> updateOrderLineQuantity(dynamic orderLineId, int quantity) async {
  final url = '/sale-orders/updateOrderLineQuantity';
  try {
    final r = await dio.post(url,
        queryParameters: q({'orderLineId': orderLineId, 'quantity': quantity}));
    return r.statusCode ?? 200;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// PAYMENTS
// -----------------------------------------------------------------------------
Future<dynamic> addPayment(Map<String, dynamic> map, BuildContext ctx) async {
  final url = '/payment/AddPayment';
  try {
    final r = await dio.post(url, data: body(map));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getPaymentsByOrderId(orderId) async {
  print(orderId);
   var url = '/payment/GetByOrderId?orderId=$orderId';
  try {
    final r = await dio.get(url);
    final data = r.data;
    print(data);
    if (data is Map && data["isSuccessful"] == true) {
      final resultData = data["data"];
      return resultData is List ? resultData : <dynamic>[];
    }
    return <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> addPaymentTypeCash(
    orderId, paymentTypeId, cashTrayId, paymentAmount,
    {bool finishOrderAtOnce = false}) async {
  print(finishOrderAtOnce);
  print("is the finish order at once");
  Map paymentBody = {
    "orderId": orderId,
    "paymentTypeId": paymentTypeId,
    "cashtrayId": cashTrayId,
    "paymentAmount": paymentAmount,
    "description": "",
    "printPartialReceipt": true,
    "saveInServer": false,
    "returnReport": true,
    "printInServer": false,
    "compressReport": false,
    "convertImagesToJpeg": true,
    "exportOrderAsJson": false,
    "useResolution": false,
    "finishOrderAtOnce": finishOrderAtOnce,
    "pdfJpegImageQuality": 25
  };
  print(paymentBody);
  print("is the payment body");
  final url = '/payment/AddPaymentTypeCash';
  try {
    final r = await dio.post(url, data: body(paymentBody));
    print(r.data);
    print("is the response");
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> finishOrder(orderId, paymentTypeId, cashTrayId) async {
  Map paymentBody = {
    "orderId": orderId,
    "paymentTypeId": paymentTypeId,
    "cashtrayId": cashTrayId,
    "paymentAmount": 0,
    "description": "",
    "printPartialReceipt": true,
    "saveInServer": false,
    "returnReport": true,
    "printInServer": false,
    "compressReport": false,
    "convertImagesToJpeg": true,
    "exportOrderAsJson": false,
    "useResolution": false,
    "finishOrderAtOnce": true,
    "pdfJpegImageQuality": 25
  };

  print(paymentBody);
  print("is the payment body");
  final url = '/payment/finishOrder';
  try {
    final r = await dio.post(url, data: body(paymentBody));
    print(r.data);
    print("is the response");
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> addPaymentTypeOnCustomerAccount(
    orderId, paymentTypeId, cashTrayId, paymentAmount, description,
    {bool finishOrderAtOnce = false}) async {
  Map paymentBody = {
    "orderId": orderId,
    "paymentTypeId": paymentTypeId,
    "cashtrayId": cashTrayId,
    "paymentAmount": paymentAmount,
    "description": "",
    "printPartialReceipt": false,
    "saveInServer": false,
    "returnReport": true,
    "printInServer": false,
    "compressReport": true,
    "convertImagesToJpeg": true,
    "exportOrderAsJson": false,
    "useResolution": false,
    "finishOrderAtOnce": finishOrderAtOnce,
    "pdfJpegImageQuality": 10
  };
  final url = '/payment/AddPaymentTypeOnCustomerAccount';
  try {
    final r = await dio.post(url, data: body(paymentBody));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> addPaymentTypeCreditCard(
    orderId,
    paymentTypeId,
    cashTrayId,
    paymentAmount,
    creditCardReceiptNo,
    creditCardAutoNO,
    creditCardType,
    creditCardNO,
    cardAccountType,
    {bool finishOrderAtOnce = false}) async {
  Map paymentBody = {
    "orderId": orderId,
    "paymentTypeId": paymentTypeId,
    "cashtrayId": cashTrayId,
    "paymentAmount": paymentAmount,
    "description": "",
    "printPartialReceipt": true,
    "saveInServer": false,
    "returnReport": true,
    "printInServer": false,
    "compressReport": true,
    "convertImagesToJpeg": true,
    "exportOrderAsJson": false,
    "useResolution": false,
    "finishOrderAtOnce": finishOrderAtOnce,
    "pdfJpegImageQuality": 25,
    "cardReceiptNO": creditCardReceiptNo,
    "cardAutoNO": creditCardAutoNO,
    "cardType": creditCardType,
    "cardNO": creditCardNO,
    "instalmentNo": "12",
    "cardAccountType": cardAccountType
  };
  print(paymentBody);
  final url = '/payment/AddPaymentTypeCard';
  try {
    final r = await dio.post(url, data: body(paymentBody));
    print(r.data);
    print("is the payment card body");
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> addPaymentTypeCreditNote(orderId, paymentTypeId, cashTrayId,
    paymentAmount, description, creditNoteId, CreditNote, creditNoteVisibily,
    {bool finishOrderAtOnce = false}) async {
  Map paymentBody = {
    "orderId": orderId,
    "paymentTypeId": paymentTypeId,
    "cashtrayId": cashTrayId,
    "paymentAmount": paymentAmount,
    "description": "",
    "printPartialReceipt": true,
    "saveInServer": false,
    "returnReport": true,
    "printInServer": false,
    "compressReport": true,
    "convertImagesToJpeg": true,
    "exportOrderAsJson": false,
    "useResolution": false,
    "finishOrderAtOnce": finishOrderAtOnce,
    "pdfJpegImageQuality": 10,
    "creditNoteId": creditNoteId,
    "creditNoteUsability": creditNoteVisibily
  };
  final url = '/payment/addPaymentTypeCreditNote';
  try {
    final r = await dio.post(url, data: body(paymentBody));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> addPaymentTypeGiftCard(orderId, paymentTypeId, cashTrayId,
    paymentAmount, description, giftCardId, CreditNote, creditNoteVisibily,
    {bool finishOrderAtOnce = false}) async {
  Map paymentBody = {
    "orderId": orderId,
    "paymentTypeId": paymentTypeId,
    "cashtrayId": cashTrayId,
    "paymentAmount": paymentAmount,
    "description": "",
    "printPartialReceipt": true,
    "saveInServer": false,
    "returnReport": true,
    "printInServer": false,
    "compressReport": true,
    "convertImagesToJpeg": true,
    "exportOrderAsJson": false,
    "useResolution": false,
    "finishOrderAtOnce": finishOrderAtOnce,
    "pdfJpegImageQuality": 10,
    "giftCardId": giftCardId
  };
  final url = '/payment/AddPaymentTypeOnCustomerAccount';
  try {
    final r = await dio.post(url, data: body(paymentBody));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> deletePaymentByPaymentId(orderId, paymentOrderId) async {
  print("hellklfskjdf");
  final url = '/payment/DeletePayment';
  try {
    final r = await dio.post(url,
        queryParameters: q({
          'orderId': orderId,
          'paymentOrderId': paymentOrderId,
        }));
    print(r.data);
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

// full payments
Future<dynamic> addFullPaymentCash(orderId, tipPercentage, cashTrayId) async {
  final url = '/payment/AddFullCashPayment';
  final params = q({
    'orderId': orderId,
    'tipPercentage': tipPercentage,
    'cashtrayId': cashTrayId,
    'useResolution': true,
    'companyId': defaultCompany?["companyId"] ?? nullId,
  });
  await LogService().log('INFO', '[FastPayment-Cash] REQUEST POST $url | params: $params');
  try {
    final r = await dio.post(url, queryParameters: params);
    await LogService().log('INFO', '[FastPayment-Cash] RESPONSE status=${r.statusCode} | body: ${r.data}');
    return r.data;
  } catch (e) {
    await LogService().log('ERROR', '[FastPayment-Cash] ERROR POST $url | params: $params | error: $e');
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> addFullPaymentCreditCard(
    orderId, tipPercentage, cashTrayId) async {
  final url = '/payment/AddFullCreditCardPayment';
  final params = q({
    'orderId': orderId,
    'tipPercentage': tipPercentage,
    'cashtrayId': cashTrayId,
    'useResolution': true,
    'companyId': defaultCompany?["companyId"] ?? nullId,
  });
  await LogService().log('INFO', '[FastPayment-CreditCard] REQUEST POST $url | params: $params');
  try {
    final r = await dio.post(url, queryParameters: params);
    await LogService().log('INFO', '[FastPayment-CreditCard] RESPONSE status=${r.statusCode} | body: ${r.data}');
    return r.data;
  } catch (e) {
    await LogService().log('ERROR', '[FastPayment-CreditCard] ERROR POST $url | params: $params | error: $e');
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> addFullPaymentOnCustomerAccount(
    orderId, tipPercentage, cashTrayId) async {
  final url = '/payment/AddFullCustomerAccountPayment';
  final params = q({
    'orderId': orderId,
    'tipPercentage': tipPercentage,
    'cashtrayId': cashTrayId,
    'useResolution': true,
    'companyId': defaultCompany?["companyId"] ?? nullId,
  });
  await LogService().log('INFO', '[FastPayment-OnAccount] REQUEST POST $url | params: $params');
  try {
    final r = await dio.post(url, queryParameters: params);
    await LogService().log('INFO', '[FastPayment-OnAccount] RESPONSE status=${r.statusCode} | body: ${r.data}');
    return r.statusCode;
  } catch (e) {
    await LogService().log('ERROR', '[FastPayment-OnAccount] ERROR POST $url | params: $params | error: $e');
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// TABLES / ZONES
// -----------------------------------------------------------------------------
Future<List<dynamic>> getTablePositions(int offset, BuildContext ctx) async {
  final url = '/position/getAll/$offset';
  try {
    final r = await dio.get(url,
        queryParameters: q({'IncludeType': true, 'ShowPicture': true}));
    return (r.data is List) ? r.data : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getTablePositionsByZoneId(
    zoneId, BuildContext ctx) async {
  final url = '/position/getByZoneId/$zoneId';
  try {
    final r = await dio.get(url,
        queryParameters: q({'IncludeType': true, 'ShowPicture': true}));
    return (r.data is List) ? r.data : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

/// Get zones by branch using pagination.
Future<List<dynamic>> getZones(String branchId) async {
  const url = '/position-zone/GetByDynamicFilter';
  try {
    return await fetchAllPaginated(url);
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

/// Get single zone by id. API returns service result { isSuccessful, data }.
Future<Map?> getZoneById(zoneId, BuildContext ctx) async {
  final url = '/position-zone/GetById/$zoneId';
  try {
    final r = await dio.get(url);
    final raw = r.data;
    if (raw is Map && raw['isSuccessful'] == true && raw['data'] != null) {
      return raw['data'] is Map ? raw['data'] as Map : null;
    }
    if (raw is Map) return raw;
    return null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

/// Add new zone. API returns service result { isSuccessful, data, ... }.
Future<dynamic> addZone(Map<String, dynamic> zone) async {
  print(zone);
  const url = '/position-zone/Add';
  try {
    final r = await dio.post(url, data: body(zone));
    print(r.data);
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

/// Update existing zone. API returns service result { isSuccessful, data, ... }.
Future<dynamic> updateZone(Map<String, dynamic> zone) async {
  const url = '/position-zone/Update';
  try {
    final r = await dio.post(url, data: body(zone));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

/// Soft delete a zone. Query params: id, employeeid, branchid (all required).
Future<dynamic> deleteZone(String zoneId, String employeeId, String branchId) async {
  print(zoneId);
  print(employeeId);
  print(branchId);
  const url = '/position-zone';
  try {
    final r = await dio.delete(
      url,
      queryParameters: q({
        'id': zoneId,
        'employeeid': employeeId,
        'branchid': branchId,
      }),
    );
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'DELETE $url', e);
    rethrow;
  }
}

Future<Map?> getTablePositionsById(positionId, BuildContext ctx) async {
  final url = '/position/getbyid/$positionId';
  try {
    final r = await dio.get(url,
        queryParameters: q({'IncludeType': true, 'ShowPicture': true}));
    return (r.data is Map) ? r.data as Map : null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<Map?> getPositionEntryByPositionId(positionId, BuildContext ctx) async {
  final url = '/position_entry/GetLastByPosition/$positionId';
  try {
    final r = await dio.get(url);
    return (r.data is Map) ? r.data as Map : null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<dynamic> getItemModifiers(itemId, BuildContext ctx) async {
  final url = '/modifiers/GetModifiersByItemId';
  try {
    final r = await dio.get(url, queryParameters: q({'itemId': itemId}));
    final m = _asJson<Map<String, dynamic>>(r.data);
    return (m['isSuccessful'] ?? false) ? m['data'] : null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<dynamic> setTableAvailable(positionId, BuildContext ctx) async {
  final url = '/position/SetAvailable/$positionId';
  try {
    final r = await dio.post(url);
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> setTableBusy(positionId, guestNo, BuildContext ctx) async {
  final url = '/position/setBusy/$positionId/$guestNo';
  try {
    final r = await dio.post(url);
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> checkInTable(positionId, String bId, employeeId) async {
  print(positionId);
  print(employeeId);
  final url = '/position_entry/CheckInTable';
  try {
    final r = await dio.post(url,
        queryParameters: ({
          'tableId': positionId,
          'branchId': bId,
          'employeeId': employeeId,
        }));
    print(r.data);
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> checkOutTable(positionId, branchId, employeeId) async {
  final url = '/position_entry/CheckOutTable';
  try {
    final r = await dio.post(url,
        queryParameters: ({
          'tableId': positionId,
          'branchId': branchId,
          'employeeId': employeeId,
        }));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> payTable(positionId, branchId, employeeId) async {
  final url = '/position_entry/payTable';
  try {
    final r = await dio.post(url,
        queryParameters: ({
          'tableId': positionId,
          'branchId': branchId,
          'employeeId': employeeId,
        }));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> updatePositionXY(
  positionId,
  x,
  y, {
  String? employeeId,
  String? branchIdOverride,
  BuildContext? ctx,
}) async {
  final url = '/position/setPositionLocation';
  try {
    final r = await dio.post(
      url,
      queryParameters: q({
        'positionId': positionId,
        'x': x,
        'y': y,
        'employeeId': employeeId ?? signedUser?.employeeId ?? nullId,
        'branchId': branchIdOverride ?? branchId,
      }),
    );
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// SALE ORDERS – QUERIES
// -----------------------------------------------------------------------------
Future<dynamic> getOrdersByBranch(branchId, offset, BuildContext ctx) async {
  final url = '/sale-orders/getbybranch';
  try {
    final qParams = q({
      'branchId': branchId,
      'offSet': offset,
      'ShowLines': true,
    });
    print('GET $url with query: $qParams');
    final r = await dio.get(url, queryParameters: qParams);
    final m = r.data;
    print('GET $url response: $m');
    return (m?['isSuccessful'] ?? false) ? (m?['data'] ?? []) : [];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getSaleOrdersByDynamic(
    String orderStatusId, offset, {int? orderTypeId}) async {
  final url = '/sale-orders/GetbyDynamicFilter';
  try {
    final conditions = <Map<String, dynamic>>[
      {
        "fieldname": "order_status_id",
        "operator": "equals",
        "value": orderStatusId,
        "logicaloperator": ""
      },
      {
        "fieldname": "branch_id",
        "operator": "equals",
        "value": branchId,
        "logicaloperator": "AND"
      },
    ];
    // When a specific order type is requested, filter server-side so pagination
    // counts are accurate (avoids sparse pages from client-side filtering).
    if (orderTypeId != null) {
      conditions.add({
        "fieldname": "order_type_id",
        "operator": "equals",
        "value": orderTypeId.toString(),
        "logicaloperator": "AND"
      });
    }
    final r = await dio.post(
      url,
      queryParameters: q({'offSet': offset, 'ShowLines': true}),
      data: body({"conditions": conditions}),
    );
    final m = (r.data);
    return (m['isSuccessful'] ?? false) ? (m['data'] ?? []) : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getOrderLinesByOrderId(orderId) async {
  // Swagger defines this as a GET on /sale-orders/GetOrderlinesByOrderId.
  // Calling it as a POST (or with the wrong path casing) made the server reject
  // the request, which the caller swallowed and rendered as "No order lines".
  final url = '/sale-orders/GetOrderlinesByOrderId';
  try {
    final r = await dio.get(url,
        queryParameters: q({'orderId': orderId, 'returnAll': true}));
    final data = r.data;
    // The endpoint may return a bare list or the standard
    // {isSuccessful, data} envelope used elsewhere in this API.
    if (data is List) return data;
    if (data is Map && data["isSuccessful"] == true) {
      final resultData = data["data"];
      return resultData is List ? resultData : <dynamic>[];
    }
    return <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getSaleOrderLinesDynamicFilterByItemId(
    itemId, offset, BuildContext ctx) async {
  final url = '/sale-orders/GetLinesbyDynamicFilter';
  try {
    final r = await dio.post(url,
        queryParameters: q({'offSet': offset}),
        data: body({
          "conditions": [
            {
              "fieldname": "purchase_product_id",
              "operator": "equals",
              "value": itemId.toString(),
              "logicaloperator": ""
            }
          ]
        }));
    print(r.data);
    return (r.data["isSuccessful"]) ? r.data["data"] : [];
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getAllSaleOrderLinesByBranchId(
    branchId, offset, BuildContext ctx) async {
  final url = '/sale-orders/GetLinesbyDynamicFilter';
  try {
    final r = await dio.post(url,
        queryParameters: q({'offSet': offset}),
        data: body({
          "conditions": [
            {
              "fieldname": "created_branch_id",
              "operator": "equals",
              "value": branchId.toString(),
              "logicaloperator": ""
            }
          ]
        }));
    print(r.data);
    return (r.data["isSuccessful"]) ? r.data["data"] : [];
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<List<dynamic>?> getOrdersByPosition(
    positionId, offset, BuildContext ctx) async {
  final url = '/sale-orders/GetbyDynamicFilter/$offset';
  try {
    final r = await dio.post(
      url,
      queryParameters: q({'showLines': true}),
      data: body({
        "Conditions": [
          {
            "FieldName": "position_entry_id",
            "Operator": "equals",
            "Value": "$positionId",
            "LogicalOperator": "="
          }
        ]
      }),
    );
    return (r.data is List) ? r.data as List : <dynamic>[];
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<Map?> getLastOrderOfPosition(
    positionId, statusId, BuildContext ctx,
    {bool showPaymentOrder = false}) async {
  print(positionId);
  print(statusId);
  final url = '/sale-orders/GetByPositionAndStatus';
  try {
    final r = await dio.get(url,
        queryParameters: q({
          'positionEntryId': positionId,
          'statusIds': '0',
          'showLines': true,
          'showPaymentOrder': showPaymentOrder,
          'getLast': true,
        }));
    final m = _asJson<Map<String, dynamic>>(r.data);
    print(m);
    if (m['isSuccessful'] ?? false) {
      final list = m['data'];
      if (list is List && list.isNotEmpty) return list.first;
    }
    return null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

// employees CUD
Future addEmployee(Employee employee, BuildContext ctx) async {
  print(employee.toJson());
  final url = '/employee/add';
  try {
    final r = await dio.post(url, data: body(employee.toJson()));
    print(r.data);
    final result = r.data;
    return result;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future updateEmployee(Employee employee, BuildContext ctx) async {
  final url = '/employee/update';
  try {
    final r = await dio.post(url, data: body(employee.toJson()));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'PUT $url', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// COMPANY
// -----------------------------------------------------------------------------
Future<Map<String, dynamic>> getCompanyById(companyId) async {
  final url = '/company/GetById';
  try {
    final r = await dio.get(url, queryParameters: q({'id': companyId}));
    final m = _asJson<Map<String, dynamic>>(r.data);
    final data = m["data"] ?? {"companyId": "", "companyName": "", "logo": ""};
    defaultCompany = data;
    return data;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    // Return a fallback map to prevent blocking/crashing the startup/splash flow
    // if the company is not found or fails to load.
    final fallback = {
      "companyId": (companyId ?? "").toString(),
      "companyName": "Our Company",
      "logo": "",
    };
    defaultCompany = fallback;
    return fallback;
  }
}

// -----------------------------------------------------------------------------
// LICENSE
// -----------------------------------------------------------------------------
Future<String?> checkMobileLicense(String licenseKey, String hardWareKey,
    String machineName, String productType) async {
  final uri = 'https://licenseauth.cizaro.com/api/CheckLicenseSelect';
  try {
    final r = await dio.get(uri,
        queryParameters: q({
          "licenseKey": licenseKey,
          "hardwareKey": hardWareKey,
          "machineName": machineName,
          "productType": productType,
          "password": "260be6c3-bf19-4344-ba0f-cf5f2a79ca89",
        }));
    print(r.data);
    final list = _asJson<List<dynamic>>(r.data); // [[k,v],[k,v],...]
    final settings = <String, String>{
      for (var pair in list) pair[0] as String: pair[1] as String
    };
    final hive = HiveService();
    // Save full license information
    await hive.saveLicenseInfo(settings);
    // Also save individual values for backward compatibility
    hive.updateApiLicense(settings["API_Url"] ?? "");
    webBackUrl = settings["WebBackend_url"] ?? "";
    hive.updateWebBackUrl(webBackUrl);
    return list.first.last as String?;
  } catch (e) {
    await saveLog('ERROR', 'GET $uri', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// PRINTING
// -----------------------------------------------------------------------------
Future<int> printToKitchen(String orderId) async {
  final url = '/Print/PrintKitchenReport';
  try {
    final r = await dio.post(url,
        queryParameters: q({
          'orderId': orderId,
          'onDelayed': false,
          'printPrintedAgain': true,
          'returnReport': true,
          // saveInServer=true asks the server to *record* the kitchen send, which
          // is the only mechanism that advances the table's reservation_status
          // from Waiting-for-order (1) to Waiting-Kitchen (2) — there is no
          // separate client endpoint for that transition. NOTE: this only works
          // once the kitchen report is configured server-side; if no products map
          // to a kitchen report/printer zone the report has 0 pages and the server
          // returns 500 ("Kitchen report generated no pages"). returnReport stays
          // true so the ticket also prints locally.
          'saveInServer': true,
          "compressReport":false
        }));
    print(r.data);
    return r.statusCode ?? 200;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    // Surface a clean "no items" message instead of a raw server error.
    final raw = e.toString();
    if (raw.contains('Nothing to Print') || raw.contains('Nothing to print')) {
      throw Exception('No items to print. Please add products to the order first.');
    }
    // Server built an empty kitchen ticket (0 pages) because the products aren't
    // mapped to a kitchen printer/report zone — a backend configuration problem,
    // not a client bug. Surface a clear, actionable message instead of a raw 500.
    if (raw.contains('generated no pages') ||
        raw.contains('ReportZoneID') ||
        raw.contains('ProductReportZones') ||
        raw.contains('printer zone')) {
      throw Exception(
          'Kitchen printing is not configured on the server: the kitchen ticket '
          'came back empty (no report pages). Assign the order\'s products to a '
          'kitchen printer/report zone (ReportZoneID / Product Report Zones) in '
          'admin, then try again.');
    }
    rethrow;
  }
}

Future<dynamic> printToQuot(String orderId) async {
  final url = '/Print/PrintQuote';
  try {
    final r = await dio.post(url,
        queryParameters: q({
          'orderId': orderId,
          'onDelayed': true,
          'printPrintedAgain': true,
          'returnReport': true,
          'saveInServer': false,
        }));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> printReceipt(String orderId) async {
  print(orderId);
  final url =
      '/Print/PrintReceipt?orderId=$orderId&returnReport=true';
  try {
    final r = await dio.post(url);
    print(r.data);
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> printPreReceipt(String orderId, String guestName) async {
  print(orderId);
  print(guestName);
  final url = '/Print/PrintPreReceipt';
  try {
    final r = await dio.post(url,
        queryParameters: q({
          'orderId': orderId,
          'guestName': guestName,
          'returnReport': true,
        }));
    print(r.data);
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

/// Shared query params for all print report calls — mirrors pos-manager defaults.
Map<String, dynamic> _printReportParams({
  required String moneyCountId,
  required String companyId,
  required dynamic branchId,
}) =>
    q({
      'moneyCountId': moneyCountId,
      'companyId': companyId,
      'branchId': branchId,
      'returnReport': true,
      'saveInServer': false,
      'printInServer': false,
      'reportFormat': 'Pdf',
      'compressReport': false,
      'pdfJpegImageQuality': 'Low',
      'convertImagesToJpeg': true,
    });

Future<dynamic> printXReport(
    String moneyCountId, String companyId, branchId) async {
  const url = '/Print/PrintXReport';
  try {
    final r = await dio.post(url,
        queryParameters: _printReportParams(
          moneyCountId: moneyCountId,
          companyId: companyId,
          branchId: branchId,
        ));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> printZReport(
    String moneyCountId, String companyId, branchId) async {
  const url = '/Print/PrintZReport';
  try {
    final r = await dio.post(url,
        queryParameters: _printReportParams(
          moneyCountId: moneyCountId,
          companyId: companyId,
          branchId: branchId,
        ));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> printSalesReport(
    String moneyCountId, String companyId, branchId) async {
  const url = '/Print/PrintSalesReport';
  try {
    final r = await dio.post(url,
        queryParameters: _printReportParams(
          moneyCountId: moneyCountId,
          companyId: companyId,
          branchId: branchId,
        ));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// TIME
// -----------------------------------------------------------------------------
Future<DateTime> fetchCurrentTime() async {
  const url = 'http://worldtimeapi.org/api/timezone/Etc/UTC';
  try {
    // external URL => use noBaseUrl option
    final r = await dio.get(
      url,
    );
    final d = _asJson<Map<String, dynamic>>(r.data);
    return DateTime.parse(d['utc_datetime']);
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

/// reports and dashboards layout

Future getReports() async {
  var url = ("/report_layout/getAll");
  try {
    final response = await dio.get(url);
    print(response.statusCode);
    var result = response.data;
    return result["isSuccessful"] == true ? (result?["data"] ?? []) : [];
  } on ServerException {
    rethrow;
  }
}

/// dashboards layout
Future getDashboards() async {
  var url = ("/dashboard_layout/getAll?offset=0");
  try {
    final response = await dio.get(url);
    print(response.statusCode);
    var result = response.data;

    return result["isSuccessful"] == true ? (result?["data"] ?? []) : [];
  } on ServerException {
    rethrow;
  }
}

/// report-module

Future getAllReportModules() async {
  var url = ("/report-module/getAll");
  try {
    final response = await dio.get(url);
    print(response.statusCode);
    var result = response.data;
    List itemsMap = result as List;
    return itemsMap;
  } on ServerException {
    rethrow;
  }
}

// Abdallah web backend token + pages
Future<String> getReportAndDashBoardToken() async {
  if (webBackUrl.isEmpty) webBackUrl = await HiveService().getWebBackUrl();
  final url = '$webBackUrl/api/generate_token';
  final client = _getHttpClient();
  try {
    final response = await client.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {"Username": "DashboardToken", "Password": "DashboardToken@123456"}),
    );
    if (response.statusCode == 200) {
      final m = jsonDecode(response.body) as Map<String, dynamic>;
      return m["accessToken"] as String;
    } else {
      throw Exception('Failed to get token: ${response.statusCode}');
    }
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  } finally {
    client.close();
  }
}

Future<dynamic> getDashboardUrlPage(String token, String id) async {
  if (webBackUrl.isEmpty) webBackUrl = await HiveService().getWebBackUrl();
  final url = '$webBackUrl/api/dashboard_url';
  final client = _getHttpClient();
  try {
    final response = await client.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"id": id}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get dashboard URL: ${response.statusCode}');
    }
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  } finally {
    client.close();
  }
}

Future<dynamic> getReportUrlPage(String token, String id) async {
  if (webBackUrl.isEmpty) webBackUrl = await HiveService().getWebBackUrl();
  final url = '$webBackUrl/api/report_url';
  final client = _getHttpClient();
  try {
    final response = await client.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"id": id}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get report URL: ${response.statusCode}');
    }
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  } finally {
    client.close();
  }
}

// -----------------------------------------------------------------------------
// SURCHARGES
// -----------------------------------------------------------------------------
Future<List<dynamic>?> getAllSurchargesByBranch() async {
  final url = '/surcharge/GetAllByBranch';
  try {
    final r = await dio.get(url, queryParameters: q({'branchId': branchId}));
    final m = r.data;
    print(m);
    if (m["isSuccessful"] ?? false) return m["data"] as List;
    return null;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<bool> addOrderSurcharge(
    orderId, surchargeId, surchargeAmount, customerSplit) async {
  final url = '/sale-orders/addSurcharge';
  try {
    final r = await dio.post(url,
        queryParameters: q({
          'orderId': orderId,
          'surchargeId': surchargeId,
          'surchargeAmount': surchargeAmount,
          'customerSplit': customerSplit,
        }));
    final m = _asJson<Map<String, dynamic>>(r.data);
    print(m);
    return m['isSuccessful'] ?? false;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

// -----------------------------------------------------------------------------
// RETURN / REFUND
// -----------------------------------------------------------------------------
Future<dynamic> returnOrderAddLine(Map b, returnOrderId) async {
  final url = '/return_order/addLine';
  try {
    final r = await dio.post(url,
        queryParameters: q({'returnOrderId': returnOrderId}), data: body(b));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<dynamic> returnOrderRemoveLine(orderLineId) async {
  final url = '/return_order/removeLine';
  try {
    final r = await dio.get(url,
        queryParameters: q({'returnOrderLineId': orderLineId}));
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getMoneyTypes() async {
  const url = '/money_type/GetAll';

  try {
    final response = await dio.get(url);
    final result = _asJson<dynamic>(response.data);
    print(result);
    return result is List ? result : <dynamic>[];
  } on ServerException catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getCurrencyTypes() async {
  const url = '/currency_type/GetByDynamicFilter';
  try {
    return await fetchAllPaginated(url);
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

Future<List<dynamic>> getPurchaseOrdersByDynamicFilter(
  String itemId,
  int offset,
  BuildContext context,
) async {
  final String url = '/purchase_order/GetByDynamicFilter';
  try {
    final res = await dio.post(
      url,
      queryParameters: {'offSet': offset},
      data: {
        'conditions': [
          {
            'fieldName': 'itemId',
            'operator': 'equals',
            'value': itemId,
            'logicaloperator': '',
          },
        ],
      },
    );

    final data = res.data;
    if (data is List) return data;
    // some APIs wrap in { isSuccessful, data }
    if (data is Map && data['data'] is List)
      return List<dynamic>.from(data['data']);
    return <dynamic>[];
  } on ServerException {
    rethrow;
  } catch (e) {
    // unexpected shape
    rethrow;
  }
}

// 2) ADD ITEM MATRIX (Dio; returns the full Dio Response)
Future addItemMatrix(
  dynamic matrix, // keep same param names/signature
  dynamic orderLineId, // (not used by API; kept for compatibility)
) async {
  const String url = '/item_matrix/create';
  try {
    final res = await dio.post(url, data: matrix);
    return res;
  } on ServerException {
    rethrow;
  } catch (e) {
    rethrow;
  }
}

/// languages.
Future getAllLanguages() async {
  final url = '/language/getAll';
  try {
    final r = await dio.get(url);
    print(r.data);
    return r.data;
  } catch (e) {
    await saveLog('ERROR', 'GET $url', e);
    rethrow;
  }
}

// ---------------------------------------------------------------------------
// LAST UPDATE ROUTER ENDPOINTS
// ---------------------------------------------------------------------------

Future<DateTime?> getLastUserDate() async => _fetchLastUpdateDate('/last-update/GetLastUserDate');
Future<DateTime?> getLastEmployeeDate() async => _fetchLastUpdateDate('/last-update/GetLastEmployeeDate');
Future<DateTime?> getLastCustomerDate() async => _fetchLastUpdateDate('/last-update/GetLastCustomerDate');
Future<DateTime?> getLastItemDate() async => _fetchLastUpdateDate('/last-update/GetLastItemDate');
Future<DateTime?> getLastPriceDate() async => _fetchLastUpdateDate('/last-update/GetLastPriceDate');
Future<DateTime?> getLastModifierDate() async => _fetchLastUpdateDate('/last-update/GetLastModifierDate');
Future<DateTime?> getLastMenuCategoryDate() async => _fetchLastUpdateDate('/last-update/GetLastMenuCategoryDate');
Future<DateTime?> getLastMatrixDate() async => _fetchLastUpdateDate('/last-update/GetLastMatrixDate');
Future<DateTime?> getLastAttributeDate() async => _fetchLastUpdateDate('/last-update/GetLastAttributeDate');
Future<DateTime?> getLastAdministrationDate() async => _fetchLastUpdateDate('/last-update/GetLastAdministrationDate');
Future<DateTime?> getLastCashtrayDate() async => _fetchLastUpdateDate('/last-update/GetLastCashtrayDate');
Future<DateTime?> getLastMoneyCountDate() async => _fetchLastUpdateDate('/last-update/GetLastMoneyCountDate');
Future<DateTime?> getLastMoneyCountListDate() async => _fetchLastUpdateDate('/last-update/GetLastMoneyCountListDate');
Future<DateTime?> getLastPromotionDate() async => _fetchLastUpdateDate('/last-update/GetLastPromotionDate');
Future<DateTime?> getLastPromotionLineDate() async => _fetchLastUpdateDate('/last-update/GetLastPromotionLineDate');
Future<DateTime?> getLastPositionDate() async => _fetchLastUpdateDate('/last-update/GetLastPositionDate');

Future<DateTime?> _fetchLastUpdateDate(String url) async {
  try {
    final r = await dio.get(url);
    if (r.data == null) return null;
    
    // Some endpoints return a JSON object, others return a raw string. Handle both.
    String? dateStr;
    if (r.data is Map) {
      dateStr = r.data['date']?.toString();
    } else {
      dateStr = r.data.toString();
    }
    
    if (dateStr == null || dateStr.isEmpty) return null;
    return DateTime.tryParse(dateStr.replaceAll('"', ''));
  } catch (e) {
    print('Error fetching last update date for $url: $e');
    return null; // Silent fail, assume no date so we might force fetch if local is empty
  }
}

// ---------------------------------------------------------------------------
// NEW ORDER MANAGEMENT ENDPOINTS (v1.3.00+)
// ---------------------------------------------------------------------------

/// Changes the customer assigned to an order and reapplies pricing/discount rules.
Future<Map<String, dynamic>> changeCustomerOrder(
  dynamic orderId,
  dynamic customerId,
) async {
  final url = '/sale-orders/ChangeCustomer';
  try {
    final r = await dio.post(
      url,
      data: {
        'orderId': orderId,
        'customerId': customerId,
      },
    );
    final m = r.data is Map ? r.data as Map<String, dynamic> : {};
    return {
      'isSuccessful': m['isSuccessful'] ?? false,
      'data': m['data'] ?? {},
      'message': m['message'] ?? '',
    };
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

/// Changes the salesperson assigned to an order.
Future<Map<String, dynamic>> changeSalesmanOrder(
  dynamic orderId,
  dynamic saleEmployeeId,
) async {
  final url = '/sale-orders/ChangeSalesman';
  try {
    final r = await dio.post(
      url,
      data: {
        'orderId': orderId,
        'saleEmployeeId': saleEmployeeId,
      },
    );
    final m = r.data is Map ? r.data as Map<String, dynamic> : {};
    return {
      'isSuccessful': m['isSuccessful'] ?? false,
      'data': m['data'] ?? {},
      'message': m['message'] ?? '',
    };
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

/// Applies a configured discount to an order.
Future<Map<String, dynamic>> applyDiscountOrder(
  dynamic orderId,
  dynamic discountId,
) async {
  final url = '/sale-orders/ApplyDiscount';
  try {
    final r = await dio.post(
      url,
      data: {
        'orderId': orderId,
        'discountId': discountId,
      },
    );
    final m = r.data is Map ? r.data as Map<String, dynamic> : {};
    return {
      'isSuccessful': m['isSuccessful'] ?? false,
      'data': m['data'] ?? {},
      'message': m['message'] ?? '',
    };
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

/// Adds a generic product to an order with complete pricing and tax information.
Future<Map<String, dynamic>> addGenericProductOrder({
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

    final r = await dio.post(url, data: body);
    final m = r.data is Map ? r.data as Map<String, dynamic> : {};
    return {
      'isSuccessful': m['isSuccessful'] ?? false,
      'data': m['data'] ?? {},
      'message': m['message'] ?? '',
    };
  } catch (e) {
    await saveLog('ERROR', 'POST $url', e);
    rethrow;
  }
}

/// Removes an order line with optional deletion report.
/// Updated to support the new printDeletionReport flag.
Future<Map<String, dynamic>> removeOrderLineWithReport(
  dynamic orderLineId,
  dynamic reason, {
  bool printDeletionReport = false,
}) async {
  final url = '/sale-orders/RemoveOrderline';
  try {
    final r = await dio.post(
      url,
      queryParameters: q({
        'orderLineId': orderLineId,
        'reason': reason,
        'printDeletionReport': printDeletionReport,
      }),
    );
    return r.data is Map
        ? r.data as Map<String, dynamic>
        : {'isSuccessful': false, 'data': r.data};
  } catch (e) {
    await saveLog('ERROR', 'DELETE $url', e);
    rethrow;
  }
}
