import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants.dart';
import '../models/customer.dart';
import '../services/api_services.dart' show dio;
import '../services/dio_services/server_exceptions.dart';
import "package:http/http.dart"as http;

class CustomerRepository {

  http.Client client = http.Client();

  Future<dynamic> addCustomer(Map customer) async {
    print(customer);
    print("is adding customer");
    var url = Uri.parse('$baseUrl/customer/Create');
    try {
      http.Response response;
      response = await client.post(url,
          body: jsonEncode(customer),
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json"
          });
      print(response.statusCode);
      print(response.body);

      // New API: returns a JSON map with isSuccessful, data, message, etc.
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          // Attach status code for extra context if not already present
          return {
            ...decoded,
            'statusCode': decoded['statusCode'] ?? response.statusCode,
          };
        }
      } catch (_) {
        // Fallback handled below
      }

      // Fallback for legacy / non‑JSON responses
      return <String, dynamic>{
        'isSuccessful': response.statusCode >= 200 && response.statusCode < 300,
        'data': null,
        'statusCode': response.statusCode,
        'message': response.reasonPhrase ?? '',
      };
    } catch (err) {
      return <String, dynamic>{
        'isSuccessful': false,
        'data': null,
        'statusCode': null,
        'message': err.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateCustomer(Customer customer) async {
    print(jsonEncode(customer.toJson()));
    print(" Updating customer");
    var url = Uri.parse('$baseUrl/customer/Update');
    try {
      http.Response response;
      response = await client.post(url,
          body: jsonEncode(customer.toJson()),
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json"
          });

      print(response.statusCode);
      print(response.body);

      // New API: returns a JSON map with isSuccessful, data, message, etc.
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return {
            ...decoded,
            'statusCode': decoded['statusCode'] ?? response.statusCode,
          };
        }
      } catch (_) {
        // Fallback handled below
      }

      // Fallback for legacy / non‑JSON responses
      return <String, dynamic>{
        'isSuccessful': response.statusCode >= 200 && response.statusCode < 300,
        'data': null,
        'statusCode': response.statusCode,
        'message': response.reasonPhrase ?? '',
      };
    } catch (err) {
      return <String, dynamic>{
        'isSuccessful': false,
        'data': null,
        'statusCode': null,
        'message': err.toString(),
      };
    }
  }

  /// GET `/customer/GetAllByBranch?branchId=` — branch-scoped list (shared [dio]).
  Future<List<dynamic>> getAllCustomersByBranch(String branchId) async {
    final id = branchId.trim();
    print(id);
    if (id.isEmpty) {
      throw Exception('branchId is required');
    }
    try {
      // No extra Future.timeout here: it could race with Dio's timers and the
      // request queue — a slow/large body could hit the cap after headers (200).
      // Large branch customer lists may need a longer receive window than default.
      final response = await dio.get(
        '/customer/GetAllByBranch',
        queryParameters: {'branchId': id},
        options: Options(
          receiveTimeout: const Duration(minutes: 5),
        ),
      );
      return _parseCustomersEnvelope(response.data);
    } on ServerException catch (e) {
      throw Exception(e.toString());
    }
  }

// =============== Repository ===============

  final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
    // TODO: override this in your app's ProviderScope with real baseUrl/token.
    return CustomerRepository();
  });
}

List<dynamic> _parseCustomersEnvelope(dynamic result) {
  if (result is! Map) {
    throw Exception('Failed to load customers');
  }
  final map = Map<String, dynamic>.from(result);
  if (map['isSuccessful'] == true) {
    final data = map['data'];
    if (data is List) {
      return List<dynamic>.from(data);
    }
    return [];
  }
  final msg = map['message']?.toString();
  throw Exception(
    (msg != null && msg.isNotEmpty) ? msg : 'Failed to load customers',
  );
}