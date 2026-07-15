import 'package:flutter/cupertino.dart';

import '../global/global_functions.dart';

class SimpleCupertinoDialog extends StatelessWidget {
  const SimpleCupertinoDialog({Key? key,this.alertText, this.yesPressed, this.noPressed, this.contentText, this.noText}) : super(key: key);
  final String ? alertText;
  final String ? contentText;
  final String ? noText;
  final VoidCallback ?yesPressed;
  final VoidCallback ?noPressed;
  @override
  Widget build(BuildContext context) {
        // Callers pass either a localization key (e.g. "void_orderline") or a
        // ready-to-show sentence (e.g. "Are you sure ...?"). `tr` returns the
        // translation when the key exists and falls back to the original text
        // otherwise, so a missing key never leaks "$raw_key" into the dialog.
        return CupertinoAlertDialog(
          title: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(tr(context, alertText!, fallback: alertText!),
                style: const TextStyle(color: CupertinoColors.label)),
          ),
          content: contentText != null && contentText!.isNotEmpty
              ? Text(tr(context, contentText!, fallback: contentText!))
              : null,
          actions: [
            CupertinoDialogAction(
                child: Text(tr(context, 'yes', fallback: 'Yes')),
                onPressed: yesPressed,
            ),
            CupertinoDialogAction(
              onPressed: noPressed ??
                  () {
                    Navigator.pop(context);
                  },
              child: Text(tr(context, noText ?? 'cancel', fallback: noText ?? 'Cancel')),
            )
          ],
        );
  }
}
