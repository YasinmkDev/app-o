import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

import '../../../constants.dart';

class MyCalendar extends StatefulWidget {
  /// Creates the home page to display teh calendar widget.
  const MyCalendar({Key? key, required this.reminders}) : super(key: key);
  final List reminders;

  @override
  // ignore: library_private_types_in_public_api
  _MyCalendarState createState() => _MyCalendarState();
}

class _MyCalendarState extends State<MyCalendar> {
  List<String> calendarModes = ["Monthly", "Daily", "Weekly"];
  String selectedMode = "";
  CalendarView calendarView = CalendarView.month;
  final CalendarController _controller = CalendarController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    selectedMode = calendarModes[0];
  }

  void calendarTapped(CalendarTapDetails calendarTapDetails) {
    if (_controller.view == CalendarView.month &&
        calendarTapDetails.targetElement == CalendarElement.calendarCell) {
      _controller.view = CalendarView.day;
    } else if ((_controller.view == CalendarView.week ||
            _controller.view == CalendarView.workWeek) &&
        calendarTapDetails.targetElement == CalendarElement.viewHeader) {
      _controller.view = CalendarView.day;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text("Calendar"),
          centerTitle: true,
          elevation: 0,
        ),
        body: Padding(
          padding: EdgeInsets.all(kPaddingSmall),
          child: SfCalendar(
            controller: _controller,
            allowedViews: const [
              CalendarView.day,
              CalendarView.week,
              CalendarView.month,
            ],
            headerStyle: CalendarHeaderStyle(
              textStyle: TextStyle(fontFamily: appFontFamily),
            ),
            viewHeaderStyle: ViewHeaderStyle(
              backgroundColor: kPrimaryColor,
              dayTextStyle: TextStyle(fontFamily: appFontFamily, color: Colors.white),
              dateTextStyle: TextStyle(fontFamily: appFontFamily, color: Colors.white),
            ),
            appointmentTextStyle: TextStyle(fontFamily: appFontFamily, color: Colors.white),
            timeSlotViewSettings: TimeSlotViewSettings(
              timeTextStyle: TextStyle(fontFamily: appFontFamily),
            ),
            view: calendarView,
            dataSource: MeetingDataSource(_getDataSource()),
            // by default the month appointment display mode set as Indicator, we can
            // change the display mode as appointment using the appointment display
            // mode property
            monthViewSettings: MonthViewSettings(
              appointmentDisplayMode: MonthAppointmentDisplayMode.indicator,
              showAgenda: true,
              navigationDirection: MonthNavigationDirection.vertical,
              monthCellStyle: MonthCellStyle(
                textStyle: TextStyle(fontFamily: appFontFamily),
                trailingDatesTextStyle: TextStyle(fontFamily: appFontFamily, color: Colors.grey),
                leadingDatesTextStyle: TextStyle(fontFamily: appFontFamily, color: Colors.grey),
              ),
              agendaStyle: AgendaStyle(
                appointmentTextStyle: TextStyle(fontFamily: appFontFamily, color: Colors.white),
                dateTextStyle: TextStyle(fontFamily: appFontFamily),
                dayTextStyle: TextStyle(fontFamily: appFontFamily),
              ),
            ),
          ),
        ));
  }

  List<Meeting> _getDataSource() {
    final List<Meeting> meetings = <Meeting>[];
    for (var reminder in widget.reminders) {
      final DateTime startDate =
          DateTime.parse(reminder["remider_starting_time"]);
      final DateTime endDate =
          DateTime.parse(reminder["remider_ending_time"]);
      final DateTime startTime = DateTime(
          startDate.year,
          startDate.month,
          startDate.day,
          startDate.hour > 12 ? startDate.hour % 12 : startDate.hour);
      final DateTime endTime = startTime.add(Duration(hours: endDate.hour));
      print("start");
      print(startTime);
      print("end");
      print(endTime);
      meetings.add(Meeting(reminder["reminder_subject"] ??"", startTime, endTime,
          const Color(0xFF0F8644), false));
    }
    return meetings;
  }
// List<Meeting> _getDataSource() {
//   final List<Meeting> meetings = <Meeting>[];
//   final DateTime today = DateTime.now();
//   final DateTime startTime = DateTime(today.year, today.month, today.day,);
//   final DateTime endTime = startTime.add(const Duration(hours: 2));
//   meetings.add(Meeting(
//       'Conference', startTime, endTime, const Color(0xFF0F8644), false));
//   return meetings;
// }
}

/// An object to set the appointment collection data source to calendar, which
/// used to map the custom appointment data to the calendar appointment, and
/// allows to add, remove or reset the appointment collection.
class MeetingDataSource extends CalendarDataSource {
  /// Creates a meeting data source, which used to set the appointment
  /// collection to the calendar
  MeetingDataSource(List<Meeting> source) {
    appointments = source;
  }

  @override
  DateTime getStartTime(int index) {
    return _getMeetingData(index).from;
  }

  @override
  DateTime getEndTime(int index) {
    return _getMeetingData(index).to;
  }

  @override
  String getSubject(int index) {
    return _getMeetingData(index).eventName;
  }

  @override
  Color getColor(int index) {
    return _getMeetingData(index).background;
  }

  @override
  bool isAllDay(int index) {
    return _getMeetingData(index).isAllDay;
  }

  Meeting _getMeetingData(int index) {
    final dynamic meeting = appointments![index];
    late final Meeting meetingData;
    if (meeting is Meeting) {
      meetingData = meeting;
    }

    return meetingData;
  }
}

class Meeting {
  Meeting(this.eventName, this.from, this.to, this.background, this.isAllDay);

  String eventName;
  DateTime from;
  DateTime to;
  Color background;
  bool isAllDay;
}
