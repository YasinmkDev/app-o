import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/api_services.dart';
import '../../../services/dio_services/server_exceptions.dart';

final mailServerRepositoryProvider = Provider<MailServerRepository>((ref) {
  return MailServerRepository();
});

class MailServerRepository {
  /// Get all mail servers by branch ID
  ///
  /// [branchId] - The branch ID to filter by
  /// [fromDateTime] - Optional date time filter (string format)
  ///
  /// Returns a list of mail servers
  Future<List<dynamic>> getAllByBranchId({
    required String branchId,
    String? fromDateTime,
  }) async {
    final url = '/mail-server/GetAllByBranch';

    try {
      final queryParams = <String, dynamic>{
        'branchId': branchId,
      };
      if (fromDateTime != null && fromDateTime.isNotEmpty) {
        queryParams['fromDateTime'] = fromDateTime;
      }

      final response = await dio.get(url, queryParameters: queryParams);
      final result = response.data as Map<String, dynamic>?;
      if (result == null) return [];
      if (result['isSuccessful'] == true) {
        final data = result['data'];
        return data is List<dynamic> ? data : [];
      }
      return [];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  /// Get mail server by ID
  ///
  /// [id] - The mail server ID
  ///
  /// Returns the mail server data or null if not found
  Future<Map<String, dynamic>?> getById(String id) async {
    final url = '/mail-server/GetById';

    try {
      final response = await dio.get(url, queryParameters: {'id': id});
      final result = response.data as Map<String, dynamic>?;
      if (result == null) return null;
      if (result['isSuccessful'] == true) {
        return result['data'] as Map<String, dynamic>?;
      }
      return null;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  /// Get mail servers by dynamic filter
  ///
  /// [conditions] - List of filter conditions, each with:
  ///   - fieldName: string
  ///   - operator: string
  ///   - value: string
  ///   - logicalOperator: string
  /// [offSet] - Offset for pagination (default: 0)
  ///
  /// Returns a list of mail servers matching the filter
  Future<List<dynamic>> getByDynamicFilter({
    required List<Map<String, dynamic>> conditions,
    int offSet = 0,
  }) async {
    final url = '/mail-server/GetByDynamicFilter';

    try {
      final requestBody = {
        'conditions': conditions,
      };

      final response = await dio.post(
        url,
        queryParameters: {'offSet': offSet},
        data: requestBody,
      );

      final result = response.data as Map<String, dynamic>?;
      if (result == null) return [];
      if (result['isSuccessful'] == true) {
        final data = result['data'];
        return data is List<dynamic> ? data : [];
      }
      return [];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Create a new mail server
  ///
  /// [body] - Map containing mail server data:
  ///   - companyId: string (from defaultCompany)
  ///   - mailServerName: string
  ///   - emailPassword: string
  ///   - emailSender: string (company email)
  ///   - emailUsername: string (signed user username)
  ///   - emailServer: string
  ///   - emailPort: int
  ///   - emailUseSSL: bool
  ///   - defaultAccount: bool
  ///   - useSendgridEmails: bool
  ///   - sendgridKey: string
  ///   - jsonFile: string (optional)
  ///   - jsonFileName: string (optional)
  ///   - customFields: Map<String, dynamic> (optional)
  ///   - employeeId: string
  ///   - branchId: string
  ///
  /// Returns the API response
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    const url = '/mail-server/Create';

    try {
      final response = await dio.post(url, data: body);
      final result = response.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Update an existing mail server
  ///
  /// [body] - Map containing mail server data (must include mailServerId):
  ///   - mailServerId: string (required for update)
  ///   - companyId: string (from defaultCompany)
  ///   - mailServerName: string
  ///   - emailPassword: string
  ///   - emailSender: string (company email)
  ///   - emailUsername: string (signed user username)
  ///   - emailServer: string
  ///   - emailPort: int
  ///   - emailUseSSL: bool
  ///   - defaultAccount: bool
  ///   - useSendgridEmails: bool
  ///   - sendgridKey: string
  ///   - jsonFile: string (optional)
  ///   - jsonFileName: string (optional)
  ///   - customFields: Map<String, dynamic> (optional)
  ///   - employeeId: string
  ///   - branchId: string
  ///
  /// Returns the API response
  Future<Map<String, dynamic>> update(Map<String, dynamic> body) async {
    const url = '/mail-server/Update';

    try {
      final response = await dio.post(url, data: body);
      final result = response.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Delete a mail server
  ///
  /// [id] - The mail server ID to delete
  ///
  /// Returns the API response
  Future<Map<String, dynamic>> delete(String id) async {
    const url = '/mail-server';

    try {
      final response = await dio.delete(url, data: {'id': id});
      final result = response.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    }
  }
}
