import '../global/global_functions.dart';
import '../global/global_vars.dart';
import '../models/inventory_movement_status.dart';
import '../models/user.dart';

/// Resolves which inventory-movement actions the current user may see.
abstract final class InventoryMovementActions {
  static bool _requestAdminEnabled() {
    final m = getLocalAdministrationByName(requestInventoryMovementKey);
    return m?['administrationValue']?.toString().trim().toLowerCase() == 'true';
  }

  static bool _boolish(dynamic v) {
    if (v is bool) return v;
    return v == 1 || v == '1' || v == 'true';
  }

  static bool isInventoryManager(User? u) =>
      u?.inventoryManager == true || _boolish(u?.inventoryManager);

  static String _norm(String? id) => id?.toString().trim() ?? '';

  static String myBranchId() =>
      _norm(signedBranch?['branchId'] ?? branchId);

  static int statusOf(Map<String, dynamic> m) =>
      InventoryMovementStatus.parse(m['orderStatusId'] ?? m['order_status_id']);

  static String? _sourceBranch(Map<String, dynamic> m) {
    final s = _norm(m['sourceBranchId'] ?? m['source_branch_id']);
    return s.isEmpty ? null : s;
  }

  static String? _destBranch(Map<String, dynamic> m) {
    final s = _norm(m['destinationBranchId'] ?? m['destination_branch_id']);
    return s.isEmpty ? null : s;
  }

  /// Request: only if admin flag true, status Opened, non-manager, user at source branch.
  static bool showRequest(Map<String, dynamic> m, User? user) {
    if (!_requestAdminEnabled()) return false;
    if (isInventoryManager(user)) return false;
    if (statusOf(m) != InventoryMovementStatus.opened) return false;
    final src = _sourceBranch(m);
    final my = myBranchId();
    if (my.isEmpty || src == null) return false;
    return src == my;
  }

  /// Accept: inventory manager, status Requested.
  static bool showAccept(Map<String, dynamic> m, User? user) {
    if (!isInventoryManager(user)) return false;
    return statusOf(m) == InventoryMovementStatus.requested;
  }

  /// Move out from source branch (shipment).
  static bool showTransferFromBranch(Map<String, dynamic> m, User? user) {
    final st = statusOf(m);
    if (st != InventoryMovementStatus.requestAccepted &&
        st != InventoryMovementStatus.moveOut) {
      return false;
    }
    if (isInventoryManager(user)) return true;
    final src = _sourceBranch(m);
    final my = myBranchId();
    return src != null && src == my;
  }

  /// Move in at destination branch (receipt).
  static bool showTransferToBranch(Map<String, dynamic> m, User? user) {
    if (statusOf(m) != InventoryMovementStatus.moveOut) return false;
    if (isInventoryManager(user)) return true;
    final dst = _destBranch(m);
    final my = myBranchId();
    return dst != null && dst == my;
  }

  static bool canPickBranchFilter(User? user) => isInventoryManager(user);

  /// Add/edit lines (branch transfer items) — opened only, at source (or manager).
  static bool canEditLines(Map<String, dynamic> m, User? user) {
    if (statusOf(m) != InventoryMovementStatus.opened) return false;
    if (isInventoryManager(user)) return true;
    final src = _sourceBranch(m);
    final my = myBranchId();
    return src != null && src == my;
  }
}
