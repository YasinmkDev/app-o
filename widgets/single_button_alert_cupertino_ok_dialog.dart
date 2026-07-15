import 'package:flutter/cupertino.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';

class SingleButtonAlertCupertinoOkDialog extends StatelessWidget {
  const SingleButtonAlertCupertinoOkDialog({Key? key,this.alertText, this.onPressed, this.contentText}) : super(key: key);
  final String ? alertText;
  final String ? contentText;
  final VoidCallback ?onPressed;
  @override
  Widget build(BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(alertText!),
          content: Text(contentText!,style: textNormalStyle,),
          actions: [
            CupertinoDialogAction(
                onPressed:onPressed,
                child: const LocaleText("Ok")
            ),

          ],
        );
  }
}
