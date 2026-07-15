import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../pages/printing page/print_repository.dart';
import '../../../utils.dart';
import '../../custom_button.dart';

/// Preferred API
void showPaymentSummaryDialog({
  required BuildContext context,
  required VoidCallback onOkPressed,
  required VoidCallback onPrintPressed,
  required double totalOrder,
  required double totalPaid,
  required double change,
  required List<Map<String, dynamic>> payments,
  // When provided, shows "Finish Order" button. The callback receives whether
  // the user wants the receipt printed (false when "No Print" is selected).
  void Function(bool shouldPrint)? onFinishOrder,
  VoidCallback? onCancel, // Optional: When provided, shows "Cancel" button
  // Task 1: show a printer dropdown (defaults to the saved printer, includes
  // a "No Print" option).
  bool showPrinterSelector = false,
  // Task 2: show an "Email receipt" button.
  bool showEmailButton = false,
  // Pre-fills the email field. Blank for generic/walk-in customers.
  String? customerEmail,
  // Sends the receipt to [email]. Returns true on success.
  Future<bool> Function(String email)? onSendEmail,
}) {
  showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return _PaymentSummaryDialog(
        onOkPressed: onOkPressed,
        onPrintPressed: onPrintPressed,
        totalOrder: totalOrder,
        totalPaid: totalPaid,
        change: change,
        payments: payments,
        onFinishOrder: onFinishOrder,
        onCancel: onCancel,
        showPrinterSelector: showPrinterSelector,
        showEmailButton: showEmailButton,
        customerEmail: customerEmail,
        onSendEmail: onSendEmail,
      );
    },
  );
}

class _PaymentSummaryDialog extends StatefulWidget {
  const _PaymentSummaryDialog({
    required this.onOkPressed,
    required this.onPrintPressed,
    required this.totalOrder,
    required this.totalPaid,
    required this.change,
    required this.payments,
    this.onFinishOrder,
    this.onCancel,
    this.showPrinterSelector = false,
    this.showEmailButton = false,
    this.customerEmail,
    this.onSendEmail,
  });

  final VoidCallback onOkPressed;
  final VoidCallback onPrintPressed;
  final double totalOrder;
  final double totalPaid;
  final double change;
  final List<Map<String, dynamic>> payments;
  final void Function(bool shouldPrint)? onFinishOrder;
  final VoidCallback? onCancel;
  final bool showPrinterSelector;
  final bool showEmailButton;
  final String? customerEmail;
  final Future<bool> Function(String email)? onSendEmail;

  @override
  State<_PaymentSummaryDialog> createState() => _PaymentSummaryDialogState();
}

class _PaymentSummaryDialogState extends State<_PaymentSummaryDialog> {
  /// Sentinel entry representing "do not print the receipt".
  static const PrinterInfo _noPrint = PrinterInfo(
    type: PrinterType.unsupported,
    id: '__no_print__',
    name: 'No Print',
  );

  List<PrinterInfo> _printers = const [];
  PrinterInfo? _selectedPrinter;
  bool _loadingPrinters = true;

  /// Whether the receipt should be printed given the current selection.
  bool get _shouldPrint =>
      _selectedPrinter != null && _selectedPrinter!.id != _noPrint.id;

  @override
  void initState() {
    super.initState();
    if (widget.showPrinterSelector) {
      _loadPrinters();
    } else {
      _loadingPrinters = false;
    }
  }

  String _keyFor(PrinterInfo p) => '${p.type.index}:${p.id}';

  Future<void> _loadPrinters() async {
    try {
      final found = await Discovery.findPrinters();
      final saved = await PrinterStore.load();

      final list = <PrinterInfo>[
        ...found.where((p) => p.type != PrinterType.unsupported),
      ];

      // Make sure the saved printer is selectable even if discovery missed it
      // (e.g. a remembered TCP/IP printer that is currently offline).
      if (saved != null &&
          !list.any((p) => p.type == saved.type && p.id == saved.id)) {
        list.insert(0, saved);
      }

      PrinterInfo selected;
      if (saved != null) {
        selected = list.firstWhere(
          (p) => p.type == saved.type && p.id == saved.id,
          orElse: () => saved,
        );
      } else if (list.isNotEmpty) {
        // No saved default yet: adopt the first discovered printer and persist
        // it so the rest of the app prints to the same one shown here.
        selected = list.first;
        await PrinterStore.save(selected);
      } else {
        selected = _noPrint;
      }

      if (!mounted) return;
      setState(() {
        _printers = list;
        _selectedPrinter = selected;
        _loadingPrinters = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _selectedPrinter = _noPrint;
        _loadingPrinters = false;
      });
    }
  }

  Future<void> _onPrinterChanged(String? key) async {
    if (key == null) return;
    final PrinterInfo selected = key == _keyFor(_noPrint)
        ? _noPrint
        : _printers.firstWhere((p) => _keyFor(p) == key, orElse: () => _noPrint);
    setState(() => _selectedPrinter = selected);
    // Persist a real selection so the rest of the app prints to it by default.
    if (selected.id != _noPrint.id) {
      await PrinterStore.save(selected);
    }
  }

  bool _isValidEmail(String email) {
    final re = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return re.hasMatch(email);
  }

  Future<void> _showEmailDialog() async {
    final controller =
        TextEditingController(text: (widget.customerEmail ?? '').trim());
    bool sending = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (emailContext) {
        return StatefulBuilder(
          builder: (emailContext, setEmailState) {
            return AlertDialog(
              backgroundColor: kBackgroundColor,
              shape: RoundedRectangleBorder(borderRadius: appSurfaceRadius),
              title: LocaleText(
                "Email receipt",
                style: textLargeStyle.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: kTextColor,
                ),
              ),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LocaleText(
                      "Enter the customer's email address",
                      style: TextStyle(
                        fontSize: 13,
                        color: kTextColor.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller,
                      enabled: !sending,
                      keyboardType: TextInputType.emailAddress,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: "name@example.com",
                        prefixIcon:
                            const Icon(Icons.email_outlined, color: kPrimaryColor),
                        border: OutlineInputBorder(
                          borderRadius: appSurfaceRadius,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: appSurfaceRadius,
                          borderSide: BorderSide(color: greyWithOpacity2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: appSurfaceRadius,
                          borderSide: const BorderSide(color: kPrimaryColor),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      sending ? null : () => Navigator.of(emailContext).pop(),
                  child: LocaleText(
                    "Cancel",
                    style: TextStyle(color: kRedColor),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    foregroundColor: kWhiteColor,
                  ),
                  onPressed: sending
                      ? null
                      : () async {
                          final email = controller.text.trim();
                          if (!_isValidEmail(email)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Please enter a valid email"),
                                backgroundColor: kRedColor,
                              ),
                            );
                            return;
                          }
                          setEmailState(() => sending = true);
                          final ok =
                              await widget.onSendEmail?.call(email) ?? false;
                          if (!emailContext.mounted) return;
                          Navigator.of(emailContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(ok
                                  ? "Receipt emailed to $email"
                                  : "Failed to send receipt email"),
                              backgroundColor: ok ? kGreenColor : kRedColor,
                            ),
                          );
                        },
                  child: sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: kWhiteColor,
                          ),
                        )
                      : LocaleText("Send"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: appSurfaceRadius,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LocaleText(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: kTextColor.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: kTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrinterSelector() {
    final items = <DropdownMenuItem<String>>[
      ..._printers.map(
        (p) => DropdownMenuItem<String>(
          value: _keyFor(p),
          child: Text(
            p.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: kTextColor),
          ),
        ),
      ),
      DropdownMenuItem<String>(
        value: _keyFor(_noPrint),
        child: LocaleText(
          "No Print",
          style: TextStyle(color: kRedColor, fontWeight: FontWeight.w600),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocaleText(
          "Printer",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: kTextColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: appSurfaceRadius,
            border: Border.all(color: greyWithOpacity2),
          ),
          child: _loadingPrinters
              ? Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    LocaleText(
                      "Loading printers...",
                      style: TextStyle(color: kGreyColor),
                    ),
                  ],
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedPrinter == null
                        ? _keyFor(_noPrint)
                        : _keyFor(_selectedPrinter!),
                    icon: const Icon(Icons.arrow_drop_down, color: kPrimaryColor),
                    items: items,
                    onChanged: _onPrinterChanged,
                  ),
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final listHeight = (size.height * 0.30).clamp(140.0, 280.0);

    return Dialog(
      backgroundColor: kBackgroundColor,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: appSurfaceRadius),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 550),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Clean Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: greyWithOpacity2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LocaleText(
                    "Payment summary",
                    style: textLargeStyle.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: kTextColor,
                    ),
                  ),
                  InkWell(
                    onTap: widget.onCancel ?? () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: kRedColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: kRedColor, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Totals
                    Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            label: "Total order",
                            value: Utils.formatPrice(widget.totalOrder),
                            color: kPrimaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statCard(
                            label: "Total paid",
                            value: Utils.formatPrice(widget.totalPaid),
                            color: kGreenColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statCard(
                            label: "Change",
                            value: Utils.formatPrice(widget.change),
                            color: kOrangeColor,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Payments header
                    LocaleText(
                      "Payments",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: kTextColor,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Payments list
                    Container(
                      height: listHeight,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: appSurfaceRadius,
                        border: Border.all(color: greyWithOpacity2),
                      ),
                      child: widget.payments.isEmpty
                          ? Center(
                              child: LocaleText(
                                "No payments",
                                style: TextStyle(color: kGreyColor),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(12),
                              itemCount: widget.payments.length,
                              separatorBuilder: (_, __) => Divider(
                                color: greyWithOpacity2,
                                height: 16,
                              ),
                              itemBuilder: (context, index) {
                                final p = widget.payments[index];
                                final name =
                                    p["payments_type_name"]?.toString() ?? "";
                                final amt =
                                    (p["amount"] as num?)?.toDouble() ?? 0.0;

                                return Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.payment,
                                            size: 20, color: kPrimaryColor),
                                        const SizedBox(width: 10),
                                        Text(
                                          name,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            color: kTextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      Utils.formatPrice(amt),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: kTextColor,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),

                    // Printer selector (Task 1)
                    if (widget.showPrinterSelector) ...[
                      const SizedBox(height: 20),
                      _buildPrinterSelector(),
                    ],

                    // Email receipt button (Task 2)
                    if (widget.showEmailButton) ...[
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: widget.onSendEmail == null
                              ? null
                              : _showEmailDialog,
                          icon: const Icon(Icons.email_outlined,
                              color: kPrimaryColor),
                          label: LocaleText(
                            "Email receipt",
                            style: TextStyle(
                              color: kPrimaryColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                                color: kPrimaryColor.withValues(alpha: 0.4)),
                            shape: RoundedRectangleBorder(
                                borderRadius: appSurfaceRadius),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Bottom Actions
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      width: double.infinity,
                      color: Theme.of(context).colorScheme.surface,
                      borderColor: kRedColor.withValues(alpha: 0.3),
                      onTap: widget.onCancel ?? () => Navigator.pop(context),
                      widget: Text(
                        "Cancel",
                        style: TextStyle(
                          color: kRedColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      width: double.infinity,
                      color: Theme.of(context).colorScheme.surface,
                      borderColor: _shouldPrint
                          ? kPrimaryColor.withValues(alpha: 0.3)
                          : greyWithOpacity2,
                      onTap: _shouldPrint ? widget.onPrintPressed : () {},
                      widget: Text(
                        "Print",
                        style: TextStyle(
                          color: _shouldPrint ? kPrimaryColor : kGreyColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      width: double.infinity,
                      color: kPrimaryColor,
                      onTap: widget.onFinishOrder != null
                          ? () => widget.onFinishOrder!(_shouldPrint)
                          : widget.onOkPressed,
                      widget: Text(
                        widget.onFinishOrder != null ? "Finish Order" : "Ok",
                        style: TextStyle(
                          color: kWhiteColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Backwards-compatible alias (your older code calls this)
void showPaymentSummeryForm({
  required BuildContext context,
  required VoidCallback onOkPressed,
  required VoidCallback onPrintPressed,
  required double totalOrder,
  required String totalPayed, // older signature used String
  required String change, // older signature used String
  required List payments, // older signature used List<dynamic>
}) {
  showPaymentSummaryDialog(
    context: context,
    onOkPressed: onOkPressed,
    onPrintPressed: onPrintPressed,
    totalOrder: totalOrder,
    totalPaid: double.tryParse(totalPayed) ?? 0,
    change: double.tryParse(change) ?? 0,
    payments: payments.cast<Map<String, dynamic>>(),
  );
}
