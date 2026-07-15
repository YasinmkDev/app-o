import 'dart:async';
import 'package:flutter/material.dart';

import 'package:resturantpos/global/global_vars.dart';

class CountdownTimer extends StatefulWidget {
  @override
  _CountdownTimerState createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  late Timer _timer;
  int  _days = 0,_hours = 0,_minutes = 0,_seconds = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }


  void _startTimer() async{
    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      _updateRemainingTime();
    });
  }

  void _updateRemainingTime() {
      final now = DateTime.now();
      final difference = expirationDate!.difference(now);
    setState(() {
       _days = difference.inDays;
       _hours = difference.inHours.remainder(24);
       _minutes = difference.inMinutes.remainder(60);
       _seconds = difference.inSeconds.remainder(60);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Trial expires in:'),
        SizedBox(height: 8),
        Text('$_days days, $_hours hours, $_minutes minutes, $_seconds seconds'),
      ],
    );
  }
}