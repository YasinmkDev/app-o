import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/pages/crm/reminders/reminders.dart';

import '../../../constants.dart';
import 'add_reminder.dart';
import 'my_reminders.dart';

class ReminderTabs extends StatefulWidget {
  const ReminderTabs({Key? key}) : super(key: key);

  @override
  State<ReminderTabs> createState() => _ReminderTabsState();
}
class _ReminderTabsState extends State<ReminderTabs>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const LocaleText('Reminders'),
        elevation: 0,
        centerTitle: true,
        bottom:TabBar(
          controller: tabController,
          indicatorWeight: 5,
          indicatorColor: kPrimaryColor,
          labelColor: kPrimaryColor,
          unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60),
          labelStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
          ),
          indicator: const UnderlineTabIndicator(
              borderSide: BorderSide(width: 3, color: kPrimaryColor)),
          tabs: [
            Tab(
              child: LocaleText(
                'Assigned',
                style: textMediumStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w400),
              ),
            ),
            Tab(
              child: LocaleText(
                'My reminders',
                style: textMediumStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w400),
              ),
            ),
          ],
        ),

        actions: [
          Row(
            children: [
              Padding(
                padding: EdgeInsets.only(right: 10.0),
                child: IconButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AddReminderPage())).then((value) {
                        setState(() {});
                      });
                    },
                    icon: Icon(
                      Icons.add_alert_sharp,
                      color: Theme.of(context).colorScheme.onSurface,
                      size: 23,
                    )),
              ),
            ],
          )
        ],
      ),
      body: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Column(
            children: [
              Expanded(
                child: TabBarView(
                  controller: tabController,
                  children: const [
                    /// reminders
                    Reminders(),
                    MyReminders()
                  ],
                ),
              ),
            ],
          )),
    );
  }
}
