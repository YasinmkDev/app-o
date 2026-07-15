import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';

final stationsRepositoryProvider = Provider<StationRepository>((ref) {
  return StationRepository();
});

class StationRepository {
  StationRepository();

  Future<List<dynamic>> getAllStations() async {
    const url = '/station/GetByDynamicFilter';
    try {
      return await fetchAllPaginated(url);
    } on ServerException {
      rethrow;
    }
  }

  Future getStationsByBranch(branchId) async {
    String url = "/station/getByBranch";
    try {
      final response = await dio.get(url);
      print("get all stations");
      print(response.statusCode);
      var result = (response.data);

      // Handle both direct list and wrapped response
      if (result is Map && result.containsKey('isSuccessful')) {
        if (result['isSuccessful'] == true && result['data'] != null) {
          return result['data'] as List;
        }
        // If isSuccessful is false, throw error with message
        final errorMessage =
            result['message'] ?? 'Failed to load stations by branch';
        throw Exception(errorMessage);
      } else if (result is List) {
        return result;
      }
      return [];
    } on ServerException {
      rethrow;
    }
  }

  /// Create a new station
  Future<Map<String, dynamic>> createStation(
      Map<String, dynamic> stationData) async {
    print(stationData);
    String url = "/station/add";
    try {
      final response = await dio.post(url, data: stationData);
      var result = response.data;
      print(result);
      return result;
    } on ServerException {
      rethrow;
    }
  }

  /// Update an existing station
  Future<Map<String, dynamic>> updateStation(
      Map<String, dynamic> stationData) async {
    String url = "/station/Update";
    try {
      final response = await dio.post(url, data: stationData);
      var result = response.data;
      return result;
    } on ServerException {
      rethrow;
    }
  }

  /// Delete a station
  Future<Map<String, dynamic>> deleteStation({
    required String id,
    required String employeeId,
    required String branchId,
  }) async {
    String url = "/station/Delete";
    try {
      final response = await dio.post(
        url,
        queryParameters: {
          'id': id,
          'employeeId': employeeId,
          'branchId': branchId,
        },
      );
      var result = response.data;
      return result;
    } on ServerException {
      rethrow;
    }
  }
}
