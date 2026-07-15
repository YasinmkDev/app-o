import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import '../../../constants.dart';
import '../../../global/global_data.dart';
import '../../../global/global_functions.dart';
import '../../../services/crm_api_services.dart';
import '../../../widgets/custom_cupertino_dialog.dart';
import '../calendar/my_calendar.dart';

class MyReminders extends StatefulWidget {
  const MyReminders({Key? key}) : super(key: key);

  @override
  State<MyReminders> createState() => _MyRemindersState();
}

class _MyRemindersState extends State<MyReminders> {
  List myReminderList = [];
  final scrollController = ScrollController();
  bool isLoadingMore = false;
  bool isLoading = true;
  int offset = 0;
  bool isMarking = false;
  bool isDoing = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchMyReminders();
    scrollController.addListener(scrollListener);
  }

  Future<void> fetchMyReminders() async {
    print(offset);
    List newItems = await getMyReminders(
        Provider.of<GlobalData>(context, listen: false).signedUser.employeeId!,
        offset);
    myReminderList.addAll(newItems);
    setState(() {
      isLoading = false;
    });
  }

  void scrollListener() async {
    if (isLoadingMore) return;
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      offset += 30;
      setState(() {
        isLoadingMore = true;
      });
      await fetchMyReminders();
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Material(
        color: const Color(0xffEFC84A),
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: fullRoundedRadius),
        child: InkWell(
            onTap: () {
              if (myReminderList.isNotEmpty) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => MyCalendar(
                              reminders: myReminderList,
                            ))).then((value) {
                  setState(() {});
                });
              } else {
                showToast(Locales.string(context, "You have no reminders"));
              }
            },
            child: Image.asset(
              "assets/images/calendar.png",
              fit: BoxFit.cover,
              width: 90,
            )),
      ),
      body: myReminderList.isNotEmpty
          ? ListView.builder(
              controller: scrollController,
              padding: EdgeInsets.symmetric(vertical: 20, horizontal: kPaddingSmall),
              itemCount: myReminderList.length + 1,
              itemBuilder: (context, index) {
                if (index < myReminderList.length) {
                  return InkWell(
                    onLongPress: () {
                      showCupertinoModalPopup(
                          context: context,
                          builder: (_) {
                            return CustomCupertinoDialog(
                              alertText: 'Do you want to delete this reminder',
                              contentText: '',
                              yesPressed: () async {
                                showLoadingProgress(context);
                                await deleteMyReminder(
                                    myReminderList[index]["reminderid"]);
                                showToast(Locales.string(
                                    context,Locales.string(context, "reminder deleted successfully")));
                                myReminderList.clear();
                                Navigator.pop(context);
                                Navigator.pop(context);
                                fetchMyReminders();
                              },
                              noPressed: () {
                                Navigator.pop(context);
                              },
                            );
                          });
                    },
                    child: reminderCard(
                        reminder: myReminderList[index], index: index),
                  );
                } else {
                  return isLoadingMore
                      ? const Center(
                          child: CupertinoActivityIndicator(
                          color: kPrimaryColor,
                          radius: 15,
                        ))
                      : Container();
                }
              })
          : Center(
        child:isLoading? const CupertinoActivityIndicator(): LocaleText("Empty",style: textNormalBlackStyle.copyWith(color: kTextColor),),
            ),
    );
  }

  Widget reminderCard({Key? key, required Map reminder, required int index}) {
    bool isRead = reminder["isReaded"];
    bool isDone = reminder["is_done"];
    return StatefulBuilder(
      builder: (context, setNewState) {
        return Card(
          shape:
              RoundedRectangleBorder(borderRadius: appSurfaceRadius),
          elevation: 5,
          child: Padding(
            padding: EdgeInsets.all(kPaddingSmall),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipRRect(
                        child: Image.asset(
                      'assets/images/reminder.png',
                      height: 50,
                      width: 50,
                    )),
                    const SizedBox(
                      width: 10,
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: getWidth(context) / 1.4,
                          child: Text(
                            reminder["reminder_subject"] ?? "",
                            style: textLargeStyle.copyWith(
                                color: kTextColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 16),
                          ),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        SizedBox(
                          width: getWidth(context) / 1.4,
                          child: Text(
                            reminder["reminder_description"] ?? "",
                            style: textNormalBlackStyle.copyWith(
                                overflow: TextOverflow.ellipsis,
                                color: kGreyColor.withValues(alpha: 0.4),
                                fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                sizedBox10,
                Padding(
                  padding: EdgeInsets.only(left: 10.0),
                  child: Row(
                    children: [
                      LocaleText(
                        "Start time",
                        style: textSmallStyle.copyWith(
                            color: kGreyColor.withValues(alpha: 0.9), fontSize: 13),
                      ),
                      const Text(": "),
                      Text(
                        getFormattedDateAndTime(
                            reminder["remider_starting_time"]),
                        style: textSmallStyle.copyWith(
                            color: kGreyColor.withValues(alpha: 0.6), fontSize: 13),
                      ),
                    ],
                  ),
                ),
                sizedBox10,
                Padding(
                  padding: EdgeInsets.only(left: 10.0),
                  child: Row(
                    children: [
                      LocaleText(
                        "End time",
                        style: textSmallStyle.copyWith(
                            color: kGreyColor.withValues(alpha: 0.9), fontSize: 13),
                      ),
                      const Text(": "),
                      Text(
                        getFormattedDateAndTime(
                            reminder["remider_ending_time"]),
                        style: textSmallStyle.copyWith(
                            color: kGreyColor.withValues(alpha: 0.6), fontSize: 13),
                      ),
                    ],
                  ),
                ),
                sizedBox10,
                Row(
                  children: [
                    Row(
                      children: [
                        isMarking
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.only(left: 12.0),
                                  child: CupertinoActivityIndicator(),
                                ),
                              )
                            : Checkbox(
                                value: isRead,
                                onChanged: (value) async {
                                  if (!isMarking) {
                                      isMarking = true;
                                    myReminderList.clear();

                                    setNewState(() {
                                      isRead = value!;
                                      print(isRead);
                                    });
                                    await markReminderAsRead(
                                        reminder["reminderid"]);
                                   await  fetchMyReminders();
                                    setNewState(() {isMarking = false;});
                                  }
                                }),
                        sizedBoxWidth10,
                        LocaleText(
                          "Mark as Read",
                          style: textSmallStyle.copyWith(
                              color: kGreyColor.withValues(alpha: 0.9), fontSize: 13),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        isDoing
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.only(left: 12.0),
                                  child: CupertinoActivityIndicator(),
                                ),
                              )
                            : Checkbox(
                                value: isDone,
                                onChanged: (value) async {
                                  if(!isDoing){
                                      isDoing = true;
                                    myReminderList.clear();
                                    setNewState(() {
                                      isDone = value!;
                                    });
                                    await markReminderAsDone(
                                        reminder["reminderid"]);
                                    await fetchMyReminders();
                                    setNewState(() {
                                      isDoing  = false;
                                    });
                                  }
                                }),
                        sizedBoxWidth10,
                        LocaleText(
                          "Mark as Done",
                          style: textSmallStyle.copyWith(
                              color: kGreyColor.withValues(alpha: 0.9), fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
