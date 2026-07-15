import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';

final companiesRepositoryProvider = Provider<CompanyRepository>((ref) {
  return CompanyRepository();
});

class CompanyRepository {
  CompanyRepository();

  Future getAllCompanies() async {
    String url = "/company/GetAll";
    try {
      final response = await dio.get(url);
      print("get all companies");
      print(response.statusCode);
      var result = response.data;
      if (result?["isSuccessful"] ?? false) {
        return result?["data"] ?? [];
      }
      // If not wrapped in isSuccessful, try direct list
      if (result is List) {
        return result;
      }
      return [];
    } on ServerException {
      rethrow;
    }
  }

  /// Create a new company
  Future<Map<String, dynamic>> createCompany(
      Map<String, dynamic> companyData) async {
    String url = "/company/Create";
    try {
      final response = await dio.post(url, data: companyData);
      var result = response.data;
      print(result);
      return result;
    } on ServerException {
      rethrow;
    }
  }

  /// Update an existing company
  Future<Map<String, dynamic>> updateCompany(
      Map<String, dynamic> companyData) async {
    String url = "/company/Update";
    try {
      final response = await dio.post(url, data: companyData);
      var result = response.data;
      return result;
    } on ServerException {
      rethrow;
    }
  }

  /// Delete a company
  Future<Map<String, dynamic>> deleteCompany(String companyId) async {
    String url = "/company";
    try {
      final response =
          await dio.delete(url, queryParameters: {'id': companyId});
      var result = response.data;
      return result;
    } on ServerException {
      rethrow;
    }
  }
}
