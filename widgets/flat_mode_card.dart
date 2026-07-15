import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../constants.dart';

class FlatItemCard extends StatefulWidget {
  final String imgPath;
  final String  text;

  final VoidCallback callBack;
  final Color color;
  final Color ? imageColor;
  final double ? imageWidth;
  final double ? padding;
  const FlatItemCard({Key? key, required this.imgPath, required this.text, required this.callBack, required this.color, this.imageColor, this.imageWidth, this.padding}) : super(key: key);


  @override
  State<FlatItemCard> createState() => _FlatItemCardState();
}

class _FlatItemCardState extends State<FlatItemCard> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      child: InkWell(
        onTap: widget.callBack,
        child: Card(
          color: widget.color,
          margin: EdgeInsets.all(3),
          shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy10),
          child: Padding(
            padding: EdgeInsets.symmetric( vertical: 5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                 Expanded(
                   child: Padding(
                     padding:  EdgeInsets.symmetric(horizontal:widget.padding??0),
                     child: Image.asset(widget.imgPath,width:widget.imageWidth ?? 120,fit: BoxFit.fill
                       ,color: widget.imageColor,),
                   ),
                 ),
                sizedBoxWidth10,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LocaleText(
                      widget.text,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style:  TextStyle(
                        color: kWhiteColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 22,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
