import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../constants.dart';

class CrmItemCard extends StatefulWidget {
  final String imgPath;
  final String  text;

  final VoidCallback callBack;
  final Color color;
  final Color ? imageColor;
  final double ? imageWidth;
  final double ? padding;
  const CrmItemCard({Key? key, required this.imgPath, required this.text, required this.callBack, required this.color, this.imageColor, this.imageWidth, this.padding}) : super(key: key);


  @override
  State<CrmItemCard> createState() => _CrmItemCardState();
}

class _CrmItemCardState extends State<CrmItemCard> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.callBack,
      child: Card(
        color: widget.color,
        shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
        child: Padding(
          padding: EdgeInsets.symmetric( vertical: kPaddingSmall),
          child: Row(
            children: [
               Padding(
                 padding:  EdgeInsets.symmetric(horizontal:widget.padding??0),
                 child: Image.asset(widget.imgPath,width:widget.imageWidth ?? 120,fit: BoxFit.cover,color: widget.imageColor,),
               ),
              sizedBoxWidth10,
              Row(
                children: [
                  LocaleText(
                    widget.text,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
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
    );
  }
}
