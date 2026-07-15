
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:timer_builder/timer_builder.dart';

import '../constants.dart';
import '../global/global_functions.dart';


class TimeWidget extends StatefulWidget {
  const TimeWidget({super.key,this.color});
  final Color? color;
  @override
  _TimeWidgetState createState() => _TimeWidgetState();
}

class _TimeWidgetState extends State<TimeWidget> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return  TimerBuilder.periodic(Duration(seconds: 1), builder: (c){
      return Text(getCurrentTime(),style: TextStyle(color:widget.color?? kPrimaryColor,fontSize: 32,fontWeight: FontWeight.w900),);
    });
  }
}
