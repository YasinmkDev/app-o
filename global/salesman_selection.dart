import 'package:flutter/material.dart';

import '../constants.dart';
import '../models/customer.dart';
import '../pages/management/empoyee management/select_salesman_screen.dart';
import '../repositories/orders/order_repository.dart';
import 'global_functions.dart';
import 'global_vars.dart';

/// Normalizes API truthy/falsey values.
bool truthyDynamic(dynamic v) {
  if (v == null) return false;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v.toString().trim().toLowerCase();
  return s == '1' || s == 'true';
}

bool _mapHasSalesmenKey(Map<String, dynamic> m) {
  return m.containsKey('Is_Salesmen') ||
      m.containsKey('isSalesmen') ||
      m.containsKey('is_salesmen');
}

/// Employees in [branchId] marked as salesmen, optionally constrained by user rows
/// that include an explicit `Is_Salesmen` / `isSalesmen` flag for the same branch.
///
/// If a user row exists for an employee with the flag set to false, that employee
/// is excluded. If no user row carries the flag for an employee, the employee is
/// still allowed when `isSalesman` is true on the employee (sync fallback).
List<Map<String, dynamic>> buildSalesmanCandidates({
  required List<dynamic> employeeList,
  required List<dynamic> userList,
  required String branchId,
}) {
  if (branchId.isEmpty) return [];

  final userSalesByEmpId = <String, bool>{};
  for (final u in userList) {
    if (u is! Map) continue;
    final m = Map<String, dynamic>.from(u);
    final ub = (m['branchId'] ?? m['branch_id'])?.toString() ?? '';
    if (ub != branchId) continue;
    final eid = (m['employeeId'] ?? m['employee_id'])?.toString();
    if (eid == null || eid.isEmpty || eid == nullId) continue;
    if (!_mapHasSalesmenKey(m)) continue;
    final raw = m['Is_Salesmen'] ?? m['isSalesmen'] ?? m['is_salesmen'];
    userSalesByEmpId[eid] = truthyDynamic(raw);
  }

  final out = <Map<String, dynamic>>[];
  final seen = <String>{};

  for (final e in employeeList) {
    if (e is! Map) continue;
    final m = Map<String, dynamic>.from(e);
    final eb = (m['branchId'] ?? m['branch_id'])?.toString() ?? '';
    if (eb != branchId) continue;

    final activeRaw = m['isActive'] ?? m['is_active'];
    if (activeRaw != null && !truthyDynamic(activeRaw)) continue;

    final salesRaw = m['isSalesman'] ?? m['is_salesman'];
    if (!truthyDynamic(salesRaw)) continue;

    final eid = (m['employeeId'] ?? m['employee_id'])?.toString();
    if (eid == null || eid.isEmpty || eid == nullId) continue;

    if (userSalesByEmpId.containsKey(eid) && userSalesByEmpId[eid] != true) {
      continue;
    }

    if (seen.contains(eid)) continue;
    seen.add(eid);
    out.add(m);
  }

  out.sort((a, b) {
    final na =
        '${a['firstName'] ?? ''} ${a['surname'] ?? a['surName'] ?? ''}'.trim();
    final nb =
        '${b['firstName'] ?? ''} ${b['surname'] ?? b['surName'] ?? ''}'.trim();
    return na.toLowerCase().compareTo(nb.toLowerCase());
  });
  return out;
}

String _signedEmployeeIdOrNullId() {
  final id = signedUser?.employeeId?.toString().trim();
  if (id == null || id.isEmpty) return nullId;
  return id;
}

/// Resolves [saleEmployeeId] for [AddNewOrder] from administration flags.
///
/// Returns `null` only when the user cancels the salesman picker (when shown).
Future<String?> resolveSaleEmployeeIdForNewOrder(BuildContext context) async {
  final useUser = getLocalAdministrationByName(useUserAsSalesManKey)
          ?['administrationValue']
          ?.toString()
          .trim()
          .toLowerCase() ==
      'true';
  if (useUser) {
    return _signedEmployeeIdOrNullId();
  }

  final selectSales = getLocalAdministrationByName(selectSalesManKey)
          ?['administrationValue']
          ?.toString()
          .trim()
          .toLowerCase() ==
      'true';
  if (!selectSales) {
    return _signedEmployeeIdOrNullId();
  }

  final branchId = signedBranch?['branchId']?.toString() ?? '';
  final candidates = buildSalesmanCandidates(
    employeeList: employees,
    userList: users,
    branchId: branchId,
  );

  if (!context.mounted) return null;
  final picked = await Navigator.push<String?>(
    context,
    MaterialPageRoute(
      builder: (_) => SelectSalesmanScreen(candidates: candidates),
    ),
  );
  return picked;
}

/// Display name for order remarks when [customer_name_at_new_order] is enabled.
String customerDisplayNameForOrderNote(
  Customer? customer,
  Map<String, dynamic>? mapFallback,
) {
  if (customer != null) {
    if (customer.isCompany) {
      final companyName = customer.company.trim();
      if (companyName.isNotEmpty) return companyName;
    }
    return '${customer.firstname} ${customer.surname}'.trim();
  }
  if (mapFallback != null) {
    final m = mapFallback;
    final isCo = truthyDynamic(m['isCompany'] ?? m['is_company']);
    if (isCo) {
      final cn =
          (m['companyName'] ?? m['company'] ?? m['company_name'] ?? '')
              .toString()
              .trim();
      if (cn.isNotEmpty) return cn;
    }
    final fn = (m['firstName'] ??
            m['firstname'] ??
            m['first_name'] ??
            m['customerName'] ??
            m['name'] ??
            '')
        .toString();
    final sn =
        (m['surname'] ?? m['lastName'] ?? m['last_name'] ?? '').toString();
    return '$fn $sn'.trim();
  }
  return '';
}

/// True when [resolveSaleEmployeeIdForNewOrder] returned null because the user
/// closed the salesman picker (not when using signed-in user as salesman).
bool salesmanPickerWasCancelled(String? resolvedSaleEmployeeId) {
  final select = getLocalAdministrationByName(selectSalesManKey)
          ?['administrationValue']
          ?.toString()
          .trim()
          .toLowerCase() ==
      'true';
  final useUser = getLocalAdministrationByName(useUserAsSalesManKey)
          ?['administrationValue']
          ?.toString()
          .trim()
          .toLowerCase() ==
      'true';
  return select && !useUser && resolvedSaleEmployeeId == null;
}

/// After creating an order, optionally set `remarks` from customer display name.
/// Uses [selectedCustomer] and [selectedCustomerForNewOrder] from [global_vars].
Future<void> applyCustomerNameToOrderRemarksIfNeeded({
  required String? orderId,
}) async {
  if (orderId == null || orderId.isEmpty || orderId == nullId) return;
  final need = getLocalAdministrationByName(customerNameAtNewOrderKey)
          ?['administrationValue']
          ?.toString()
          .trim()
          .toLowerCase() ==
      'true';
  if (!need) return;

  final name = customerDisplayNameForOrderNote(
    selectedCustomer,
    selectedCustomerForNewOrder,
  );
  if (name.isEmpty) return;

  try {
    await OrderRepository().updateOrder({
      'order_id': orderId,
      'remarks': name,
    });
  } catch (_) {
    // Non-fatal: order exists; remarks are optional enhancement
  }
}
