import 'package:isar/isar.dart';

import '../../../global/administration_value_normalizer.dart';
import '../../../services/isar_services/isar_services.dart';
import 'administration_entity.dart';

class AdministrationsCache {
  AdministrationEntity _fromMap(Map m, {String? defaultBranchId}) {
    DateTime? _dt(v) => v == null ? null : DateTime.tryParse('$v');
    bool? _bool(v) => (v is bool) ? v : (v == 1 || v == '1' || v == 'true');

    final name = m['administrationName'] ?? m['name'] ?? '';
    final rawValue = m['administrationValue'] ?? m['value'];
    final value = isBooleanLikeAdministrationValue(rawValue)
        ? normalizeAdministrationValue(rawValue)
        : rawValue?.toString();

    final e = AdministrationEntity()
      ..administrationId = '${m['administrationId']}'
      ..name = '$name'
      ..value = value
      ..roleId = m['roleId']?.toString()
      ..branchId = (m['branchId']?.toString() ?? defaultBranchId)
      ..updatedOn = _dt(m['updated_on'] ?? m['updatedOn'])
      ..isActive = _bool(m['is_active']);

    return e;
  }

  /// Seed / overwrite cache from full list (GetAllByBranch).
  Future<void> writeAllForBranch(String branchId, List<dynamic> list) async {
    print("writing adinistrations local");
    final ents = <AdministrationEntity>[];
    for (final it in list) {
      if (it is Map) ents.add(_fromMap(it, defaultBranchId: branchId));
    }
    await isar.writeTxn(() async {
      // Remove old branch records first (branch scope cache)
      final old = await isar.administrationEntitys
          .filter()
          .branchIdEqualTo(branchId)
          .findAll();
      if (old.isNotEmpty) {
        await isar.administrationEntitys
            .deleteAll(old.map((x) => x.isarId!).toList());
      }
      await isar.administrationEntitys.putAll(ents);
    });
  }

  /// Local read by branch as JSON maps (keeps your UI happy).
  Future<List<Map<String, dynamic>>> readAllByBranchAsJson(
      String branchId) async {
    print("reading administrations local");
    final rows = await isar.administrationEntitys
        .where()
        .filter()
        .branchIdEqualTo(branchId)
        .findAll();

    return rows
        .map((e) {
          final value = isBooleanLikeAdministrationValue(e.value)
              ? normalizeAdministrationValue(e.value)
              : e.value;
          return {
            'administrationId': e.administrationId,
            'administrationName': e.name,
            'administrationValue': value,
            'name': e.name,
            'value': value,
            'roleId': e.roleId,
            'branchId': e.branchId,
            'updated_on': e.updatedOn?.toIso8601String(),
            'is_active': e.isActive,
          };
        })
        .toList();
  }

  /// Quick getter you already use: getLocalAdministrationByName(...)
  Future<Map<String, dynamic>?> getByNameAsJson({
    required String branchId,
    required String name,
    String? roleId,
  }) async {
    final q = isar.administrationEntitys
        .filter()
        .branchIdEqualTo(branchId)
        .and()
        .nameEqualTo(name);

    final e = roleId == null
        ? await q.findFirst()
        : await q.and().roleIdEqualTo(roleId).findFirst();

    if (e == null) return null;
    final value = isBooleanLikeAdministrationValue(e.value)
        ? normalizeAdministrationValue(e.value)
        : e.value;
    return {
      'administrationId': e.administrationId,
      'administrationName': e.name,
      'administrationValue': value,
      'name': e.name,
      'value': value,
      'roleId': e.roleId,
      'branchId': e.branchId,
      'updated_on': e.updatedOn?.toIso8601String(),
      'is_active': e.isActive,
    };
  }

  /// Delta merge: upsert by administrationId; delete if inactive/deleted flag present.
  Future<void> mergePatches(List<dynamic> patches,
      {String? defaultBranchId}) async {
    if (patches.isEmpty) return;
    await isar.writeTxn(() async {
      for (final p in patches) {
        if (p is! Map) continue;
        final ent = _fromMap(p, defaultBranchId: defaultBranchId);

        // Handle deletions if your API signals them
        final isDeleted =
            (p['is_deleted'] == true) || (p['is_active'] == false);
        if (isDeleted) {
          final existing = await isar.administrationEntitys
              .filter()
              .administrationIdEqualTo(ent.administrationId)
              .findFirst();
          if (existing?.isarId != null) {
            await isar.administrationEntitys.delete(existing!.isarId!);
          }
        } else {
          await isar.administrationEntitys.put(ent); // upsert
        }
      }
    });
  }
}
