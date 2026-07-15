import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../services/api_services.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/components/number_of_guests_dialog.dart';
import '../../../widgets/two_option_custom_dialog.dart';
import '../../orders/new_order.dart';
import '../../orders/new_order_mobile.dart';
import '../../users and employees/change_user.dart';
import '../logic/table_action.dart';
import 'set_waiter_dialog.dart';
import 'table_operations_picker.dart';
import 'dine_in_pin_login_dialog.dart';

import 'dart:ui';

class _TableActionItem {
  const _TableActionItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String label;
  final IconData icon;
  final Future<void> Function() onTap;
  final bool isPrimary;
}

Future<void> _showTableActionsDialog({
  required BuildContext context,
  required List<_TableActionItem> actions,
}) async {
  final cs = Theme.of(context).colorScheme;
  final tt = Theme.of(context).textTheme;

  await showDialog(
    barrierDismissible: true,
    context: context,
    builder: (_) {
      return Dialog(
        backgroundColor: kTransparentColor,
        insetPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final desired = maxW.clamp(320.0, 520.0);
            final cols = desired < 420 ? 2 : 2; // keep consistent; tiles scale

            final tileHeight = desired < 380 ? 52.0 : 56.0;
            final r = appButtonRadius;
            final surface = cs.surfaceContainerHighest.withValues(alpha: 0.90);
            final border = cs.outline.withValues(alpha: 0.22);

            Widget tile(_TableActionItem a) {
              final fg = a.isPrimary ? kWhiteColor : cs.onSurface;
              final bg = a.isPrimary ? kBlackColor : kTransparentColor;
              final b = a.isPrimary ? kTransparentColor : border;
              final iconColor =
                  a.isPrimary ? kWhiteColor : cs.onSurfaceVariant;

              return SizedBox(
                height: tileHeight,
                child: CustomButton(
                  width: double.infinity,
                  padding: 10,
                  onTap: () async => a.onTap(),
                  borderColor: b,
                  color: bg,
                  widget: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Icon(a.icon, size: 18, color: iconColor),
                      const SizedBox(width: 10),
                      Flexible(
                        child: LocaleText(
                          a.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: tt.labelLarge?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ConstrainedBox(
              constraints: BoxConstraints(maxWidth: desired),
              child: ClipRRect(
                borderRadius: r,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: r,
                      border: Border.all(color: border, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: cs.shadow.withValues(alpha: 0.20),
                          blurRadius: 28,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(14, 14, 14, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: cs.onSurfaceVariant.withValues(alpha: 0.85),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: LocaleText(
                                  "Please choose an option",
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: tt.titleMedium?.copyWith(
                                    color: cs.onSurface,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: Locales.string(context, "Close"),
                                onPressed: () => Navigator.pop(context),
                                icon: Icon(Icons.close,
                                    color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: actions.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: (desired / cols) / tileHeight,
                            ),
                            itemBuilder: (context, i) => tile(actions[i]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

/// When the `user_login_in_dine_in` admin flag is enabled, require the operator
/// to authenticate (PIN login) before any dine-in table action proceeds.
///
/// Returns `true` when the flow may continue — either the flag is off, or the
/// user successfully logged in. Returns `false` when the flag is on and the user
/// backed out of the login screen without authenticating, in which case the
/// caller must abort the table action.
Future<bool> _ensureDineInUserLogin(BuildContext context) async {
  final enabled = getLocalAdministrationByName(userLoginInDineInKey)
          ?["administrationValue"]
          ?.toString()
          .trim()
          .toLowerCase() ==
      "true";
  if (!enabled) return true;

  final result = await showDialog<dynamic>(
    context: context,
    barrierDismissible: true,
    builder: (_) => const DineInPinLoginDialog(),
  );

  if (result == 'fallback') {
    final loggedIn = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const ChangeUserScreen(isLogging: false)),
    );
    return loggedIn == true;
  }

  return result == true;
}

/// Unified entry: shows correct dialog depending on table status & admin flags.
Future<void> showNomanDialog({
  required BuildContext context,
  required Map tablePosition,
  required List tablePositions,
  required List allPositions,
  VoidCallback? onStateChanged,
  required VoidCallback onShowProductsPressed,
  Future<void> Function(Map tablePosition)? onAddOrderPressed,
  Future<void> Function(Map tablePosition)? onCheckInPressed,
  Future<void> Function(Map tablePosition)? onMakePaymentPressed,
  Future<void> Function(Map tablePosition)? onSplitOrderPressed,
  Future<void> Function(Map tablePosition)? onPrintToKitchenPressed,
  Future<void> Function(Map tablePosition)? onPrintPreReceiptPressed,
}) async {
  // Gate every dine-in table tap behind a user login when the admin flag is set.
  if (!await _ensureDineInUserLogin(context)) return;
  if (!context.mounted) return;

  // A table is available for check-in only when there is no active session.
  final entry = tablePosition["positionEntry"];
  final isAvailable = entry == null;

  if (isAvailable) {
    final openFormValue = getLocalAdministrationByName(
            openFunctionPositionFormKey)?["administrationValue"]
        ?.toString();
    final openForm = openFormValue == "true" || openFormValue == "True";
    if (openForm) {
      await showDialog(
        barrierDismissible: true,
        context: context,
        builder: (_) => TwoOptionCustomDialog(
          leftButtonText: "Check in",
          rightButtonText: "Add order",
          leftButtonPressed: () async {
            final askGuests = getLocalAdministrationByName(
                    enterGuestNumberKey)?["administrationValue"] ==
                "true";
            if (askGuests) {
              final guests = await _askGuests(context, tablePosition);
              if (guests == null) return;
            }
            if (onCheckInPressed != null) {
              Navigator.pop(context);
              await onCheckInPressed(tablePosition);
              return;
            }
            Navigator.pop(context); // close TwoOption
            await makeTableBusyFunction(
                context, tablePosition, tablePositions, allPositions);
            onStateChanged?.call();
          },
          rightButtonPressed: () async {
            final askGuests = getLocalAdministrationByName(
                    enterGuestNumberKey)?["administrationValue"] ==
                "true";
            if (askGuests) {
              final guests = await _askGuests(context, tablePosition);
              if (guests == null) return;
            }
            if (onAddOrderPressed != null) {
              Navigator.pop(context);
              await onAddOrderPressed(tablePosition);
              return;
            }
            Navigator.pop(context); // close TwoOption
            final success = await makeTableBusyFunction(
                context, tablePosition, tablePositions, allPositions);
            onStateChanged?.call();

            if (!success) return; // check-in failed — don't open order screen

            final isCart = getLocalAdministrationByName(
                    orderUsingCartKey)?["administrationValue"] ==
                "true";
            final route = CupertinoPageRoute(
              builder: (_) => (isMobileView || isCart)
                  ? NewOrderMobileScreen(position: tablePosition)
                  : NewOrderScreen(position: tablePosition),
            );
            Navigator.push(context, route).then((value) async {
              if (value == true) {
                // popContext: false — dialog is gone; we're in .then() after push returned.
                await makeTableAvailableFunction(
                    context, tablePosition, tablePositions, allPositions,
                    popContext: false);
              }
              // Always refresh so status changes (print-to-kitchen etc.) show.
              onStateChanged?.call();
            });
          },
        ),
      );
    } else {
      if (onCheckInPressed != null) {
        await onCheckInPressed(tablePosition);
      } else {
        // Direct check-in + open order (original "straight" path)
        await checkInTableStrait(
          context,
          tablePosition,
          tablePositions,
          allPositions,
          onStateChanged: onStateChanged,
        );
      }
    }
    return;
  }

  // BUSY: show options dialog
  final actions = <_TableActionItem>[
    _TableActionItem(
      label: "Check out",
      icon: Icons.logout_rounded,
      onTap: () async {
        await freeTableNew(
          context,
          tablePosition,
          tablePositions,
          allPositions,
        );
        onStateChanged?.call();
      },
    ),
    _TableActionItem(
      label: "Add order",
      icon: Icons.add_shopping_cart_rounded,
      isPrimary: true,
      onTap: () async {
        if (onAddOrderPressed != null) {
          Navigator.pop(context);
          await onAddOrderPressed(tablePosition);
          return;
        }
        showLoadingProgress(context);
        final lastOrder = await getLastOrderOfPosition(
          tablePosition["positionEntry"]?["position_entry_id"] ?? nullId,
          0,
          context,
        ).catchError((e) {
          showError(e.toString(), context);
          Navigator.pop(context);
          return null;
        });
        Navigator.pop(context); // loading
        Navigator.pop(context); // dialog
        final isCart = getLocalAdministrationByName(
                orderUsingCartKey)?["administrationValue"] ==
            "true";
        final route = CupertinoPageRoute(
          builder: (_) => (isMobileView || isCart)
              ? NewOrderMobileScreen(position: tablePosition, order: lastOrder)
              : NewOrderScreen(position: tablePosition, order: lastOrder),
        );
        Navigator.push(context, route).then((value) async {
          if (value == true) {
            // popContext: false — dialog was already dismissed above; we're in .then().
            await makeTableAvailableFunction(
              context,
              tablePosition,
              tablePositions,
              allPositions,
              popContext: false,
            );
          }
          // Always refresh so status changes (print-to-kitchen etc.) show.
          onStateChanged?.call();
        });
      },
    ),
    _TableActionItem(
      label: "Show Products",
      icon: Icons.receipt_long_rounded,
      onTap: () async {
        Navigator.pop(context);
        onShowProductsPressed();
      },
    ),
    if (selectedAppType != AppType.Waiter)
      _TableActionItem(
        label: "Make Payment",
        icon: Icons.payments_rounded,
        onTap: () async {
          if (onMakePaymentPressed != null) {
            Navigator.pop(context);
            await onMakePaymentPressed(tablePosition);
            return;
          }
          showLoadingProgress(context);
          final lastOrder = await getLastOrderOfPosition(
            tablePosition["positionEntry"]?["position_entry_id"] ?? nullId,
            0,
            context,
          ).catchError((e) {
            showError(e.message, context);
            Navigator.pop(context);
            return null;
          });
          Navigator.pop(context); // loading
          Navigator.pop(context); // dialog
          if (lastOrder != null) {
            final isCart = getLocalAdministrationByName(
                    orderUsingCartKey)?["administrationValue"] ==
                "true";
            final route = CupertinoPageRoute(
              builder: (_) => (isMobileView || isCart)
                  ? NewOrderMobileScreen(
                      position: tablePosition,
                      payFromDineIn: true,
                      order: lastOrder,
                    )
                  : NewOrderScreen(
                      position: tablePosition,
                      payFromDineIn: true,
                      order: lastOrder,
                    ),
            );
            // Mirror the other navigation paths: once the order screen pops
            // with `true` (payment completed for a dine-in table), free the
            // table and refresh. Without this the card stays on its busy
            // status (e.g. "waiting for order") after a successful payment.
            Navigator.push(context, route).then((value) async {
              if (value == true) {
                // Payment completed: mark the table Payed (it stays occupied,
                // guests may still be seated) instead of freeing it. Staff free
                // it later via the "Check out" action.
                await markTablePaidFunction(
                  context,
                  tablePosition,
                  tablePositions,
                  allPositions,
                );
              }
              // Always refresh so any status changes are reflected.
              onStateChanged?.call();
            });
          } else {
            showErrorSnackBar(context, "Order not available");
          }
        },
      ),
    _TableActionItem(
      label: "Split order",
      icon: Icons.call_split_rounded,
      onTap: () async {
        if (onSplitOrderPressed != null) {
          Navigator.pop(context);
          await onSplitOrderPressed(tablePosition);
          return;
        }
        Navigator.pop(context);
        await getLastOrderAndNavigate(
          context: context,
          tablePosition: tablePosition,
          tablePositions: tablePositions,
          allPositions: allPositions,
          splitOrder: true,
        );
      },
    ),
    _TableActionItem(
      label: "Print To Kitchen",
      icon: Icons.print_rounded,
      onTap: () async {
        if (onPrintToKitchenPressed != null) {
          Navigator.pop(context);
          await onPrintToKitchenPressed(tablePosition);
          return;
        }
        Navigator.pop(context);
        await getLastOrderAndNavigate(
          context: context,
          tablePosition: tablePosition,
          tablePositions: tablePositions,
          allPositions: allPositions,
          isPrintToKitchen: true,
        );
      },
    ),
    _TableActionItem(
      label: "Print pre receipt",
      icon: Icons.receipt_rounded,
      onTap: () async {
        if (onPrintPreReceiptPressed != null) {
          Navigator.pop(context);
          await onPrintPreReceiptPressed(tablePosition);
          return;
        }
        Navigator.pop(context);
        await getLastOrderAndNavigate(
          context: context,
          tablePosition: tablePosition,
          tablePositions: tablePositions,
          allPositions: allPositions,
          isPrintPreReceipt: true,
        );
      },
    ),
    _TableActionItem(
      label: "Move To Another Table",
      icon: Icons.swap_horiz_rounded,
      onTap: () async {
        Navigator.pop(context);
        await showTableOperationPicker(
          context: context,
          operation: TablePickerOperation.changeTable,
          sourceTable: tablePosition,
          allPositions: allPositions,
          onSuccess: () => onStateChanged?.call(),
        );
      },
    ),
    _TableActionItem(
      label: "Move Guest",
      icon: Icons.person_pin_circle_rounded,
      onTap: () async {
        Navigator.pop(context);
        await showTableOperationPicker(
          context: context,
          operation: TablePickerOperation.moveGuest,
          sourceTable: tablePosition,
          allPositions: allPositions,
          onSuccess: () => onStateChanged?.call(),
        );
      },
    ),
    _TableActionItem(
      label: "Merge Tables",
      icon: Icons.call_merge_rounded,
      onTap: () async {
        Navigator.pop(context);
        await showTableOperationPicker(
          context: context,
          operation: TablePickerOperation.merge,
          sourceTable: tablePosition,
          allPositions: allPositions,
          onSuccess: () => onStateChanged?.call(),
        );
      },
    ),
    _TableActionItem(
      label: "Set Waiter",
      icon: Icons.person_rounded,
      onTap: () async {
        Navigator.pop(context);
        await showSetWaiterDialog(
          context: context,
          tablePosition: tablePosition,
          onSuccess: () => onStateChanged?.call(),
        );
      },
    ),
  ];

  await _showTableActionsDialog(context: context, actions: actions);
}

/// Direct "Add order" flow without showing the table dialog.
/// Mirrors the "Add order" button behavior from the dialog.
Future<void> openAddOrderDirect({
  required BuildContext context,
  required Map tablePosition,
  required List tablePositions,
  required List allPositions,
  VoidCallback? onStateChanged,
}) async {
  // Gate every dine-in table tap behind a user login when the admin flag is set.
  if (!await _ensureDineInUserLogin(context)) return;
  if (!context.mounted) return;

  final entry = tablePosition["positionEntry"];
  final isAvailable = entry == null;

  if (isAvailable) {
    final askGuests = getLocalAdministrationByName(
            enterGuestNumberKey)?["administrationValue"] ==
        "true";
    if (askGuests) {
      final guests = await _askGuests(context, tablePosition);
      if (guests == null) return;
    }

    final openForm = getLocalAdministrationByName(
                openFunctionPositionFormKey)?["administrationValue"] ==
            "true" ||
        getLocalAdministrationByName(
                openFunctionPositionFormKey)?["administrationValue"] ==
            "True";

    if (openForm) {
      final success = await makeTableBusyFunction(
          context, tablePosition, tablePositions, allPositions);
      onStateChanged?.call();

      if (!success) return; // check-in failed — don't open order screen

      final isCart = getLocalAdministrationByName(
              orderUsingCartKey)?["administrationValue"] ==
          "true";
      final route = CupertinoPageRoute(
        builder: (_) => (isMobileView || isCart)
            ? NewOrderMobileScreen(position: tablePosition)
            : NewOrderScreen(position: tablePosition),
      );
      Navigator.push(context, route).then((value) async {
        if (value == true) {
          // popContext: false — we're in .then() after push returned, no dialog to dismiss.
          await makeTableAvailableFunction(
              context, tablePosition, tablePositions, allPositions,
              popContext: false);
        }
        // Always refresh so status changes (print-to-kitchen etc.) show.
        onStateChanged?.call();
      });
      return;
    }

    await checkInTableStrait(
      context,
      tablePosition,
      tablePositions,
      allPositions,
      onStateChanged: onStateChanged,
    );
    return;
  }

  await getLastOrderAndNavigate(
    context: context,
    tablePosition: tablePosition,
    tablePositions: tablePositions,
    allPositions: allPositions,
    onStateChanged: onStateChanged,
  );
}

/// Ask for number of guests when required by admin flag.
Future<int?> _askGuests(BuildContext context, Map tablePosition) async {
  final raw = tablePosition["positionType"]?["guest_no"];
  var initial = int.tryParse((raw ?? '1').toString()) ?? 1;
  if (initial < 1) initial = 1;

  final result = await showNumberOfGuestsDialog(
    context: context,
    initialCount: initial,
    minCount: 1,
  );
  if (result != null) {
    numberOfGuests = result;
  }
  return result;
}
