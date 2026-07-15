import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../models/administration.dart';
import '../../models/user.dart';
import '../../pages/inventories/models/item.dart';
import '../dio_services/dio_client.dart';
import '../dio_services/server_exceptions.dart';
import '../log_service.dart';

http.Client client = http.Client();
DioClient dio = DioClient();
Future loginUser(String userName,String password) async {
  var url = Uri.parse('$baseUrl/user/loginbackend?username=$userName&password=$password');
  print(userName+"/"+password);
  http.Response response;
  response = await http.get(url,
      headers:  {"Authorization":"Bearer $token"});
  print("is the respone");
  print(response.body);
  print(response.statusCode);
  final result = jsonDecode(response.body);
  if(result.isNotEmpty) {
    return result;
  }else{
    return null;
  }
}
Future getApiAuthKey() async {
  var url = ('/security/createTokenByKey/APIKey123');
  try {
    final response = await dio.get(url);
    print(response.statusCode);
    final result = (response.data);
    return result;
  }on ServerException{
    rethrow;
  }
}
Future getItemByBarcode(String barcode) async {
  try {
    final url = '/items/GetItemsByBarcode?barcode=$barcode&showPicture=true';
    final response = await dio.get(url);
    print(response.statusCode);
    if (response.statusCode == 200) {
      final result = response.data;
      final data = result?["data"];
      if (result?["isSuccessful"] == true && data is List && data.isNotEmpty) {
        return data[0];
      }
      return null;
    } else {
      return null;
    }
  } catch (error) {
    await LogService().log('ERROR', 'getItemByBarcode exception',
        stackTrace: error.toString());
    rethrow;
  }
}

Future getInventoryBalance(String itemId, String inventoryListId,
    String matrixId, String branchId) async {
  try {
    print(itemId);
    print(inventoryListId);
    print(matrixId);
    print(branchId);
    final url =
        "/inventory/getBalance?itemId=$itemId&inventoryListId=$inventoryListId&matrixId=$matrixId&branchId=$branchId";
    final response = await dio.get(url);
    print(response.statusCode);
    print("is the body");
    print(response.data);
    final data = response.data;
    if (data != null && data["isSuccessful"] == true) {
      return data["data"];
    }
    return null;
  } catch (error) {
    await LogService().log('ERROR', 'getInventoryBalance exception',
        stackTrace: error.toString());
    rethrow;
  }
}

Future getItems(int offset) async {
  // final token = await getApiAuthKey();
  var url = Uri.parse("$baseUrl/items and modifiers/getItems/$offset?ShowPicture=true");
  http.Response response;
  response = await http.get(url,headers: {"authorization":"Bearer $token"});
  print(response.body);
  var result = jsonDecode(response.body);
  List itemsMap = result as List;
  return itemsMap;
}
Future getAllItems() async {
  var url = ("/items and modifiers/getItems/?ShowPicture=true");
  try {
    final response = await dio.get(url);
    print(response.statusCode);
    var result = (response.data);
    List itemsMap = result as List;
    return itemsMap;
  } on ServerException {
    rethrow;
  }
}

Future<String> getItemCategory(String categoryId) async {
  // final token = await getApiAuthKey();
  try{
    print(categoryId);
    var url = Uri.parse("$baseUrl/item_categories/GetById?id=$categoryId");
    http.Response response;
    response = await http.get(url, headers: {"Authorization": "Bearer $token"});
    // log(response.body);
    print(response.body);
    var result = jsonDecode(response.body);
    if(result["isSuccesful"]??false){
    return result["data"]!=null?result["data"]["category_name"]:"";
    }
    return"";
  }catch(error){
    rethrow;
  }
}

Future getItemImage(String itemId) async {
  // final token = await getApiAuthKey();
  var url = Uri.parse("$baseUrl/items and modifiers/getImageStream/$itemId");
  http.Response response;
  response = await http.get(url,headers: {"Authorization":"Bearer $token"});
  if(response.statusCode == 500 ||response.statusCode == 503){
    showErrorToast(response.statusCode.toString()+" -> Server Error: please contact the Administrator");
    showErrorToast(response.statusCode.toString()+" -> Server Error: please contact the Administrator");
  }
  var result =  jsonDecode(response.body);
  final base64 = result[0];
  final bytes = base64Decode(base64);
  return bytes;
}
Future addAdministration(Administration administration, context) async {
  print(administration.toMap());
  var url = Uri.parse('$baseUrl/administration/create');
  http.Response response;
  response = await client.post(url,
      body: jsonEncode(administration.toMap()),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      });
  print(response.statusCode);
  print(response.body);
  return response.statusCode;
}

Future updateAdministration(Map administration,String employeeId) async {
  Map body = {
    "administrationName": administration["name"],
    "administrationValue":  administration["value"],
    "administrationId":  administration["administrationId"],
    "employeeId": employeeId,
    "branchId": nullId,
    "companyId": nullId
  };
  var url = Uri.parse('$baseUrl/administration/updateById');
  http.Response response;
  response = await http.post(body: jsonEncode(body),url, headers: {
    "Authorization": "Bearer $token",
    "Content-Type": "application/json"
  });
  print(response.statusCode);
  return response.statusCode;
}
Future getAdministrationsByBranch(branchId, context) async {
  var url = ("/administration/GetAllByBranch/$branchId");
  try {
    final response = await dio.get(url);
    print(response.statusCode);
    var result = (response.data);
    var itemsMap = result ;
    return itemsMap;
  } on ServerException {
    rethrow;
  }
}

Future getAdministrationByName(String adName,branchId) async {
  // final token = await getApiAuthKey();
  var url = Uri.parse('$baseUrl/administration/GetByName?name=$adName');
  http.Response response;
  try {
    response =
    await http.get(url,headers: {"Authorization":"Bearer $token"});
    print(response.body);
    print(response.statusCode);
    print(' is the body of get administration by name');
    final result = jsonDecode(response.body);
    return result.first;
  }catch(err){
    print(err);
  }
}
Future getItemInventory(String itemId) async {
  // String token = await getApiAuthKey();
  var url = Uri.parse('$baseUrl/items and modifiers/GetItemInventoryByItemId?itemId=$itemId');
  http.Response response;
  try {
    response =
    await client.get(url,headers:
    {"Authorization":"Bearer $token"}
    );
    print(response.statusCode);
    final result = jsonDecode(response.body);
    print(result);
    return result;
  }catch(err){
    print(err);
  }
}

Future getUserById(String id) async {
  var url = Uri.parse('$baseUrl/user/GetById?id=$id');
  http.Response response;
  try{
    response = await http.get(url, headers: {
      'content-type': 'application/json',
      "connection": "keep-alive",
      'accept': 'application/json',
      "authorization": "bearer $token"
    });
    print(response.statusCode);
    log(response.body);
    print("is the response");
    final result = jsonDecode(response.body);
    User? user;
    if(result["data"]!=null) {
      user = User.fromMap(result["data"]);
      return user;
    }else{
      return null;
    }
  }catch(error){
    rethrow;
  }
}

Future getMatrixByItemId(String id) async {
  var url = Uri.parse('$baseUrl/item_matrix/getMatrixesByItemId/$id');
  http.Response response;
  response =
  await http.get(url,   headers:  {"Authorization":"Bearer $token"});
  print(response.body);
  print(response.statusCode);
  final result = jsonDecode(response.body);
  Map ? matrix;
  if(result.isNotEmpty) {
    matrix = result[0];
  }
  return matrix;
}
Future getMatrixAttributes() async {
  var url = Uri.parse('$baseUrl/matrix_attributes/GetAll');
  http.Response response;
  try {
    response = await http.get(url, headers: {"Authorization": "Bearer $token"});
    print(response.statusCode);
    final result = jsonDecode(response.body);
    List matrix = [];
    if (result != null) {
      matrix = result;
    }
    print(matrix);
    return matrix;
  } catch(error) {
    rethrow;
  }
}

Future getAllMatrix() async {
  var url = Uri.parse('$baseUrl/item_matrix/GetAll');
  http.Response response;
  try {
    response = await http.get(url, headers: {"Authorization": "Bearer $token"});
    print(response.statusCode);
    final result = jsonDecode(response.body);
    List matrix = [];
    if (result.isNotEmpty) {
      matrix = result;
    }
    print(matrix);
    return matrix;
  } on ServerException {
    rethrow;
  }
}

Future getAdministrationValue(String adName) async {
  var url = Uri.parse('$baseUrl/administration_by_administration_name.php');
  http.Response response;
  response =
  await http.post(url, body: {"administration_name": adName});
  if(response.statusCode == 500 ||response.statusCode == 503){
    showErrorToast(response.statusCode.toString()+" -> Server Error: please contact the Administrator");
    showErrorToast(response.statusCode.toString()+" -> Server Error: please contact the Administrator");
  }
  final result = jsonDecode(response.body);

  Map ? adValue;
  adValue =  result[0];
  return adValue;
}

Future addInventoryCountingLines(Map<String,dynamic> lines) async {
  // Resolve measure unit from local administration (this app uses getLocalAdministrationByName for parameters)
  final defaultMeasure = getLocalAdministrationByName(defaultMeasureKey);
  lines["measureUnitId"] = defaultMeasure?["administrationValue"]?.toString() ?? lines["measureUnitId"] ?? nullId;

  print(jsonEncode(lines));
  print("is the lines encoded");
  var url = Uri.parse('$baseUrl/inventory_counting/addSingleLine');
  http.Response response;
  try{
    response = await http.post(url, body: jsonEncode(lines), headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json"
    });
    print(response.statusCode);
    print(response.body);
    return response.statusCode;
  }catch(error){
    rethrow;
  }
}
Future addInventoryMovementLine(Map<String,dynamic> lines) async {
  print(lines);
  print(" is the lines");
  var url = Uri.parse('$baseUrl/inventory_movement/addLine');
  http.Response response;
  try {
    response = await http.post(url, body: jsonEncode(lines),
        headers: {"Authorization": "Bearer $token",
          "Content-Type": "application/json"
        });
    print(response.statusCode);
    print(response.body);
    return response.statusCode;
  }catch (err){
    print(err);
  }
}
Future addReceivingOrderLine(Map<String,dynamic> lines) async {
  print(" is the lines");
  print(lines);
  try{
    var url = Uri.parse('$baseUrl/receiving_order/addReceivingOrder');
    http.Response response;
    response = await http.post(url, body: jsonEncode(lines), headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json"
    });
    print(response.statusCode);
    print(response.body);
    return response.statusCode;
  }catch(error){
    print(error);
    rethrow;
  }
}
Future addReturningOrderLine(Map<String,dynamic> lines) async {
  print(lines);
  print(" is the lines");
  var url = Uri.parse('$baseUrl/return_order/addReturnOrder');
  http.Response response;
  response = await http.post(url, body: jsonEncode(lines),
      headers: {"Authorization": "Bearer $token",
        "Content-Type" : "application/json" });
  print(response.statusCode);
  print(response.body);
  return response.statusCode;
}
Future updateInventoryCountingLines(String id,int quantity,String lotNo,String reason) async {
  print(id);
  print(quantity);
  print(reason);
  var url = Uri.parse('''$baseUrl/inventory_counting/UpdateInventoryCountingLinesByInventoryCountingId?inventoryCountingId=$id&quantity=${quantity}&lotNo=${lotNo}&reason=$reason''');
  http.Response response;
  try{
    response =
    await http.post(url, headers: {
      "Authorization": "Bearer $token"

    });
    print(response.statusCode);
    return response.statusCode;
  }catch (error){
    rethrow;
  }
}
Future increaseItemInventory(String id,int quantity,String lotNo) async {
  print(id);
  print(quantity);
  lotNo = "121212";
  var url = Uri.parse('$baseUrl/inventory/Increase?inventoryId=$id&quantity=$quantity&lot_no=$lotNo');
  try{
    http.Response response;
    response =
    await http.post(url, headers: {
      "Authorization": "Bearer $token",
      "Content-Type" : "application/json"
    });
    print(response.statusCode);
    return response.statusCode;
  }catch (error){
    rethrow;
  }
}
Future decreaseItemInventory(String id,int quantity,String lotNo) async {
  var url = Uri.parse('$baseUrl/inventory/decrease?inventoryId=$id&quantity=$quantity&lot_no=$lotNo');
  http.Response response;
  response = await http.post(url, headers: {"Authorization":"Bearer $token"});
  print(response.statusCode);
  return response.statusCode;
}
Future adjustInventory(List<Item> items) async {
  final defaultMeasure = getLocalAdministrationByName(defaultMeasureKey);
  Map body = {
    "items": [],
    "destinationInventoryId": selectedInventory!["inventoryListId"],
    "employeeId": signedUser?.employeeId ??
        "00000000-0000-0000-0000-000000000000", // Must have user
    "branchId": branchId,
    "companyId": signedBranch != null
        ? signedBranch!["companyId"]
        : "00000000-0000-0000-0000-000000000000"
  };
  for (Item item in items) {
    body["items"].add({
      "itemId": item.itemId,
      "productName": item.name,
      "productBarcode": item.barcode,
      "sku": item.sku ?? "000",
      "inventoryMovementId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
      "itemMatrixId": "00000000-0000-0000-0000-000000000000",
      "measureUnitId": (defaultMeasure != null &&
              defaultMeasure["administrationValue"] != null &&
              defaultMeasure["administrationValue"].toString().isNotEmpty)
          ? defaultMeasure["administrationValue"]
          : nullId,
      "wmsPositionId": "00000000-0000-0000-0000-000000000000",
      "itemWmsSourcePositionId": "00000000-0000-0000-0000-000000000000",
      "quantity": item.quantity,
      "reason": item.reason ?? "",
      "inventoryEntryType": 25,
      "position": item.wmpPosition ?? item.position ?? "",
      "lotNO": item.lotNo ?? "",
      "serialNO": item.serialNo ?? ""
    });
  }
  print(body);
  try {
    final url = '/inventory_movement/AdjustInventoryQuantity';
    final response = await dio.post(url, data: body);
    print(response.statusCode);
    print(response.data);
    print("is the body");
    return response.data;
  } catch (error) {
    await LogService().log('ERROR', 'adjustInventory exception',
        stackTrace: error.toString());
    rethrow;
  }
}

Future updateItemInventory(List<Item> items, int entryType) async {
  final defaultMeasure = getLocalAdministrationByName(defaultMeasureKey);
  Map body = {
    "items": [],
    "destinationInventoryId": selectedInventory?["inventoryListId"] ?? nullId,
    "employeeId": signedUser?.employeeId ??
        "00000000-0000-0000-0000-000000000000", // Must have user
    "allowNegativeMovement": false,
    "zeroPriceOnMovement": false,
  };
  for (Item item in items) {
    body["items"].add({
      "itemId": item.itemId,
      "productName": item.name,
      "productBarcode": item.barcode,
      "sku": item.sku ?? "000",
      "measureUnitId": (defaultMeasure != null &&
              defaultMeasure["administrationValue"] != null &&
              defaultMeasure["administrationValue"].toString().isNotEmpty)
          ? defaultMeasure["administrationValue"]
          : nullId,
      "itemWmsSourcePositionId": "00000000-0000-0000-0000-000000000000",
      "wmsPositionId": "00000000-0000-0000-0000-000000000000",
      "inventoryEntryType": entryType,
      "quantity": item.quantity,
      "reason": item.reason ?? "",
      "position": item.wmpPosition ?? item.position ?? "",
      "lotNO": item.lotNo ?? "",
      "serialNO": item.serialNo ?? ""
    });
  }
  print(body);
  try {
    final url = '/inventory_movement/UpdateInventory';
    final response = await dio.post(url, data: body);
    print(response.statusCode);
    print(response.data);
    print("is the status");
    return response.data;
  } catch (error) {
    await LogService().log('ERROR', 'updateItemInventory exception',
        stackTrace: error.toString());
    rethrow;
  }
}
/// inventory list by id



Future updateLead(Map<String,dynamic> lead) async {
  print(lead);
  var url = Uri.parse('$baseUrl/update_lead.php');
  http.Response response;
  response = await http.post(url, body: lead);
  print(response.body);
  return response;
}



Future getInventoryCountings(int offset) async {
  try {
    final url = '/inventory_counting/getAll?offset=$offset';
    final response = await dio.get(url);
    print(response.statusCode);
    final result = response.data;
    return (result != null && result['isSuccessful'] == true && result['data'] != null)
        ? result['data']
        : [];
  } catch (err) {
    await LogService().log('ERROR', 'getInventoryCountings exception',
        stackTrace: err.toString());
    rethrow;
  }
}

/// Creates a new inventory counting. POST to /inventory_counting. Returns response body (e.g. isSuccessful, message).
Future addInventoryCounting(Map lines) async {
  try {
    print(jsonEncode(lines));
    print('is the lines encoded');
    final url = '/inventory_counting';
    final response = await dio.post(url, data: lines);
    print(response.statusCode);
    print(response.data);
    return response.data;
  } catch (error) {
    await LogService().log('ERROR', 'addInventoryCounting exception',
        stackTrace: error.toString());
    rethrow;
  }
}

/// Fetches all lines for one inventory counting (for Show All / details).
Future<List<dynamic>> getInventoryCountingLinesByCountingId(String inventoryCountingId) async {
  try {
    final response = await dio.get('/inventory_counting/getLinesByCountingId?id=$inventoryCountingId');
    final data = response.data;
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'] as List<dynamic>;
    return [];
  } catch (error) {
    await LogService().log('ERROR', 'getInventoryCountingLinesByCountingId exception', stackTrace: error.toString());
    return [];
  }
}

Future getInventoryMovements(int offset) async {
  print(offset);
  print("is the offset");
  var url = Uri.parse("$baseUrl/inventory_movement/GetAll?offset=$offset");
  http.Response response;
  // try{
  response = await http.get(url, headers: {"Authorization": "Bearer $token"});
  print(response.statusCode);
  var result = jsonDecode(response.body);
  List inMovements = result as List;
  return inMovements;
  // }catch (error){
  //   rethrow;
  // }
}
Future getOrderReceivings(int offset) async {
  var url = Uri.parse("$baseUrl/receiving_order/get/$offset");
  http.Response response;
  try{
    response = await http.get(url, headers: {"Authorization": "Bearer $token"});
    print(response.statusCode);
    print(response.body);
    var result = jsonDecode(response.body);
    if(result !=null || result.isNotEmpty) {
      List orders = result;
      return orders;
    }else{
      return [];
    }
  }catch(error){
    rethrow;
  }
}
Future getInventoryReturnings(int offset) async {
  var url = ("/return_order/Get/$offset");
  try{
    final response = await dio.get(url);
    print(response.statusCode);
    print(response.data);
    var result = (response.data);
    List returns = result as List;
    return returns;
  }on ServerException{
    rethrow;
  }
}
Future getInventories(int offset) async {
  var url = Uri.parse("$baseUrl/inventory/getall");
  http.Response response;
  try{
    response = await http.get(url, headers: {"Authorization": "Bearer $token"});
    print(response.statusCode);
    var result = jsonDecode(response.body);
    List maps = result as List;
    return maps;
  }catch(error){
    rethrow;
  }}


/// catalogs
Future getItemImages(String itemId) async {
  var url = Uri.parse("$baseUrl/get_item_images.php");
  http.Response response;
  response = await http.get(url,headers:  {"Authorization":"Bearer $token"});
  print(response.body);
  if(response.statusCode == 500 ||response.statusCode == 503){
    showErrorToast(response.statusCode.toString()+" -> Server Error: please contact the Administrator");
    showErrorToast(response.statusCode.toString()+" -> Server Error: please contact the Administrator");
  }
  var result= jsonDecode(response.body) ;
  List itemsMap = result as List;
  print(itemsMap);
  return itemsMap;
}

Future getInventoryCountingLines(String itemId,String inventoryCountingId) async {
  print(itemId);
  print(inventoryCountingId);
  var url = Uri.parse('$baseUrl/inventory_counting/getLinesByIdAndItemId?id=$inventoryCountingId&itemId=$itemId');
  http.Response response;
  try {
    response =
    await http.get(url, headers: {"Authorization": "Bearer $token"});
    // print(response.body);
    print(response.statusCode);
    print("is the status of get Inventory counting line");
    final result = jsonDecode(response.body);
    return result.isNotEmpty ? result[0] : null;
  }catch(error){
    rethrow;
  }
}
Future getInventoryMovementLines(String inventoryMovementId) async {
  var url = Uri.parse('$baseUrl/inventory_lines_by_item_id.php');
  http.Response response;
  response =
  await http.post(url, body: {"inventory_movement_id":inventoryMovementId});
  if(response.statusCode == 500 ||response.statusCode == 503){
    showErrorToast(response.statusCode.toString()+" -> Server Error: please contact the Administrator");
    showErrorToast(response.statusCode.toString()+" -> Server Error: please contact the Administrator");
  }
  print(response.body);
  final result = jsonDecode(response.body);
  return result.isNotEmpty? result[0] : null;
}

/// inventory list

Future getInventoryLists() async {
  var url = ("/inventory_list/getAll");
  try {
    final response = await dio.get(url);
    print(response.statusCode);
    var result = (response.data);
    List maps = result as List;
    return maps;
  }on ServerException{
    rethrow;
  }
}
Future getInventoryListById(String id) async {
  var url = ("/inventory_list/GetById/$id");
  try {
    final response = await dio.get(url);
    print(response.statusCode);
    var result = (response.data);
    Map maps = result;
    return maps;
  }catch(error){
    rethrow;
  }
}

/// Fetches WMS entries for an item in an inventory list. Returns { isSuccessful, data, message }.
Future getWMSEntries(String inventoryListId, String itemId) async {
  try {
    final url =
        '/inventory_movement/GetWmsEntries?inventoryListId=$inventoryListId&itemId=$itemId';
    final response = await dio.get(url);
    print(response.statusCode);
    print(response.data);
    print('is the wms body');
    return response.data;
  } catch (error) {
    await LogService()
        .log('ERROR', 'getWMSEntries exception', stackTrace: error.toString());
    rethrow;
  }
}

Future getAllInventoryBalances() async {
  var url = ("/inventory_balance/GetAll");
  try {
    final response = await dio.get(url);
    print(response.statusCode);
    var result = (response.data);
    List maps = result["result"] as List;
    return maps;
  }on ServerException{
    rethrow;
  }
}
Future addSignature(Map<String,dynamic> signature) async {
  print(signature);
  // token = await getApiAuthKey();
  var url = Uri.parse('$baseUrl/ordersignature');
  http.Response response;
  response = await http.post(url, body:jsonEncode(signature), headers: {"Authorization": "Bearer $token",
    "Content-Type" : "application/json"});
  print(response.statusCode);
  if(response.statusCode == 500 ||response.statusCode == 503){
    showErrorToast(response.statusCode.toString()+" -> Server Error: please contact the Administrator");
    showErrorToast(response.statusCode.toString()+" -> Server Error: please contact the Administrator");
  }
  print(response.body);
  return response;
}
/// license
Future checkMobileLicense(String licenseKey, String hardWareKey,String machineName ,String productType,) async {
  print(licenseKey);
  print(hardWareKey);
  print(productType);
  print("is the machine name");
  var uri = Uri.parse("https://licenseauth.cizaro.com/api/CheckLicenseSelect?licenseKey=$licenseKey&hardwareKey=$hardWareKey&machineName=$machineName&productType=$productType&password=260be6c3-bf19-4344-ba0f-cf5f2a79ca89");
  http.Response response;
  try {
    response = await http.get(uri,headers: {
      "Content-Type": "application/json"
    });
    print(response.statusCode);
    print((response.body));
    return jsonDecode(response.body).first.last;
  } on ServerException {
    rethrow;
  }
}
/// branches

Future getBranchById(String branchId) async {
  var url = Uri.parse("$baseUrl/branch/get/$branchId");
  http.Response response;
  try {
    response =
    await client.get(url, headers: {"Authorization": "Bearer $token"});
    print(response.statusCode);
    if (response.body.isNotEmpty) {
      var result = jsonDecode(response.body);
      return result;
    } else {
      return null;
    }
  } on ServerException {
    rethrow;
  }
}

