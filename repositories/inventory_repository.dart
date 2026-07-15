import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepository();
});

class InventoryRepository {
  InventoryRepository();
  Future getInventoryLists() async {
    var url = ("/inventory_list/getAll");
    try {
      final response = await dio.get(url);
      print(response.data);
      var result = (response.data);
      // return result;
      if (result?["isSuccessful"] ?? false) {
        return result?["data"] ?? [];
      } else {
        // If isSuccessful is false, throw error with message
        final errorMessage = result?["message"] ?? 'Failed to load inventories';
        throw Exception(errorMessage);
      }
    } on ServerException {
      rethrow;
    }
  }

  Future getInventoryListById(String id) async {
    var url = ("/inventory_list/GetById?inventoryListId=$id");
    try {
      final response = await dio.get(url);
      print(response.statusCode);
      var result = (response.data);
      if (result?["isSuccessful"] ?? false) {
        return result?["data"];
      } else {
        return null;
      }
    } on ServerException {
      rethrow;
    }
  }

  Future getInventories(int offset) async {
    var url = ("/inventory/getAll");
    try {
      final response = await dio.get(url);
      print(response.statusCode);
      var result = (response.data);
      if (result?["isSuccessful"] == true) {
        return result?["data"] ?? [];
      } else {
        return [];
      }
    } on ServerException {
      rethrow;
    }
  }
}
