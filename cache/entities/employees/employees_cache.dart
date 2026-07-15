import 'dart:convert';
import 'package:isar/isar.dart';
import 'employee_entity.dart';
import '../../../services/isar_services/isar_services.dart';

class EmployeesCache {
  // -------- SEED & READ --------

  Future<void> writeAllFromApi(List<dynamic> list) async {
    final employees = <EmployeeEntity>[];

    EmployeeEntity _employeeFrom(Map m) {
      DateTime? _dt(v) => v == null ? null : DateTime.tryParse('$v');

      return EmployeeEntity()
        ..employeeId = '${m['employeeId']}'
        ..companyId = m['companyId']?.toString()
        ..branchId = m['branchId']?.toString()
        ..transactionEmployeeId = m['transactionEmployeeId']?.toString()
        ..firstName = m['firstName'] as String?
        ..surname = m['surname'] as String?
        ..profession = m['profession'] as String?
        ..address = m['address'] as String?
        ..contactMobilePhone = m['contactMobilePhone'] as String?
        ..cityAddress = m['cityAddress'] as String?
        ..stateAddress = m['stateAddress'] as String?
        ..email = m['email'] as String?
        ..password = m['password'] as String?
        ..photo = m['photo'] as String?
        ..customFields =
            m['customFields'] != null ? jsonEncode(m['customFields']) : null
        ..updatedBy = m['updatedBy']?.toString()
        ..createdBy = m['createdBy']?.toString()
        ..updatedOn = _dt(m['updatedOn'])
        ..createdOn = _dt(m['createdOn']);
    }

    for (final employee in list) {
      if (employee is! Map) continue;
      employees.add(_employeeFrom(employee));
    }

    await isar.writeTxn(() async {
      await isar.employeeEntitys.putAll(employees);
    });
  }

  Future<List<Map<String, dynamic>>> readAllAsJson() async {
    final ents = await isar.employeeEntitys.where().findAll();
    final result = <Map<String, dynamic>>[];

    for (final e in ents) {
      final m = {
        'employeeId': e.employeeId,
        'companyId': e.companyId,
        'branchId': e.branchId,
        'transactionEmployeeId': e.transactionEmployeeId,
        'firstName': e.firstName,
        'surname': e.surname,
        'profession': e.profession,
        'address': e.address,
        'contactMobilePhone': e.contactMobilePhone,
        'cityAddress': e.cityAddress,
        'stateAddress': e.stateAddress,
        'email': e.email,
        'password': e.password,
        'photo': e.photo,
        'customFields':
            e.customFields != null ? jsonDecode(e.customFields!) : null,
        'updatedBy': e.updatedBy,
        'createdBy': e.createdBy,
        'updatedOn': e.updatedOn?.toIso8601String(),
        'createdOn': e.createdOn?.toIso8601String(),
      };
      result.add(m);
    }
    return result;
  }

  // -------- DELTAS --------

  Future<void> mergePatches(List<dynamic> patches) async {
    if (patches.isEmpty) return;

    await isar.writeTxn(() async {
      for (final p in patches) {
        if (p is! Map) continue;
        // map to employee
        final list = [p];
        await writeAllFromApi(list); // reuses the mapper & upserts
      }
    });
  }
}
