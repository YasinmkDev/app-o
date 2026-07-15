import 'package:flutter/material.dart';

/// Deletion confirmation dialog with optional print deletion report flag.
/// 
/// Shows a dialog asking user to confirm deletion of an order line with
/// an optional checkbox to print the deletion report.
class DeletionConfirmationDialog extends StatefulWidget {
  final String title;
  final String message;
  final String? reason;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final bool showPrintReportOption;

  const DeletionConfirmationDialog({
    Key? key,
    this.title = 'Confirm Deletion',
    this.message = 'Are you sure you want to delete this item?',
    this.reason,
    this.onConfirm,
    this.onCancel,
    this.showPrintReportOption = true,
  }) : super(key: key);

  @override
  State<DeletionConfirmationDialog> createState() =>
      _DeletionConfirmationDialogState();

  /// Show the deletion confirmation dialog and return the result.
  /// 
  /// Returns a Map with:
  /// - 'confirmed': bool - whether user confirmed deletion
  /// - 'printReport': bool - whether to print deletion report
  static Future<Map<String, dynamic>> show(
    BuildContext context, {
    String title = 'Confirm Deletion',
    String message = 'Are you sure you want to delete this item?',
    String? reason,
    bool showPrintReportOption = true,
  }) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return DeletionConfirmationDialog(
          title: title,
          message: message,
          reason: reason,
          showPrintReportOption: showPrintReportOption,
        );
      },
    );
    
    return result ?? {'confirmed': false, 'printReport': false};
  }
}

class _DeletionConfirmationDialogState
    extends State<DeletionConfirmationDialog> {
  bool _printReport = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.message),
            if (widget.reason != null && widget.reason!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Reason:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.reason!,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
            if (widget.showPrintReportOption) ...[
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('Print Deletion Report'),
                subtitle: const Text('Generate and print audit report'),
                value: _printReport,
                onChanged: (value) {
                  setState(() {
                    _printReport = value ?? false;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onCancel?.call();
            Navigator.of(context).pop({
              'confirmed': false,
              'printReport': false,
            });
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            widget.onConfirm?.call();
            Navigator.of(context).pop({
              'confirmed': true,
              'printReport': _printReport,
            });
          },
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
