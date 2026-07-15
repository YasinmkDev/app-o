import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:resturantpos/services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';

final branchesRepositoryProvider = Provider<BranchRepository>((ref) {
  return BranchRepository();
});

class BranchRepository {
  BranchRepository();

  Future getAllBranches() async {
    print("get all branches called");
    String url = "/branch/GetAll";
    try {
      final response = await dio.get(url);
      print("${response.statusCode} is the branch status");
      print(response.data);
      var result = response.data;
      if (result?["isSuccessful"] ?? false) {
        return result?["data"] ?? [];
      }
      // If isSuccessful is false, throw error with message
      final errorMessage = result?["message"] ?? 'Failed to load branches';
      throw Exception(errorMessage);
    } on ServerException {
      rethrow;
    }
  }

  /// cache system in hive db.
  Future<void> saveBranchesLocally({
    required List branches,
  }) async {
    final branchBox = await Hive.openBox("branches");

    await branchBox.add(branches);
  }

  Future<List> fetchAllBranchesFromHive() async {
    print("getting branches from hive");
    final branchBox = await Hive.openBox("branches");
    final localBranches = branchBox.values.toList();
    return localBranches;
  }

  Future getAllLocalBranches(context) async {
    try {
      final branches = await fetchAllBranchesFromHive();
      if (branches.toList().isEmpty) {
        print("they are empty");
        final serverResponse = await getAllBranches();
        await saveBranchesLocally(branches: serverResponse);
        final localBranches = await fetchAllBranchesFromHive();
        return localBranches;
      } else {
        print("they are not empty");
        return branches;
      }
    } catch (e) {
      throw (e);
    }
  }

  /// Create a new branch
  Future<Map<String, dynamic>> createBranch(Map<String, dynamic> branchData) async {
    String url = "/branch/add";
    try {
      final response = await dio.post(url, data: branchData);
      var result = response.data;
      print(result);
      return result;
    } on ServerException {
      rethrow;
    }
  }

  /// Update an existing branch
  Future<Map<String, dynamic>> updateBranch(Map<String, dynamic> branchData) async {
    String url = "/branch/Update";
    try {
      final response = await dio.put(url, data: branchData);
      var result = response.data;
      return result;
    } on ServerException {
      rethrow;
    }
  }

  /// Delete a branch
  Future<Map<String, dynamic>> deleteBranch(String branchId) async {
    String url = "/branch/Delete";
    try {
      final response = await dio.post(url, queryParameters: {'id': branchId});
      var result = response.data;
      return result;
    } on ServerException {
      rethrow;
    }
  }
}
