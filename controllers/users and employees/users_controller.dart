import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/users and employees/users_repository.dart';
import 'package:resturantpos/repositories/users%20and%20employees/cached_users_repository.dart';

class UsersNotifier extends AsyncNotifier<List<dynamic>> {
  String _search = '';
  List<dynamic> _users = [];

  void setSearch(String value) {
    _search = value;
    state = AsyncValue.data(_filterUsers());
  }

  List<dynamic> _filterUsers() {
    if (_search.isEmpty) return _users;
    return _users.where((user) {
      final username = (user['username'] ?? '').toString().toLowerCase();
      return username.contains(_search.toLowerCase());
    }).toList();
  }

  @override
  FutureOr<List<dynamic>> build() async {
    _users = await CachedUsersRepository().getAllUsersLight();
    return _filterUsers();
  }

  Future<void> refreshData() async {
    state = const AsyncValue.loading();
    try {
      _users = await UsersRepository().getAllUsersByBranchId();
      state = AsyncValue.data(_filterUsers());
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<Map<String, dynamic>?> addUser(Map<String, dynamic> userData) async {
    try {
      final usersRepo = UsersRepository();
      final result = await usersRepo.addUser(userData);

      if (result['isSuccessful'] == true) {
        // If data exists, add to global users list and update local list
        if (result['data'] != null) {
          final userData = result['data'];
          if (userData is Map<String, dynamic>) {
            final userId = userData['userId'];
            final existingIndex = users.indexWhere(
              (u) => (u is Map && u['userId'] == userId),
            );
            if (existingIndex >= 0) {
              users[existingIndex] = userData;
            } else {
              users.add(userData);
            }
            // Update local _users list
            final localIndex = _users.indexWhere(
              (u) => (u is Map && u['userId'] == userId),
            );
            if (localIndex >= 0) {
              _users[localIndex] = userData;
            } else {
              _users.add(userData);
            }
        state = AsyncValue.data(_filterUsers());
          }
        } else {
          // Fallback: refresh if no data provided
          await refreshData();
        }
        return result;
      } else {
        return result;
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> updateUser(
      Map<String, dynamic> userData) async {
    try {
      final usersRepo = UsersRepository();
      final result = await usersRepo.updateUser(userData);

      if (result['isSuccessful'] == true) {
        // If data exists, update in global users list and local list
        if (result['data'] != null) {
          final updatedUserData = result['data'];
          if (updatedUserData is Map<String, dynamic>) {
            final userId = updatedUserData['userId'] ?? userData['userId'];
            // Update in global users list
            final globalIndex = users.indexWhere(
              (u) => (u is Map && u['userId'] == userId),
            );
            if (globalIndex >= 0) {
              users[globalIndex] = updatedUserData;
            } else {
              users.add(updatedUserData);
            }
            // Update in local _users list
            final localIndex = _users.indexWhere(
              (u) => (u is Map && u['userId'] == userId),
            );
            if (localIndex >= 0) {
              _users[localIndex] = updatedUserData;
            } else {
              _users.add(updatedUserData);
            }
        state = AsyncValue.data(_filterUsers());
          }
        } else {
          // Fallback: refresh if no data provided
          await refreshData();
        }
        return result;
      } else {
        return result;
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteUser(String userId) async {
    state = const AsyncValue.loading();
    try {
      // Note: You'll need to add a deleteUser method to UsersRepository
      // For now, we'll just refresh the list
      _users = await CachedUsersRepository().getAllUsersLight();
      state = AsyncValue.data(_filterUsers());
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final usersProvider = AsyncNotifierProvider<UsersNotifier, List<dynamic>>(() {
  return UsersNotifier();
});
