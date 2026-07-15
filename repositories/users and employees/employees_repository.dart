import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:resturantpos/models/employee.dart';
import 'package:resturantpos/services/api_services.dart' as api;

class EmployeesRepository {
  /// Add a new employee
  Future<Map<String, dynamic>> addEmployee(
      Employee employee, BuildContext context) async {
    try {
      final result = await api.addEmployee(employee, context);
      if (result is Map<String, dynamic>) {
        return {
          'isSuccessful': result['isSuccessful'] ?? false,
          'message': result['message'] ?? 'Employee created successfully',
          'data': result['data'],
        };
      }
      return {
        'isSuccessful': true,
        'message': 'Employee created successfully',
        'data': result,
      };
    } catch (e) {
      return {
        'isSuccessful': false,
        'message': e.toString(),
      };
    }
  }

  /// Update an existing employee
  Future<Map<String, dynamic>> updateEmployee(
      Employee employee, BuildContext context) async {
    try {
      final result = await api.updateEmployee(employee, context);
      if (result is Map<String, dynamic>) {
        return {
          'isSuccessful': result['isSuccessful'] ?? false,
          'message': result['message'] ?? 'Employee updated successfully',
          'data': result['data'],
        };
      }
      return {
        'isSuccessful': true,
        'message': 'Employee updated successfully',
        'data': result,
      };
    } catch (e) {
      return {
        'isSuccessful': false,
        'message': e.toString(),
      };
    }
  }

  /// Get employees by branch
  Future<dynamic> getEmployeesByBranch(String branchId, int offset) async {
    try {
      final result = await api.getEmployeesByBranch(branchId, offset);
      return result;
    } catch (e) {
      rethrow;
    }
  }

  /// Get employee by ID
  Future<Employee?> getEmployeeById(String id) async {
    try {
      final result = await api.getEmployeeById(id);
      return result;
    } catch (e) {
      rethrow;
    }
  }

  /// Get all employees
  // Future<List<dynamic>> getAllEmployees() async {
  //   try {
  //     final result = await api.getAllEmployees();
  //     return result;
  //   } catch (e) {
  //     rethrow;
  //   }
  // }

  /// Get all employees from date for delta updates
  Future<List<dynamic>> getAllEmployeesFromDate(String date,
      {Options? options}) async {
    try {
      final result = await api.getAllEmployeesFromDate(date, options: options);
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
