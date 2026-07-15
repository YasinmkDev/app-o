import 'package:flutter/material.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../../constants.dart';

class NumberKeyboardWithButton extends StatelessWidget {
  final TextEditingController textEditingController;

  NumberKeyboardWithButton({required this.textEditingController, required this.onChanged,  this.margin, this.fontSize});
  final VoidCallback  onChanged;
  final double? margin;
  final double ? fontSize;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(margin??0),
      child: Column(
        children: [
          Expanded(child: buildRow([1, 2, 3,])),
          Expanded(child: buildRow([4, 5, 6,])),
          Expanded(child: buildRow([7, 8, 9])),
          Expanded(child: buildRow([-1, 0, -2])),

        ],
      ),
    );
  }

  Widget buildRow(List<int> numbers) {
    return Row(
      children: numbers
          .map((number) => Expanded(
            child: Column(
              children: [
                Expanded(child: buildButton(number)),
              ],
            ),
          ))
          .toList(),
    );
  }

  Widget buildButton(int number) {
    final bool isBack = number == -1;

    // Premium light keys: digits sit on an elevated surface, backspace is a
    // muted neutral, everything tinted with the primary splash on press.
    final Color keyBg = isBack
        ? (isDarkMode
            ? kWhiteColor.withValues(alpha: 0.06)
            : kBlackColor.withValues(alpha: 0.04))
        : (isDarkMode ? const Color(0xFF2D2D2D) : kWhiteColor);
    final Color keyText =
        isDarkMode ? kWhiteColor : kBlackColor.withValues(alpha: 0.85);
    final Color borderColor =
        (isDarkMode ? kWhiteColor : kBlackColor).withValues(alpha: 0.08);

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: keyBg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          splashColor: kPrimaryColor.withValues(alpha: 0.12),
          highlightColor: kPrimaryColor.withValues(alpha: 0.06),
          onLongPress: () {
            if (number == -1) {
              textEditingController.text = "0";
              onChanged();
            }
          },
          onTap: () {
            if (number >= 0) {
              if (textEditingController.text.trim() == "0") {
                textEditingController.text = number.toString();
                onChanged();
              } else {
                textEditingController.text += number.toString();
                onChanged();
              }
            } else if (number == -1) {
              final text = textEditingController.text;
              if (text.isNotEmpty) {
                textEditingController.text =
                    text.substring(0, text.length - 1);
              }
              onChanged();
            } else if (number == -2) {
              if (!textEditingController.text.contains(".")) {
                textEditingController.text = textEditingController.text.isEmpty
                    ? "0."
                    : "${textEditingController.text}.";
                onChanged();
              }
            }
          },
          child: Container(
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: isBack
                ? Icon(Icons.backspace_outlined,
                    size: (fontSize ?? 24.0) - 2,
                    color: keyText.withValues(alpha: 0.7))
                : Text(
                    number >= 0 ? number.toString() : '.',
                    style: TextStyle(
                      fontSize: fontSize ?? 24.0,
                      fontWeight: FontWeight.w700,
                      color: keyText,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}