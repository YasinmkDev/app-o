

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:resturantpos/pages/crm/profile_page.dart';
import 'package:resturantpos/pages/crm/reminders/reminder_tabs.dart';
import 'package:resturantpos/pages/crm/tasks/tasks.dart';
import '../../widgets/crm_item_card.dart';
import 'leads/leads.dart';
import 'package:resturantpos/constants.dart';

class CrmHomePage extends StatefulWidget {
  const CrmHomePage({Key? key, this.payload}) : super(key: key);

  final String ? payload;

  @override
  State<CrmHomePage> createState() => _CrmHomePageState();
}

class _CrmHomePageState extends State<CrmHomePage> {


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: kTransparentColor,
        statusBarIconBrightness: Brightness.light
    ));
    return Scaffold(

      appBar: AppBar(
        title: const Text("Jobber"),
        centerTitle: true,
        actions: [
          InkWell(
            onTap: (){
              Navigator.push(context, MaterialPageRoute(builder: (_)=>const ProfilePage()));
            },
            child: const CircleAvatar(
              radius: 30.0,
              backgroundImage: AssetImage('assets/images/profile.png'),
            ),
          ),

        ],
      ),
      body: Column(
        children: [
          Expanded(child: CrmItemCard(imgPath: "assets/images/leads.png", text: "Leads Management", callBack: () {
            Navigator.push(context, MaterialPageRoute(builder: (_)=>const LeadsPage()));
          }, color: kBlueColor,)),
            Expanded(child: CrmItemCard(imgPath: "assets/images/tasks.png", text: "Tasks Management", callBack: () {
            Navigator.push(context, MaterialPageRoute(builder: (_)=>const TasksPage()));

          }, color: const Color(0xff9575CD),)),
            Expanded(child: CrmItemCard(imgPath: "assets/images/calendar.png", text: "Calendar", callBack: () {
            Navigator.push(context, MaterialPageRoute(builder: (_)=>const ReminderTabs()));

          }, color: const Color(0xffEFC84A),)),
        ],
      ),
    );
  }
}
