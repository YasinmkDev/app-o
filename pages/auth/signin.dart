// ignore_for_file: use_build_context_synchronously

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';

import '../../constants.dart';
import '../../global/global_data.dart';
import '../../global/global_functions.dart';
import '../../models/user.dart';
import '../../services/api_services.dart';
import '../../services/hive_services.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/reusable_input.dart';
import '../home_page.dart';
class SignIn extends StatefulWidget {
  const SignIn({Key? key}) : super(key: key);

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final formKey = GlobalKey<FormState>();
  late TextEditingController   txtEmail = TextEditingController();
  late TextEditingController   txtPassword = TextEditingController();
  var txtReason = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: kTransparentColor,
        systemNavigationBarColor: kTextWhiteColor,
        systemNavigationBarIconBrightness: Brightness.dark
    ));
  }
  @override
  Widget build(BuildContext context) {
    // Navigator.pop(context);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: kTransparentColor,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: kTextWhiteColor,
        systemNavigationBarIconBrightness: Brightness.dark

    ));
    return Scaffold(
      body: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 50),
          width: getWidth(context),
          height: getHeight(context),
          child: Form(
            key: formKey,
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.only(top: 50, bottom: 50),
              children: [
                SizedBox(height: getHeight(context)/4,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:  [
                    SizedBox(height: 50,),
                    LocaleText('Login', style: TextStyle(
                        color: kTextColor,
                        fontSize: 34,
                        fontWeight: FontWeight.bold),textAlign: TextAlign.center,),
                  ],
                ),
                 SizedBox(height: 20,),
                ReusableInput(controller: txtPassword,labelText: Locales.string(context,'password'),eyeVisible: true,errorText: Locales.string(context, 'Password cant be empty'),keyboardType: TextInputType.emailAddress,),
                const SizedBox(height: 20,),
                ReusableInput(controller: txtReason,labelText: Locales.string(context,'Reason'),errorText: ('Reason is required'),keyboardType: TextInputType.emailAddress,),
                const SizedBox(height: 20,),
                CustomButton( onTap: ()async{
                  if(formKey.currentState!.validate()){
                    FocusScope.of(context).unfocus();
                    if(await login()) {
                      Navigator.pop(context);
                      Navigator.pop(context,txtReason.text);
                    }else{
                      Navigator.pop(context);
                      showErrorSnackBar(context, "Email or password is invalid");
                    }
                  }

                }, widget: const LocaleText("Login",style: TextStyle(color: kTextWhiteColor,fontSize: 16,fontWeight: FontWeight.bold),textAlign: TextAlign.center,),),
                const SizedBox(height: 20,),

              ],
            ),
          ),
        ),
      ),
    );
  }
  Future login() async{
    showLoadingProgress(context);
    bool ?  user = await loginUser(txtEmail.text.trim(),txtPassword.text.trim());
    if(user) {
      // Provider.of<GlobalData>(context,listen: false).setSignedUser(user);
      // HiveService().updateSignedUserId(user.userId!);
      return true;
    }
    return false;
  }

}
