import 'package:flutter/material.dart';

import 'branch_transfer_item_page.dart';

/// Central [Navigator] entry points for branch-inventory / inventory-movement screens.
abstract final class BranchInventoryRoutes {
  /// Pops with `true` when lines were saved successfully on [BranchTransferItemPage].
  static Future<bool?> openTransferLines(
    BuildContext context,
    Map<String, dynamic> movement,
  ) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => BranchTransferItemPage(
          movement: movement,
          mode: BranchTransferItemMode.branchTransfer,
        ),
      ),
    );
  }

  /// Opens the same line editor with `POST /inventory_movement/Addline` payloads.
  static Future<bool?> openAddLines(
    BuildContext context,
    Map<String, dynamic> movement,
  ) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => BranchTransferItemPage(
          movement: movement,
          mode: BranchTransferItemMode.inventoryAddLine,
        ),
      ),
    );
  }

  static Future<bool?> pushReplacementTransferLines(
    BuildContext context,
    Map<String, dynamic> movement,
  ) {
    return Navigator.pushReplacement<bool, bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => BranchTransferItemPage(
          movement: movement,
          mode: BranchTransferItemMode.branchTransfer,
        ),
      ),
    );
  }
}
