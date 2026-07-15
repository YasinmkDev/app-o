import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants.dart';
import '../global/global_functions.dart';
import '../global/global_vars.dart';

/// Fixed total body height — keeps the payment row compact; image steals space from label via flex.
const double _kPaymentCardBodyHeight = 118;
const int _kPaymentCardImageFlex = 4;
const int _kPaymentCardLabelFlex = 1;
/// Mobile + order-using-cart: image band is 2× the label band.
const int _kPaymentCardImageFlexSquareCart = 2;
const int _kPaymentCardLabelFlexSquareCart = 1;
const double _kPaymentCardMinWidth = 88;

class PaymentTypeCard extends StatelessWidget {
  const PaymentTypeCard({
    super.key,
    required this.name,
    this.img,
    required this.onPressed,
    required this.selected,
  });

  final String name;
  final String? img; // base64
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final orderUsingCart =
        getLocalAdministrationByName(orderUsingCartKey)?["administrationValue"] ==
            "true";
    final squareMobileCart = isMobileView && orderUsingCart;
    final cardWidth = isMobileView ? 110.w : 160.0;
    final bodyHeight =
        squareMobileCart ? cardWidth : _kPaymentCardBodyHeight;
    final imageFlex = squareMobileCart
        ? _kPaymentCardImageFlexSquareCart
        : _kPaymentCardImageFlex;
    final labelFlex = squareMobileCart
        ? _kPaymentCardLabelFlexSquareCart
        : _kPaymentCardLabelFlex;

    final baseColor = selected ? kPrimaryColor : (isDarkMode ? const Color(0xFF1D1F23) : kWhiteColor);
    final border = selected ? Border.all(color: kPrimaryColor, width: 2) : Border.all(color: kGreyColor.withValues(alpha: 0.25));
    final topRadius = BorderRadius.only(
      topLeft: Radius.circular(appButtonRadiusValue),
      topRight: Radius.circular(appButtonRadiusValue),
    );

    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        width: cardWidth,
        constraints: const BoxConstraints(minWidth: _kPaymentCardMinWidth),
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: appButtonRadius,
          border: border,
          boxShadow: [
            if (selected)
              BoxShadow(color: kPrimaryColor.withValues(alpha: 0.3), blurRadius: 10, spreadRadius: 1, offset: Offset(0, 4)),
          ],
        ),
        child: SizedBox(
          height: bodyHeight,
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: imageFlex,
                child: ClipRRect(
                  borderRadius: topRadius,
                  child: img != null && img!.isNotEmpty
                      ? Image.memory(
                          base64Decode(img!),
                          fit: BoxFit.contain,
                          width: double.infinity,
                          alignment: Alignment.center,
                          filterQuality: FilterQuality.medium,
                          gaplessPlayback: true,
                        )
                      : Center(
                          child: Icon(
                            Icons.payment,
                            size: 40,
                            color: selected 
                                ? kWhiteColor.withValues(alpha: 0.8) 
                                : isDarkMode 
                                    ? kWhiteColor.withValues(alpha: 0.3) 
                                    : kGreyColor.withValues(alpha: 0.5),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 2),
              Expanded(
                flex: labelFlex,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3),
                  child: Center(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textNormalBlackStyle.copyWith(
                        fontSize: 12,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                        color: selected ? kWhiteColor : kTextColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
