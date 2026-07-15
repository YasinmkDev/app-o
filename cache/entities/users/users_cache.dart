import 'dart:convert';
import 'package:isar/isar.dart';
import 'user_entity.dart';
import '../../../services/isar_services/isar_services.dart';

class UsersCache {
  // -------- SEED & READ --------

  Future<void> writeAllFromApi(List<dynamic> list) async {
    final users = <UserEntity>[];

    UserEntity _userFrom(Map m) {
      DateTime? _dt(v) => v == null ? null : DateTime.tryParse('$v');
      bool? _bool(v) => (v is bool) ? v : (v == 1 || v == '1' || v == 'true');
      int? _int(v) => (v is num) ? v.toInt() : int.tryParse('$v');

      return UserEntity()
        ..userId = '${m['userId']}'
        ..employeeId = m['employeeId']?.toString()
        ..branchId = m['branchId']?.toString()
        ..companyId = m['companyId']?.toString()
        ..driverId = m['driverId']?.toString()
        ..roleId = m['roleId']?.toString()
        ..languageId = m['languageId']?.toString()
        ..dateLastLogin = _dt(m['dateLastLogin'])
        ..dateChangedPassword = _dt(m['dateChangedPassword'])
        ..username = m['username'] as String?
        ..password = m['password'] as String?
        ..posPassword = m['posPassword'] as String?
        ..internalNO = m['internalNO'] as String?
        ..isOrder = _bool(m['isOrder'])
        ..showGridMenu = _bool(m['showGridMenu'])
        ..cashTrayUser = _bool(m['cashTrayUser'])
        ..showPOSGridMenu = _bool(m['showPOSGridMenu'])
        ..posAdministrator = _bool(m['posAdministrator'])
        ..inventoryManager = _bool(m['inventoryManager'])
        ..backOfficeWebUser = _bool(m['backOfficeWebUser'])
        ..posStartingForm = _int(m['posStartingForm'])
        ..closedForms =
            m['closedForms'] != null ? jsonEncode(m['closedForms']) : null
        ..favoriteForms =
            m['favoriteForms'] != null ? jsonEncode(m['favoriteForms']) : null
        ..branches = m['branches']?.toString()
        ..emailAccounts = m['emailAccounts'] as String?
        ..dashboardUsername = m['dashboardUsername'] as String?
        ..dashboardPassword = m['dashboardPassword'] as String?
        ..useOnlineDashboards = _bool(m['useOnlineDashboards'])
        ..uniqueBackOffice = _bool(m['uniqueBackOffice'])
        ..uniquePos = _bool(m['uniquePos'])
        ..uniqueOrder = _bool(m['uniqueOrder'])
        ..implementPrivilege = m['implementPrivilege'] as String?
        ..fingerprint = m['fingerprint'] as String?
        ..fingerprintLength = _int(m['fingerprintLength'])
        ..userType = _int(m['userType'])
        ..customFields =
            m['customFields'] != null ? jsonEncode(m['customFields']) : null
        ..updatedBy = m['updatedBy']?.toString()
        ..createdBy = m['createdBy']?.toString()
        ..updatedOn = _dt(m['updatedOn'])
        ..createdOn = _dt(m['createdOn']);
    }

    for (final user in list) {
      if (user is! Map) continue;
      users.add(_userFrom(user));
    }

    await isar.writeTxn(() async {
      await isar.userEntitys.putAll(users);
    });
  }

  Future<List<Map<String, dynamic>>> readAllAsJson() async {
    final ents = await isar.userEntitys.where().findAll();
    final result = <Map<String, dynamic>>[];

    for (final e in ents) {
      final m = {
        'userId': e.userId,
        'employeeId': e.employeeId,
        'branchId': e.branchId,
        'companyId': e.companyId,
        'driverId': e.driverId,
        'roleId': e.roleId,
        'languageId': e.languageId,
        'dateLastLogin': e.dateLastLogin?.toIso8601String(),
        'dateChangedPassword': e.dateChangedPassword?.toIso8601String(),
        'username': e.username,
        'password': e.password,
        'posPassword': e.posPassword,
        'internalNO': e.internalNO,
        'isOrder': e.isOrder,
        'showGridMenu': e.showGridMenu,
        'cashTrayUser': e.cashTrayUser,
        'showPOSGridMenu': e.showPOSGridMenu,
        'posAdministrator': e.posAdministrator,
        'inventoryManager': e.inventoryManager,
        'backOfficeWebUser': e.backOfficeWebUser,
        'posStartingForm': e.posStartingForm,
        'closedForms':
            e.closedForms != null ? jsonDecode(e.closedForms!) : null,
        'favoriteForms':
            e.favoriteForms != null ? jsonDecode(e.favoriteForms!) : null,
        'branches': e.branches,
        'emailAccounts': e.emailAccounts,
        'dashboardUsername': e.dashboardUsername,
        'dashboardPassword': e.dashboardPassword,
        'useOnlineDashboards': e.useOnlineDashboards,
        'uniqueBackOffice': e.uniqueBackOffice,
        'uniquePos': e.uniquePos,
        'uniqueOrder': e.uniqueOrder,
        'implementPrivilege': e.implementPrivilege,
        'fingerprint': e.fingerprint,
        'fingerprintLength': e.fingerprintLength,
        'userType': e.userType,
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
        // map to user
        final list = [p];
        await writeAllFromApi(list); // reuses the mapper & upserts
      }
    });
  }
}
