import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../constants.dart';
import '../../../global/global_data.dart';
import '../../../global/global_functions.dart';
import '../../../models/employee.dart';
import '../../../services/crm_api_services.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/reusable_input.dart';

class AddReminderPage extends StatefulWidget {
  const AddReminderPage({Key? key}) : super(key: key);

  @override
  State<AddReminderPage> createState() => _AddReminderPageState();
}

class _AddReminderPageState extends State<AddReminderPage> {
  final txtSubject = TextEditingController();
  final txtDescription = TextEditingController();
  final txtStartDate = TextEditingController();
  final txtStartTime = TextEditingController();
  final txtEndDate = TextEditingController();
  final txtEndTime = TextEditingController();
  final txtPriority = TextEditingController();
  List<DropdownMenuItem<Priority>> priorityDropdownItems = [
    const DropdownMenuItem(
      value: Priority.Low,
      child: Text('Low'),
    ),
    const DropdownMenuItem(
      value: Priority.Lowest,
      child: Text('Lowest'),
    ),
    const DropdownMenuItem(
      value: Priority.Normal,
      child: Text('Normal'),
    ),
    const DropdownMenuItem(
      value: Priority.High,
      child: Text('High'),
    ),
    const DropdownMenuItem(
      value: Priority.Highest,
      child: Text('Highest'),
    ),
  ];
  List<DropdownMenuItem<Status>> statusDropdownItems = [
    const DropdownMenuItem(
      value: Status.Open,
      child: Text('Open'),
    ),
    const DropdownMenuItem(
      value: Status.InWork,
      child: Text('InWork'),
    ),
    const DropdownMenuItem(
      value: Status.Done,
      child: Text('Done'),
    ),
    const DropdownMenuItem(
      value: Status.Reassigned,
      child: Text('Reassigned'),
    ),
    const DropdownMenuItem(
      value: Status.ReDone,
      child: Text('ReDone'),
    ),
    const DropdownMenuItem(
      value: Status.Finished,
      child: Text('Finished'),
    ),
  ];
  late Employee employee;
  late Priority selectedPriority;
  late Status selectedStatus;
  final txtComment = TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    employee = Provider.of<GlobalData>(context,listen: false).signedEmployee;
    selectedPriority = Priority.Low;
    selectedStatus = Status.Open;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Reminder"),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
            padding: EdgeInsets.symmetric(horizontal: 20),
        children: [
          sizedBox20,
          Column(
            children: [
              sizedBox20,ReusableInput(
                controller: txtSubject,
                labelText: "Subject",

              ), sizedBox20,ReusableInput(
                controller: txtDescription,
                labelText: "Description",

              ),
              sizedBox10,
              Row(
                children:<Widget>[
                  Expanded(
                    child: InkWell(
                      onTap: (){
                        showDatePicker(context: context,initialDate: DateTime.now(),

                            firstDate: DateTime(1999),lastDate: DateTime(2050))
                            .then((value)  {
                            print("is the date value");
                            print(value.toString());

                          if(value!=null){
                            txtStartDate.text = value.toString().substring(0, 10);
                          }
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                        height: 60,
                        decoration: containerDecoration.copyWith(
                            border: Border.all(color: kBlackColor.withValues(alpha: 0.54),width: 1)
                        ),
                        child: TextFormField(
                          enabled: false,
                          controller: txtStartDate,
                          decoration: const InputDecoration(
                              hintText: "Start Date",
                              border: InputBorder.none,
                              errorStyle: TextStyle(
                                  color: kRedColor,
                                  fontSize: 14
                              )
                          ),
                        ),
                      ),
                    ),
                  ),
                  sizedBoxWidth10,
                  Expanded(
                    child: InkWell(
                      borderRadius: roundedRadiusBy10,
                      onTap: (){
                        showTimePicker(
                          context: context,  initialTime: TimeOfDay.now(),
                        ).then((value) {
                          if(value !=null){
                            txtStartTime.text = getTime(value).toString();
                          }
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                        height: 60,
                        decoration: containerDecoration.copyWith(
                            border: Border.all(color: kBlackColor.withValues(alpha: 0.54),width: 1)

                        ),
                        child: TextFormField(
                          style: const TextStyle(fontSize: 14),
                          enabled: false,

                          decoration: InputDecoration(
                              hintText: 'Start Time',
                              border: InputBorder.none,
                              fillColor: Theme.of(context).primaryColor,
                              suffixIcon:  const Icon(CupertinoIcons.time),
                              errorStyle: const TextStyle(
                                  color: kRedColor
                              )
                          ),
                          textInputAction: TextInputAction.next,
                          controller: txtStartTime,

                        ),
                      ),
                    ),
                  ),
                ],
              ),
              sizedBox20,
              Row(
                children: <Widget>[
                  Expanded(
                    child: InkWell(
                      onTap: (){
                        showDatePicker(context: context,initialDate: DateTime.now(),

                            firstDate: DateTime(1999),lastDate: DateTime(2050))
                            .then((value)  {
                          if(value!=null){
                            txtEndDate.text = value.toString().substring(0, 10);
                          }
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                        height: 60,
                        decoration: containerDecoration.copyWith(
                            border: Border.all(color: kBlackColor.withValues(alpha: 0.54),width: 1)
                        ),
                        child: TextFormField(
                          enabled: false,

                          controller: txtEndDate,
                          decoration: const InputDecoration(
                              hintText: "End Date",
                              border: InputBorder.none,
                              errorStyle: TextStyle(
                                  color: kRedColor,
                                  fontSize: 14
                              )
                          ),
                        ),
                      ),
                    ),
                  ),
                  sizedBoxWidth10,
                  Expanded(
                    child: InkWell(
                      borderRadius: roundedRadiusBy10,
                      onTap: (){
                        showTimePicker(
                          context: context,  initialTime: TimeOfDay.now(),
                        ).then((value) {
                          if(value !=null){
                            txtEndTime.text = getTime(value).toString();
                          }
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                        height: 60,
                        decoration: containerDecoration.copyWith(
                            border: Border.all(color: kBlackColor.withValues(alpha: 0.54),width: 1)

                        ),
                        child: TextFormField(
                          style: const TextStyle(fontSize: 14),
                          enabled: false,

                          decoration: InputDecoration(
                              hintText: 'End Time',
                              border: InputBorder.none,
                              fillColor: Theme.of(context).primaryColor,
                              suffixIcon:  const Icon(CupertinoIcons.time),
                              errorStyle: const TextStyle(
                                  color: kRedColor
                              )
                          ),
                          textInputAction: TextInputAction.next,
                          controller: txtEndTime,

                        ),
                      ),
                    ),
                  ),
                ],
              ),
              sizedBox10,
              Row(
                children: [
                  sizedBoxWidth10,
                   Text("Priority",style: textNormalBlackStyle,),
                ],
              ),
              sizedBox10,

              Container(
                height: 60,
                padding: EdgeInsets.symmetric(
                    horizontal: 20),
                decoration: BoxDecoration(
                    border: Border.all(
                        width: 1, color: kBlackColor.withValues(alpha: 0.54)),
                    borderRadius: roundedRadiusBy15),
                child: Center(
                  child: DropdownButton<Priority>(
                      isExpanded: true,
                      underline: const SizedBox(),
                      value: selectedPriority,
                      items: priorityDropdownItems,
                      onChanged: (priority) {
                        setState(() {
                        selectedPriority = priority!;
                        });

                      }),
                ),
              ),
              sizedBox10,
              Row(
                children: [
                  sizedBoxWidth10,
                   Text("Status",style: textNormalBlackStyle,),
                ],
              ),
              sizedBox10,              Container(
                height: 60,
                padding: EdgeInsets.symmetric(
                    horizontal: 20),
                decoration: BoxDecoration(
                    border: Border.all(
                        width: 1, color: kBlackColor.withValues(alpha: 0.54)),
                    borderRadius: roundedRadiusBy15),
                child: Center(
                  child: DropdownButton<Status>(
                      isExpanded: true,
                      underline: const SizedBox(),
                      value: selectedStatus,
                      items: statusDropdownItems,
                      onChanged: (status) {
                        setState(() {
                        selectedStatus = status!;

                        });
                      }),
                ),
              ),
              sizedBox10,
            ],
          ),
          Row(
            children: [
              Expanded(
                child: CustomButton(onTap: ()async{
                  String newGuid = const Uuid().v4();
                    if(isValidate()){
                      showLoadingProgress(context);
                      await addReminder({
                        "created_by":employee.employeeId!,
                        "reminder_subject":txtSubject.text,
                        "description":txtDescription.text,
                        "start":"${txtStartDate.text} ${txtStartTime.text}",
                        "end":"${txtEndDate.text} ${txtEndTime.text}",
                        "priority":txtPriority.text,
                        "related_to":employee.employeeId!,
                        "priority":selectedPriority.index.toString(),
                        "status":selectedStatus.index.toString(),
                        "reminderid":newGuid,
                      });
                      Navigator.pop(context);
                      Navigator.pop(context);

                  }
                }, widget:  Center(child: Text("Save",style: textNormalWhiteStyle,),)),
              ),
            ],
          ),

          sizedBox100,
        ],
      ),
    );
  }


  bool isValidate() {
    if (txtSubject.text.isEmpty) {
      showErrorSnackBar(context, "Please Enter a subject!");
      return false;
    }
    if (txtDescription.text.isEmpty) {
      showErrorSnackBar(context, "Please Enter a Description!");
      return false;
    }
    if (txtStartDate.text.isEmpty) {
      showErrorSnackBar(context, "Please Enter start date!");
      return false;
    }
    if (txtEndDate.text.isEmpty) {
      showErrorSnackBar(context, "Please Enter end date!");
      return false;
    }    if (txtStartTime.text.isEmpty) {
      showErrorSnackBar(context, "Please Enter start Time!");
      return false;
    }
    if (txtEndTime.text.isEmpty) {
      showErrorSnackBar(context, "Please Enter end Time!");
      return false;
    }
    return true;
  }

}
