import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';

class CustomToggleButtons extends StatefulWidget {
  final bool initialValue;
  final ValueChanged<bool> onChanged;
  final double? height;

  const CustomToggleButtons({
    super.key,
    this.initialValue = false,
    required this.onChanged,
    this.height,
  });

  @override
  State<CustomToggleButtons> createState() => _CustomToggleButtonsState();
}

class _CustomToggleButtonsState extends State<CustomToggleButtons> {
  late bool isPartial;

  @override
  void initState() {
    super.initState();
    isPartial = widget.initialValue;
  }

  void toggle(bool value) {
    setState(() {
      isPartial = value;
    });
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height ?? 40,
      padding: EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: kGreyColor.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => toggle(true),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isPartial ? kPrimaryColor : kTransparentColor,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: LocaleText(
                    "Partial Refund",
                    style: TextStyle(
                      color: isPartial ? kWhiteColor : kTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => toggle(false),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: !isPartial ? kPrimaryColor : kTransparentColor,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: LocaleText(
                    "Full Refund",
                    style: TextStyle(
                      color: !isPartial ? kWhiteColor : kTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
