import 'dart:convert';
import 'package:isar/isar.dart';
import '../../../services/isar_services/isar_services.dart';
import 'cash_tray_entity.dart';
import 'money_count_entity.dart';
import 'money_count_list_entity.dart';

class CashCache {
  // -------- Write --------
  Future<void> writeAllCashTrays(List<dynamic> list) async {
    final ents = <CashTrayEntity>[];
    DateTime? _dt(v) => v == null ? null : DateTime.tryParse('$v');
    for (final m in list) {
      if (m is! Map) continue;
      ents.add(CashTrayEntity()
        ..cashTrayId = '${m['cashTrayId']}'
        ..locationId = m['locationId']?.toString()
        ..name = m['name'] as String?
        ..serialNumber = m['serialNumber'] as String?
        ..isActive = (m['isActive'] == true ||
            m['isActive'] == false||
            m['isActive'] == 'true' ||
            m['isActive'] == 1)
        ..employeeId = m['employeeId']?.toString()
        ..branchId = m['branchId']?.toString()
        ..companyId = m['companyId']?.toString()
        ..customFields =
            m['customFields'] != null ? jsonEncode(m['customFields']) : null
        ..updatedOn = _dt(m['updated_on'])
        ..createdOn = _dt(m['created_on']));
    }
    await isar.writeTxn(() async {
      await isar.cashTrayEntitys.putAll(ents);
    });
  }

  Future<void> writeAllMoneyCounts(List<dynamic> list) async {
    final ents = <MoneyCountEntity>[];
    DateTime? _dt(v) => v == null ? null : DateTime.tryParse('$v');
    double? _num(n) => (n is num) ? n.toDouble() : double.tryParse('$n');
    int? _int(v) => (v is num) ? v.toInt() : int.tryParse('$v');
    for (final m in list) {
      if (m is! Map) continue;
      ents.add(MoneyCountEntity()
        ..moneyCountId = '${m['moneyCountId']}'
        ..moneyCountNO = _int(m['moneyCountNO'])
        ..moneyCountBranchNO = _int(m['moneyCountBranchNO'])
        ..date = _dt(m['date'])
        ..startingTime = _dt(m['startingTime'])
        ..endTime = _dt(m['endTime'])
        ..totalStarted = _num(m['totalStarted'])
        ..totalAmount = _num(m['totalAmount'])
        ..takeOutAmount = _num(m['takeOutAmount'])
        ..totalFinishCountedAmount = _num(m['totalFinishCountedAmount'])
        ..totalFinishPhysical = _num(m['totalFinishPhysical'])
        ..totalOffice = _num(m['totalOffice'])
        ..difference = _num(m['difference'])
        ..status = _int(m['status'])
        ..stationId = m['stationId']?.toString()
        ..cashTray = m['cashTray']?.toString()
        ..branchId = m['branchId']?.toString()
        ..openingCashTray = _int(m['openingCashTray'])
        ..cashTrayNoSale = _int(m['cashTrayNoSale'])
        ..updatedOn = _dt(m['updated_on'])
        ..createdOn = _dt(m['created_on']));
    }
    await isar.writeTxn(() async {
      await isar.moneyCountEntitys.putAll(ents);
    });
  }

  Future<void> writeAllMoneyCountLists(List<dynamic> list) async {
    final ents = <MoneyCountListEntity>[];
    DateTime? _dt(v) => v == null ? null : DateTime.tryParse('$v');
    double? _num(n) => (n is num) ? n.toDouble() : double.tryParse('$n');
    for (final m in list) {
      if (m is! Map) continue;
      ents.add(MoneyCountListEntity()
        ..moneyCountListId =
            '${m['moneyCountListId'] ?? m['money_count_list_id'] ?? ''}'
        ..moneyCountId =
            (m['moneyCountId'] ?? m['money_count_id'])?.toString()
        ..paymentsTypeId = (m['paymentsTypeId'] ??
                m['payments_type_id'] ??
                m['paymentTypeId'] ??
                m['payment_type_id'])
            ?.toString()
        ..startedAmount = _num(m['startedAmount'] ?? m['started_amount'])
        ..physicalAmount = _num(m['physicalAmount'] ?? m['physical_amount'])
        ..physicalAmountOffice =
            _num(m['physicalAmountOffice'] ?? m['physical_amount_office'])
        ..theoreticalAmount =
            _num(m['theoreticalAmount'] ?? m['theoretical_amount'])
        ..reason = m['reason'] as String?
        ..updatedOn = _dt(m['updated_on'])
        ..createdOn = _dt(m['created_on']));
    }
    await isar.writeTxn(() async {
      await isar.moneyCountListEntitys.putAll(ents);
    });
  }

  // -------- Read --------
  Future<List<Map<String, dynamic>>> readAllCashTrays() async {
    final ents = await isar.cashTrayEntitys.where().findAll();
    return ents
        .map((e) => {
              'cashTrayId': e.cashTrayId,
              'locationId': e.locationId,
              'name': e.name,
              'serialNumber': e.serialNumber,
              'isActive': e.isActive ?? true,
              'employeeId': e.employeeId,
              'branchId': e.branchId,
              'companyId': e.companyId,
              'customFields':
                  e.customFields != null ? jsonDecode(e.customFields!) : {},
              'updated_on': e.updatedOn?.toIso8601String(),
              'created_on': e.createdOn?.toIso8601String(),
            })
        .toList();
  }

  Future<List<Map<String, dynamic>>> readAllMoneyCounts() async {
    final ents = await isar.moneyCountEntitys.where().findAll();
    return ents
        .map((e) => {
              'moneyCountId': e.moneyCountId,
              'moneyCountNO': e.moneyCountNO,
              'moneyCountBranchNO': e.moneyCountBranchNO,
              'date': e.date?.toIso8601String(),
              'startingTime': e.startingTime?.toIso8601String(),
              'endTime': e.endTime?.toIso8601String(),
              'totalStarted': e.totalStarted,
              'totalAmount': e.totalAmount,
              'takeOutAmount': e.takeOutAmount,
              'totalFinishCountedAmount': e.totalFinishCountedAmount,
              'totalFinishPhysical': e.totalFinishPhysical,
              'totalOffice': e.totalOffice,
              'difference': e.difference,
              'status': e.status,
              'stationId': e.stationId,
              'cashTray': e.cashTray,
              'branchId': e.branchId,
              'openingCashTray': e.openingCashTray,
              'cashTrayNoSale': e.cashTrayNoSale,
              'updated_on': e.updatedOn?.toIso8601String(),
              'created_on': e.createdOn?.toIso8601String(),
            })
        .toList();
  }

  Future<List<Map<String, dynamic>>> readAllMoneyCountLists() async {
    final ents = await isar.moneyCountListEntitys.where().findAll();
    return ents
        .map((e) => {
              'moneyCountListId': e.moneyCountListId,
              'moneyCountId': e.moneyCountId,
              'paymentsTypeId': e.paymentsTypeId,
              'startedAmount': e.startedAmount,
              'physicalAmount': e.physicalAmount,
              'physicalAmountOffice': e.physicalAmountOffice,
              'theoreticalAmount': e.theoreticalAmount,
              'reason': e.reason,
              'updated_on': e.updatedOn?.toIso8601String(),
              'created_on': e.createdOn?.toIso8601String(),
            })
        .toList();
  }
}
