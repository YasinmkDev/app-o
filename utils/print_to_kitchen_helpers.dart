import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import '../controllers/order/pos_order_state_notifier.dart';
import '../global/global_vars.dart';
import '../models/order_line.dart';
import '../models/user.dart';
import '../services/api_services.dart';
import '../widgets/components/global_components.dart';

/// Unique order lines from [posOrderLines] and all [splitLists] values (deduped by id).
List<OrderLine> uniqueOrderLinesFromState(PosOrderStateData state) {
  final seen = <String>{};
  final out = <OrderLine>[];

  void consider(OrderLine line) {
    final id = line.orderLineId?.trim() ?? '';
    if (id.isEmpty) return;
    if (seen.add(id)) out.add(line);
  }

  for (final line in state.posOrderLines) {
    consider(line);
  }
  for (final list in state.splitLists.values) {
    for (final line in list) {
      consider(line);
    }
  }
  return out;
}

/// True when there is at least one order line and every unique line is already printed to kitchen.
bool allOrderLinesPrintedToKitchen(PosOrderStateData state) {
  final lines = uniqueOrderLinesFromState(state);
  if (lines.isEmpty) return false;
  return lines.every((l) => l.isPrintToKitchen);
}

Future<bool?> showPrintToKitchenReprintConfirmDialog(BuildContext context) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      return AlertDialog(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: scheme.surfaceTint,
        title: Text(
          Locales.string(ctx, 'print_to_kitchen_reprint_title'),
          style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
        ),
        content: Text(
          Locales.string(ctx, 'print_to_kitchen_reprint_body'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(Locales.string(ctx, 'print_to_kitchen_reprint_no')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(Locales.string(ctx, 'print_to_kitchen_reprint_yes')),
          ),
        ],
      );
    },
  );
}

/// When every line is already sent to kitchen, asks for confirmation before printing again.
Future<bool> ensureProceedWithPrintToKitchen(
  BuildContext context,
  PosOrderStateData Function() readOrderState,
) async {
  final state = readOrderState();
  if (!allOrderLinesPrintedToKitchen(state)) return true;
  if (!context.mounted) return false;
  final ok = await showPrintToKitchenReprintConfirmDialog(context);
  return ok == true;
}

bool _mapIsPosAdministrator(Map<String, dynamic> m) {
  final v = m['posAdministrator'];
  return v == true ||
      v == 1 ||
      v == '1' ||
      v == 'true' ||
      v == 'True';
}

/// Validates [username]/[password] with the POS API, then ensures the user is a POS administrator
/// per cached [users] data.
Future<bool> verifyPosAdministratorCredentials(
  String username,
  String password,
) async {
  final u = username.trim();
  final p = password.trim();
  if (u.isEmpty || p.isEmpty) return false;
  if (!await loginUser(u, p)) return false;

  for (final raw in users) {
    if (raw is User) {
      if (raw.username?.trim().toLowerCase() == u.toLowerCase()) {
        return raw.posAdministrator == true;
      }
    }
    if (raw is Map) {
      final m = Map<String, dynamic>.from(raw);
      final name = m['username']?.toString().trim() ?? '';
      if (name.toLowerCase() != u.toLowerCase()) continue;
      return _mapIsPosAdministrator(m);
    }
  }
  return false;
}

void _showKeyedSnack(BuildContext context, String localeKey) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(Locales.string(context, localeKey))),
  );
}

/// Opens [showSignInDialog] in POS-administrator mode, then runs [onRemoveApproved] with the reason.
void requestRemovePrintedKitchenLineSignIn({
  required BuildContext context,
  required TextEditingController txtPassword,
  required TextEditingController txtReason,
  required TextEditingController txtPosAdminUsername,
  required Future<void> Function(String reason) onRemoveApproved,
}) {
  showSignInDialog(
    context: context,
    txtPassword: txtPassword,
    txtReason: txtReason,
    txtUsername: txtPosAdminUsername,
    requirePosAdministrator: true,
    isLogging: false,
    onTap: () async {
      if (txtReason.text.trim().isEmpty) {
        _showKeyedSnack(context, 'void_printed_line_reason_required');
        return;
      }
      if (txtPosAdminUsername.text.trim().isEmpty ||
          txtPassword.text.trim().isEmpty) {
        _showKeyedSnack(context, 'void_printed_line_enter_credentials');
        return;
      }
      final ok = await verifyPosAdministratorCredentials(
        txtPosAdminUsername.text,
        txtPassword.text,
      );
      if (!ok) {
        if (context.mounted) {
          _showKeyedSnack(context, 'pos_administrator_required');
        }
        return;
      }
      if (!context.mounted) return;
      Navigator.pop(context);
      await onRemoveApproved(txtReason.text.trim());
    },
  );
}
