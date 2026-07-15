import 'package:flutter/cupertino.dart';
import 'package:flutter_locales/flutter_locales.dart';

class SingleButtonCupertinoDialog extends StatelessWidget {
  const SingleButtonCupertinoDialog({Key? key,this.alertText, this.onPressed, this.contentText}) : super(key: key);
  final String ? alertText;
  final String ? contentText;
  final VoidCallback ?onPressed;
  @override
  Widget build(BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(alertText!),
          content: Text(contentText!),
          actions: [
            CupertinoDialogAction(
                onPressed:onPressed,
                child: const LocaleText("Try Again")
            ),

          ],
        );
  }
}
