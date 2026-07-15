import 'package:flutter/cupertino.dart';
import 'package:flutter_locales/flutter_locales.dart';

class CustomCupertinoDialog extends StatelessWidget {
  const CustomCupertinoDialog({Key? key,this.alertText, this.yesPressed, this.contentText, this.yesText,this.noPressed}) : super(key: key);
  final String ? alertText;
  final String ? contentText;
  final String ? yesText;
  final VoidCallback ?yesPressed;
  final VoidCallback ?noPressed;
  @override
  Widget build(BuildContext context) {
        return CupertinoAlertDialog(
          title: LocaleText(alertText!),
          content: LocaleText(contentText!),
          actions: [
            CupertinoDialogAction(
                onPressed:yesPressed,
                child: LocaleText(yesText ??'Yes')
            ),
            CupertinoDialogAction(
                onPressed:noPressed,
                child: const LocaleText('No')
            ),

          ],
        );
  }
}
