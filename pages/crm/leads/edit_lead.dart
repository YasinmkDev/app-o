import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants.dart';
import '../../../global/global_data.dart';
import '../../../global/global_functions.dart';
import '../../../models/campaign.dart';
import '../../../models/employee.dart';
import '../../../services/crm_api_services.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/reusable_input.dart';

class EditLead extends StatefulWidget {
  final Map lead;
  const EditLead({Key? key, required this.lead}) : super(key: key);

  @override
  State<EditLead> createState() => _EditLeadState();
}

class _EditLeadState extends State<EditLead> {
  // final txtLeadStatus = TextEditingController();
  // final txtCampaign = TextEditingController();
  final txtFirstName = TextEditingController();
  final txtLastName = TextEditingController();
  final txtAddress = TextEditingController();
  final txtState = TextEditingController();
  final txtCity = TextEditingController();
  final txtEmail = TextEditingController();
  final txtPhone = TextEditingController();
  Campaign ? selectedCampaign;
  List<Campaign>  campaignDropDownList = [];
  List<String>  leadStatuses = [];

  String ? selectedLeadStatus;
  late Employee employee;

  final txtComment = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    employee = Provider.of<GlobalData>(context, listen: false).signedEmployee;
    txtFirstName.text = widget.lead["first_name"];
    txtLastName.text = widget.lead["last_name"];
    txtPhone.text = widget.lead["phone"];
    txtAddress.text = widget.lead["address"];
    txtEmail.text = widget.lead["email"];
    txtState.text = widget.lead["state"];
    txtCity.text = widget.lead["city"];
    selectedLeadStatus = widget.lead["lead_status"];
    txtComment.text = widget.lead["comment"] ??"";
    // fetchCampaigns();
    // fetchLeadStatuses();
  }
  final formKey = GlobalKey<FormState>();
  // void fetchLeadStatuses()async{
  //   Map statuses  = await getAdministrationByName("lead_status",context);
  //   print(statuses);
  //   String sts = statuses["administration_value"];
  //   List leadSts = sts.split(",");
  //   for(var c in leadSts) {
  //     leadStatuses.add(c);
  //   }
  //   selectedLeadStatus = leadStatuses[0];
  //   setState(() {
  //   });
  // }
  // void fetchCampaigns()async{
  //   List camps  = await getCampaigns(employee.employeeId!);
  //   for(var c in camps) {
  //     campaignDropDownList.add(Campaign.fromMap(c));
  //   }
  //   selectedCampaign = campaignDropDownList[0];
  //   setState(() {
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    // Navigator.pop(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Lead"),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20),
        children: [
          sizedBox20,
          Form(
            key: formKey,
            child: Column(
              children: [
                sizedBox20,
                ReusableInput(
                  controller: txtFirstName,
                  labelText: "First Name",
                  errorText: "Please Enter the lead first name!",

                ),
                sizedBox20,ReusableInput(
                  controller: txtLastName,
                  labelText: "Last Name",
                  errorText: "Please Enter the lead last name!",


                ),
                sizedBox20,ReusableInput(
                  controller: txtPhone,
                  labelText: "Phone",
                  errorText: "Please Enter the lead Phone!",

                ), sizedBox20,ReusableInput(
                  controller: txtEmail,
                  labelText: "Email",
                  errorText: "Please Enter the lead Email!",

                ), sizedBox20,ReusableInput(
                  controller: txtAddress,
                  labelText: "Address",
                  errorText: "Please Enter the lead address!",

                ),
                sizedBox20,ReusableInput(
                  controller: txtCity,
                  labelText: "City",
                  errorText: "Please Enter the lead city!",

                ),
                sizedBox20,ReusableInput(
                  controller: txtState,
                  labelText: "State",
                  errorText: "Please Enter the lead state!",

                ),
                sizedBox20,
                // Row(
                //   children: [
                //     sizedBoxWidth10,
                //      Text("Lead Status",style: textNormalBlackStyle,),
                //   ],
                // ),
                // sizedBox5,
                // Row(
                //   children: [
                //     Expanded(
                //       child: Container(
                //         height: 60,
                //         padding: EdgeInsets.symmetric(
                //             horizontal: 20),
                //         decoration: BoxDecoration(
                //             border: Border.all(
                //                 width: 1, color: kBlackColor.withValues(alpha: 0.54)),
                //             borderRadius: roundedRadiusBy15),
                //         child: Center(
                //             child: campaignDropDownList.isNotEmpty ? DropdownButton<Campaign>(
                //                 isExpanded: true,
                //                 underline: const SizedBox(),
                //                 value: selectedCampaign,
                //                 items: campaignDropDownList.map((Campaign ? campaign) {
                //                   return DropdownMenuItem<Campaign>(
                //                     value: campaign,
                //                     child: Text(
                //                         campaign!.name.toString()),
                //                   );
                //                 }).toList(),
                //                 onChanged: (Campaign ? campaign) {
                //                   selectedCampaign = campaign!;
                //                   setState(() {});
                //                 }):const CupertinoActivityIndicator()
                //
                //         ),
                //       ),
                //     ),
                //   ],
                // ),
                // sizedBox20,
                // Row(
                //   children: [
                //     sizedBoxWidth10,
                //      Text("Campaign",style: textNormalBlackStyle,),
                //   ],
                // ),
                // sizedBox5,
                // Row(
                //   children: [
                //     Expanded(
                //       child: Container(
                //         height: 60,
                //         padding: EdgeInsets.symmetric(
                //             horizontal: 20),
                //         decoration: BoxDecoration(
                //             border: Border.all(
                //                 width: 1, color: kBlackColor.withValues(alpha: 0.54)),
                //             borderRadius: roundedRadiusBy15),
                //         child: Center(
                //             child: leadStatuses.isNotEmpty ? DropdownButton(
                //                 isExpanded: true,
                //                 underline: const SizedBox(),
                //                 value: selectedLeadStatus,
                //                 items: leadStatuses
                //                     .map((String item) {
                //                   return DropdownMenuItem<
                //                       String>(
                //                     value: item.toString(),
                //                     child: Text(
                //                         item.toString()),
                //                   );
                //                 }).toList(),
                //                 onChanged: (type) {
                //                   selectedLeadStatus = type!;
                //                   setState(() {});
                //                 }):const CupertinoActivityIndicator()
                //
                //         ),
                //       ),
                //     ),
                //   ],
                // ),
                sizedBox20,

              ],
            ),
          ),
          ReusableInput(labelText: "Comment", controller: txtComment,maxLines: 3,padding: 15,),
          sizedBox20,
          Row(
            children: [
              Expanded(
                child: CustomButton(onTap: ()async{
                  print(employee.employeeId);
                  if(formKey.currentState!.validate()){
                    if(isValidate()){
                      showLoadingProgress(context);
                      int status =  await updateLead({
                        "firstName":txtFirstName.text,
                        "lastName":txtLastName.text,
                        "address":txtAddress.text,
                        "city":txtCity.text,
                        "state":txtState.text,
                        "email":txtEmail.text,
                        "phone":txtPhone.text,
                        "leadStatus":"Ok",
                        "campaignId":"00000000-0000-0000-0000-000000000000",
                        "comment":txtComment.text,
                      });
                      if(status == 200) {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      }else{
                        Navigator.pop(context);
                        showError("Something went wrong", context);
                      }
                    }
                  }
                }, widget:  Center(child: Text("Update",style: textNormalWhiteStyle,),)),
              ),
            ],
          ),
          sizedBox100,
        ],
      ),
    );
  }


  bool isValidate() {
    // if (selectedCampaign ==null) {
    //   showErrorSnackBar(context, "Please select a campaign!");
    //   return false;
    // }
    // if (selectedLeadStatus ==null) {
    //   showErrorSnackBar(context, "Please select a lead status!");
    //   return false;
    // }
    return true;
  }
}
