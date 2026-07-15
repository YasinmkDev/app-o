import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../constants.dart';

class BuildRow extends StatelessWidget {
  const BuildRow({Key? key,required this.title,required this.description}) : super(key: key);
  final String title;
  final String description;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: paddingBy5,
      decoration: BoxDecoration(

          borderRadius: roundedRadiusBy15,
          border: Border.all(width: 1,color: kGreyColor.withValues(alpha: 0.6))
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children:  [
              LocaleText(
                title,
                style: TextStyle(
                  color: kTextColor ,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(": "),
              Text(
                description,
                textAlign: TextAlign.center,
                style:  TextStyle(
                  color: kTextColor ,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),

        ],
      ),
    );
    ;
  }
}
