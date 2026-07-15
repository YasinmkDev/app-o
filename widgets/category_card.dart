import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({Key? key, required this.category, this.color, this.icon}) : super(key: key);
  final Color ? color;
  final Map category ;
  final IconData? icon ;

  Widget _buildCategoryImage(String imageBase64, double width, double height) {
    Uint8List? imgBytes;
    try {
      final cleaned = imageBase64.contains(',') 
          ? imageBase64.split(',').last 
          : imageBase64;
      if (cleaned.isNotEmpty) {
        imgBytes = base64Decode(cleaned);
      }
    } catch (e) {
      // Invalid base64 data, return placeholder
      return _buildPlaceholder(width, height);
    }

    if (imgBytes == null || imgBytes.isEmpty) {
      return _buildPlaceholder(width, height);
    }

    return Image.memory(
      imgBytes,
      width: width,
      height: height,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.low,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(width, height),
    );
  }

  Widget _buildPlaceholder(double width, double height) {
    return Container(
      width: width,
      height: height,
      color: kGreyColor.withValues(alpha: 0.2),
      child: Icon(
        Icons.category,
        color: kGreyColor.withValues(alpha: 0.4),
        size: width * 0.6,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
      color:  kTextColor == kBlackColor?kWhiteColor:kTextColor,
        borderRadius: roundedRadiusBy5,
      ),
      margin: EdgeInsets.only(bottom: 5),
      child: Padding(
        padding: EdgeInsets.symmetric( vertical: kPaddingSmall),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                 category["image"] == null || category["image"].toString().isEmpty? Container(
                    width: 5,
                    height: 40.h,
                    decoration: BoxDecoration(
                      color:color ?? kPrimaryColor
                  ),
                  ):
                 Material(
                   shape: RoundedRectangleBorder(
                     borderRadius: roundedRadiusBy5,
                   ),
                   elevation: 10,
                    child: ClipRRect(
                      borderRadius: roundedRadiusBy5,
                      child: _buildCategoryImage(category["image"].toString(), 50, 50),
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Expanded(
                    child: Text(
                      category["category_name"]??"",
                      style:  TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: color ??kBlackColor
                      ),
                    ),
                  ),

                ],
              ),
            ),
            Icon(color==null ?Icons.keyboard_arrow_up_outlined:Icons.keyboard_arrow_down_rounded,color: kBlackColor,)
          ],
        ),
      ),
    );
  }
}
