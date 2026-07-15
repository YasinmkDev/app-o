import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/repositories/role_repository.dart';

class RolesNotifier extends AsyncNotifier<List<dynamic>> {
  String _search = '';
  List<dynamic> _roles = [];

  void setSearch(String value) {
    _search = value;
    state = AsyncValue.data(_filterRoles());
  }

  List<dynamic> _filterRoles() {
    if (_search.isEmpty) return _roles;
    return _roles.where((role) {
      final name = (role['roleName'] ?? '').toString().toLowerCase();
      return name.contains(_search.toLowerCase());
    }).toList();
  }

  @override
  FutureOr<List<dynamic>> build() async {
    final rolesRepo = RolesRepository();
    _roles = await rolesRepo.getAllRolesByBranch();
    return _filterRoles();
  }

  Future<void> refreshData() async {
    state = const AsyncValue.loading();
    try {
      final rolesRepo = RolesRepository();
      _roles = await rolesRepo.getAllRolesByBranch();
      state = AsyncValue.data(_filterRoles());
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<Map<String, dynamic>> createRole(Map<String, dynamic> body) async {
    state = const AsyncValue.loading();
    try {
      final repo = RolesRepository();
      final result = await repo.createRole(body);

      if (result['isSuccessful'] == true) {
        // Refresh the role list after successful creation
        _roles = await repo.getAllRolesByBranch();
        state = AsyncValue.data(_filterRoles());
      } else {
        state = AsyncValue.error(
            Exception(result['message'] ?? 'Failed to create role'),
            StackTrace.current);
      }
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateRole(Map<String, dynamic> body) async {
    state = const AsyncValue.loading();
    try {
      final repo = RolesRepository();
      final result = await repo.updateRole(body);

      if (result['isSuccessful'] == true) {
        // Refresh the role list after successful update
        _roles = await repo.getAllRolesByBranch();
        state = AsyncValue.data(_filterRoles());
      } else {
        state = AsyncValue.error(
            Exception(result['message'] ?? 'Failed to update role'),
            StackTrace.current);
      }
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteRole(String roleId) async {
    state = const AsyncValue.loading();
    try {
      final repo = RolesRepository();
      final result = await repo.removeRole(roleId);

      if (result['isSuccessful'] == true) {
        // Refresh the role list after successful deletion
        _roles = await repo.getAllRolesByBranch();
        state = AsyncValue.data(_filterRoles());
      } else {
        state = AsyncValue.error(
            Exception(result['message'] ?? 'Failed to delete role'),
            StackTrace.current);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final rolesProvider = AsyncNotifierProvider<RolesNotifier, List>(() {
  return RolesNotifier();
});
