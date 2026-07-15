import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../constants.dart';
import '../global/global_functions.dart';

class ItemCard extends StatefulWidget {
  final String imgPath;
  final String  text;

  final VoidCallback callBack;
  final Color ? imageColor;
  final Color ? textColor;
  final double ? padding;
  const ItemCard({Key? key, required this.imgPath, required this.text, required this.callBack,   this.imageColor, this.padding, this.textColor}) : super(key: key);


  @override
  State<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<ItemCard> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.callBack,
      child: Container(
        width: isMobileView? 110.w:150,
        child: Column(

          children: [
             Padding(
               padding:  EdgeInsets.symmetric(horizontal:widget.padding??0),
               child: Image.asset(widget.imgPath,width:getWidth(context)<600? 80.w:100 ,color: widget.imageColor,),
             ),
            sizedBox10,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: LocaleText(
                    widget.text,
                    style:  TextStyle(
                      color: widget.textColor?? kTextColor,
                      fontWeight: FontWeight.w700,
                      fontSize: getWidth(context)<600? 12.w:18,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
