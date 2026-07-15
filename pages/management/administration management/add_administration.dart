import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:resturantpos/global/global_data.dart';
import 'package:resturantpos/models/administration.dart';
import 'package:uuid/uuid.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../services/api_services.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/reusable_input.dart';

class AddAdministration extends StatefulWidget {
  const AddAdministration({Key? key}) : super(key: key);

  @override
  State<AddAdministration> createState() => _AddAdministrationState();
}

class _AddAdministrationState extends State<AddAdministration> {
  late TextEditingController txtAdministrationName = TextEditingController();
  late TextEditingController txtAdministrationValue = TextEditingController();
  late TextEditingController txtBranch = TextEditingController();

  final formKey = GlobalKey<FormState>();
  Map? selectedBranch;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20),
            width: getWidth(context),
            height: getHeight(context),
            child: Form(
              key: formKey,
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.only(
                    bottom: 50, right: 10, left: 10, top: 20),
                children: [
                  Row(
                    children:  [
                      CupertinoNavigationBarBackButton(
                        color: kTextColor,
                      ),
                      LocaleText(
                        'Add Administration',
                        style: TextStyle(
                            color: kTextColor,
                            fontSize: 28,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.start,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ReusableInput(
                          controller: txtAdministrationName,
                          labelText: 'Administration Name',
                          errorText: 'Name can\'t be empty',
                          keyboardType: TextInputType.text,
                        ),
                      ),
                      sizedBoxWidth(10),
                      Expanded(
                        child: ReusableInput(
                          controller: txtAdministrationValue,
                          labelText: 'Administration value',
                          errorText: 'value can\'t be empty',
                          keyboardType: TextInputType.text,
                        ),
                      ),

                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  sizedBox20,
                  // InkWell(
                  //   onTap: () {
                  //     Navigator.push(
                  //         context,
                  //         CupertinoPageRoute(
                  //             builder: (_) => SelectBranch(
                  //                   onSelect: (value) {
                  //                     selectedBranch = value;
                  //                     setState(() {
                  //                       txtBranch.text =
                  //                           selectedBranch!["branchName"];
                  //                     });
                  //                   },
                  //                 )));
                  //   },
                  //   child: ReusableInput(
                  //     controller: txtBranch,
                  //     enabled: false,
                  //     labelText: "Select Branch",
                  //   ),
                  // ),
                  const SizedBox(
                    height: 80,
                  ),
                  CustomButton(
                    onTap: () async {
                      String administrationId = const Uuid().v4();
                      if (await isValidate()) {
                      showLoadingProgress(context);
                        Administration administration = Administration(
                            administrationId: administrationId,
                            administrationName: txtAdministrationName.text,
                            administrationValue: txtAdministrationValue.text,
                            branchId: Provider.of<GlobalData>(context,listen: false).branch["branchId"],);
                        // ignore: use_build_context_synchronously
                        await addAdministration(administration, context);
                        //   ignore: use_build_context_synchronously
                        Navigator.pop(context);
                        Navigator.pop(context);
                      }
                    },
                    margin: 15,
                    borderRadius: 30,
                    widget:  LocaleText(
                      "Save",
                      style: TextStyle(
                          color: kTextColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> isValidate() async {
    if (!(formKey.currentState!.validate())) {
      return false;
    }

    return true;
  }
}
