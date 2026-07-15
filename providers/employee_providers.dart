import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/employee.dart';
import 'package:resturantpos/repositories/users%20and%20employees/employees_repository.dart';

// Repository provider
final employeesRepositoryProvider = Provider<EmployeesRepository>((ref) {
  return EmployeesRepository();
});

// Employees list async notifier
class EmployeesNotifier extends AsyncNotifier<List<dynamic>> {
  @override
  Future<List<dynamic>> build() async {
    return [];
  }

  Future<void> loadEmployees(String branchId, BuildContext context) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(employeesRepositoryProvider);
      final employees = await repository.getEmployeesByBranch(branchId, 0);
      state = AsyncValue.data(employees);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refreshEmployees(String branchId, BuildContext context) async {
    await loadEmployees(branchId, context);
  }
}

final employeesProvider =
    AsyncNotifierProvider<EmployeesNotifier, List<dynamic>>(() {
  return EmployeesNotifier();
});

// Employee by ID async notifier
class EmployeeByIdNotifier extends AsyncNotifier<Employee?> {
  @override
  Future<Employee?> build() async {
    return null;
  }

  Future<void> loadEmployee(String employeeId) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(employeesRepositoryProvider);
      final employee = await repository.getEmployeeById(employeeId);
      state = AsyncValue.data(employee);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final employeeByIdProvider =
    AsyncNotifierProvider<EmployeeByIdNotifier, Employee?>(() {
  return EmployeeByIdNotifier();
});

// Add employee async notifier
class AddEmployeeNotifier extends AsyncNotifier<Map<String, dynamic>> {
  @override
  Future<Map<String, dynamic>> build() async {
    return {};
  }

  Future<void> addEmployee(Employee employee, BuildContext context) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(employeesRepositoryProvider);
      final result = await repository.addEmployee(employee, context);

      // Handle the response format
      if (result is Map<String, dynamic>) {
        // If successful and data exists, add to global employees list
        if (result['isSuccessful'] == true && result['data'] != null) {
          final employeeData = result['data'];
          if (employeeData is Map<String, dynamic>) {
            // Add to global employees list if not already present
            final employeeId =
                employeeData['employeeId'] ?? employee.employeeId;
            final existingIndex = employees.indexWhere(
              (e) => (e is Map &&
                  (e['employeeId'] == employeeId ||
                      e['employeeId'] == employeeId)),
            );
            if (existingIndex >= 0) {
              employees[existingIndex] = employeeData;
            } else {
              employees.add(employeeData);
            }
          }
        }
        state = AsyncValue.data(result);
      } else {
        // If result is not a map, wrap it in the expected format
        state = AsyncValue.data({
          'isSuccessful': true,
          'message': 'Employee added successfully',
          'data': result,
        });
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final addEmployeeProvider =
    AsyncNotifierProvider<AddEmployeeNotifier, Map<String, dynamic>>(() {
  return AddEmployeeNotifier();
});

// Update employee async notifier
class UpdateEmployeeNotifier extends AsyncNotifier<Map<String, dynamic>> {
  @override
  Future<Map<String, dynamic>> build() async {
    return {};
  }

  Future<void> updateEmployee(Employee employee, BuildContext context) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(employeesRepositoryProvider);
      final result = await repository.updateEmployee(employee, context);

      // Handle the response format
      if (result is Map<String, dynamic>) {
        // If successful and data exists, update in global employees list
        if (result['isSuccessful'] == true && result['data'] != null) {
          final employeeData = result['data'];
          if (employeeData is Map<String, dynamic>) {
            final employeeId =
                employeeData['employeeId'] ?? employee.employeeId;
            final existingIndex = employees.indexWhere(
              (e) => (e is Map && e['employeeId'] == employeeId),
            );
            if (existingIndex >= 0) {
              employees[existingIndex] = employeeData;
            } else {
              employees.add(employeeData);
            }
          }
        }
        state = AsyncValue.data(result);
      } else {
        // If result is not a map, wrap it in the expected format
        state = AsyncValue.data({
          'isSuccessful': true,
          'message': 'Employee updated successfully',
          'data': result,
        });
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final updateEmployeeProvider =
    AsyncNotifierProvider<UpdateEmployeeNotifier, Map<String, dynamic>>(() {
  return UpdateEmployeeNotifier();
});

// Employee form state provider
class EmployeeFormNotifier extends StateNotifier<Employee?> {
  EmployeeFormNotifier() : super(null);

  void setEmployee(Employee? employee) {
    state = employee;
  }

  void clearEmployee() {
    state = null;
  }
}

final employeeFormProvider =
    StateNotifierProvider<EmployeeFormNotifier, Employee?>((ref) {
  return EmployeeFormNotifier();
});

// Loading state provider
class LoadingNotifier extends StateNotifier<bool> {
  LoadingNotifier() : super(false);

  void setLoading(bool isLoading) {
    state = isLoading;
  }
}

final loadingProvider = StateNotifierProvider<LoadingNotifier, bool>((ref) {
  return LoadingNotifier();
});
