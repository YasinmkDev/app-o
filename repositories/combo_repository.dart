// combo_repository.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/services/dio_services/server_exceptions.dart';

import '../services/api_services.dart'; // for global `dio`

final comboRepositoryProvider = Provider<ComboRepository>((ref) => ComboRepository());

class ComboRepository {
  ComboRepository();

  /// --- helpers -------------------------------------------------------------

  /// Unwraps either a raw List response or a { isSuccesful, data: [...] } envelope.
  List<dynamic> _asList(dynamic data) {
    if (data is List) return data;
    if (data is Map){
      print("you are in the if");
      return List<dynamic>.from(data['data']??[]);
    }
    return [];
  }

  /// --- queries -------------------------------------------------------------

  Future<List<dynamic>> getAllComboGroup() async {
    const String url = '/combo-group/getAll';
    try {
      final res = await dio.get(url);
      return _asList(res.data);
    } on ServerException {
      rethrow;
    }
  }

  Future<List<dynamic>> getAllComboListGroup() async {
    const String url = '/combo-list-group/GetAll';
    try {
      final res = await dio.get(url);
      return _asList(res.data);
    } on ServerException {
      rethrow;
    }
  }

  Future<List<dynamic>> getAllMixMatchList() async {
    const String url = '/combo-list/GetAll';
    try {
      final res = await dio.get(url);
      return _asList(res.data);
    } on ServerException {
      rethrow;
    }
  }

  Future<List<dynamic>> getAllCombo() async {
    final String url = '/combo/GetAllByBranch';
    try {
      final res = await dio.get(url, queryParameters: {'branchId': branchId});
      print(res.data);
      print("is the combo data");
      return _asList(res.data);
    } on ServerException {
      rethrow;
    }
  }

  /// --- mutations -----------------------------------------------------------

  Future<dynamic> createCombo(Map body) async {
    const String url = '/combo/create';
    try {
      final res = await dio.post(url, data: body);
      return res.data; // if you prefer bool: return (res.data?['isSuccesful'] ?? false);
    } on ServerException {
      rethrow;
    }
  }

  Future<dynamic> createComboListGroup(Map body) async {
    const String url = '/combo-list-group/add';
    try {
      final res = await dio.post(url, data: body);
      print(res.data);
      return res.data;
    } on ServerException {
      rethrow;
    }
  }

  Future<dynamic> updateComboListGroup(Map body) async {
    const String url = '/combo-list-group/update';
    try {
      final res = await dio.post(url, data: body);
      return res.data;
    } on ServerException {
      rethrow;
    }
  }

  /// Swagger: `DELETE /combo-list-group?id={uuid}` — deletes one mix-match list group line.
  Future<dynamic> deleteComboListGroup(String id) async {
    const String url = '/combo-list-group';
    try {
      final res = await dio.delete(url, queryParameters: {'id': id});
      return res.data;
    } on ServerException {
      rethrow;
    }
  }

  /// Creates a **mix match group** (combo group), not a list-group line.
  /// Must use `/combo-group/add` — `/combo-list-group/add` is for lines and expects [mixMatchGroupId].
  Future<dynamic> createComboGroup(Map body) async {
    const String url = '/combo-group/create';
    try {
      final res = await dio.post(url, data: body);
      print(res.data);
      return res.data;
    } on ServerException {
      rethrow;
    }
  }

  /// Updates a mix-match (combo) group — used to persist [stepName] when create omits it.
  Future<dynamic> updateComboGroup(Map body) async {
    const String url = '/combo-group/update';
    try {
      final res = await dio.post(url, data: body);
      return res.data;
    } on ServerException {
      rethrow;
    }
  }
}
