//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_locales/flutter_locales.dart';
// import 'package:resturantpos/models/administration.dart';
// import 'package:resturantpos/pages/branches.dart';
//
// import '../../../constants.dart';
// import '../../../global/global_functions.dart';
// import '../../../widgets/custom_button.dart';
// import '../../../widgets/reusable_input.dart';
//
// class EditAdministration extends StatefulWidget {
//   const EditAdministration({Key? key, required this.administration}) : super(key: key);
//   final Administration administration;
//
//   @override
//   State<EditAdministration> createState() => _EditAdministrationState();
// }
//
// class _EditAdministrationState extends State<EditAdministration> {
//   late TextEditingController txtAdministrationName = TextEditingController();
//   late TextEditingController txtSelectedBranch = TextEditingController();
//
//   final formKey = GlobalKey<FormState>();
//   Map ? selectedBranch;
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     txtAdministrationName.text = widget.administration.administrationName??"";
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: kTextWhiteColor,
//       body: SafeArea(
//         child: Center(
//           child: Container(
//             padding: EdgeInsets.symmetric(horizontal: 20),
//             width: getWidth(context),
//             height: getHeight(context),
//             child: Form(
//               key: formKey,
//               child: ListView(
//                 shrinkWrap: true,
//                 padding: EdgeInsets.only(bottom: 50,right: 10,left: 10,top: 20),
//                 children: [
//                   Row(
//                     children: [
//                       CupertinoNavigationBarBackButton(color: kTextColor,),
//                       const LocaleText('Edit Administration', style: TextStyle(
//                           color: kTextColor,
//                           fontSize: 28,
//                           fontWeight: FontWeight.bold),textAlign: TextAlign.start,),
//                     ],
//                   ),
//                   const SizedBox(height: 10,),
//                   const SizedBox(height: 10,),
//                   ReusableInput(controller: txtAdministrationName,labelText: 'Administration Name',errorText: 'Name can\'t be empty',keyboardType: TextInputType.text,),
//                   sizedBox20,
//                   InkWell(
//                     onTap: () {
//                       Navigator.push(
//                           context,
//                           CupertinoPageRoute(
//                               builder: (_) =>
//                                    BranchSelectionPage(
//                                     onSelect: (value) {
//                                       selectedBranch = value;
//                                       setState(() {
//                                         txtSelectedBranch.text = selectedBranch!["branch_name"];
//                                       });
//                                     }, isSelecting: true,)));
//                     },
//                     child: ReusableInput(
//                       controller: txtSelectedBranch,
//                       enabled: false,
//                       labelText: "Select Branch",
//                     ),
//                   ),
//                   const SizedBox(height: 80,),
//                   CustomButton( onTap: ()async{
//                     showLoadingProgress(context);
//                     if(await isValidate()){
//                       Administration administration = Administration(
//                         administrationId: widget.administration.administrationId,
//                         administrationName: txtAdministrationName.text,
//                       );
//                       // await updateCategory(administration, context);
//                       Navigator.pop(context);
//                       Navigator.pop(context);
//                     }
//                   },
//                     margin: 15,
//                     borderRadius: 30,
//                     widget: const LocaleText("Save",
//                       style: TextStyle(color: kTextWhiteColor,fontSize: 18,fontWeight: FontWeight.bold),
//                       textAlign: TextAlign.center,),),
//                   const SizedBox(height: 20,),
//
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//
//
//     );
//   }
//
//   Future<bool> isValidate() async{
//     if(!formKey.currentState!.validate()){
//       return false;
//     }
//
//     return true;
//   }
//
//
// }
//
