import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:intl/intl.dart';

import '../constants.dart';

class ReusableInput extends StatefulWidget {
  const ReusableInput(
      {Key? key,
      this.errorText,
      this.hintText,
      required this.labelText,
      this.keyboardType,
      required this.controller,
      this.eyeVisible,
      this.isLengthControlled = true,
      this.enabled = true,
      this.maxLines,
      this.borderRadius,
      this.textColor,
      this.isCurrency = false,
      this.labelColor,
      this.onTap,
      this.disableBorder = false,
      this.fontSize,
      this.showDeleteIcon,
      this.padding,
      this.onChanged,
      this.labelSize,
      this.maxCharacters,
      this.onSubmitted,
      this.height,
      this.prefixIcon,
      this.suppressKeyboard = false,
      this.focusNode})
      : super(key: key);
  final String? hintText;
  final Color? textColor;
  final String labelText;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextEditingController controller;
  final bool? eyeVisible;
  final bool? isLengthControlled;
  final bool? enabled;
  final bool disableBorder;
  final int? maxLines;
  final int? maxCharacters;
  final double? borderRadius;
  final Color? labelColor;
  final double? fontSize;
  final bool? showDeleteIcon;
  final double? padding;
  final double? labelSize;
  final VoidCallback? onTap;
  final Function(dynamic value)? onChanged;
  final Function(dynamic value)? onSubmitted;
  final bool isCurrency; // NEW

  final double? height;

  final IconData? prefixIcon;

  /// When true, uses [TextInputType.none] so the system soft keyboard does not open
  /// (e.g. custom on-screen keypad handles input).
  final bool suppressKeyboard;

  /// Optional; when set, parent can listen for focus changes (e.g. commit on blur).
  final FocusNode? focusNode;

  @override
  State<ReusableInput> createState() => _ReusableInputState();
}

class _ReusableInputState extends State<ReusableInput> {
  bool visiblePassword = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // auto pick locale for money (US vs Colombia)
    final locale = Localizations.localeOf(context);
    final country = (locale.countryCode ?? '').toUpperCase();
    final moneyLocale = country == 'CO' ? 'es_CO' : 'en_US';

    return TextFormField(
        maxLines: widget.maxLines ?? 1,
        obscureText: !visiblePassword && widget.eyeVisible != null,
        style: TextStyle(
            fontSize: widget.fontSize ?? 16,
            color: widget.textColor ?? kTextColor),

        // modern feel (subtle fill + focus)
        cursorColor: kPrimaryColor,
        decoration: InputDecoration(
          filled: true,
          fillColor: kWhiteColor.withValues(alpha: 0.06),
          // We removed manual padding and borders here to rely strictly on the 
          // global InputDecorationTheme defined in global_data.dart, ensuring 
          // perfect app-wide consistency and scalability.
          hintText: Locales.string(context, widget.hintText ?? ""),
          hintStyle: const TextStyle(color: kGreyColor),

          labelText: widget.labelText.isEmpty
              ? null
              : Locales.string(context, widget.labelText),
          labelStyle: TextStyle(
              color: widget.labelColor ?? kTextColor,
              fontSize: widget.labelSize ?? 16),

          // show $ only when currency mode is ON
          prefixText: widget.isCurrency ? '\$ ' : null,
          prefixStyle: const TextStyle(color: kGreyColor, fontSize: 16),
          prefixIcon: Icon(widget.prefixIcon ?? null),
          suffixIcon: widget.eyeVisible != null
              ? IconButton(
                  onPressed: () =>
                      setState(() => visiblePassword = !visiblePassword),
                  icon: Icon(
                    Icons.remove_red_eye_rounded,
                    color: visiblePassword ? kPrimaryColor : kGreyColor,
                  ),
                )
              : widget.showDeleteIcon == true &&
                      widget.controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.highlight_remove,
                          color: kPrimaryColor),
                      onPressed: () {
                        setState(() {
                          widget.controller.text = "";
                        });
                      },
                    )
                  : null,
        ),

        // >>> ONLY ACTIVE WHEN isCurrency == true
        inputFormatters: widget.isCurrency
            ? [
                CurrencyInputFormatter(
                    localeTag: moneyLocale, symbol: '\$', maxDecimals: 2)
              ]
            : null,

        validator: (v) {
          if (v == '' || v == null) {
            return widget.errorText ?? "";
          }
          return null;
        },

        // force numeric keyboard in currency mode (keeps your original otherwise)
        keyboardType: widget.isCurrency
            ? const TextInputType.numberWithOptions(
                decimal: true, signed: false)
            : widget.suppressKeyboard
                ? TextInputType.none
                : widget.keyboardType,

        controller: widget.controller,
        focusNode: widget.focusNode,
        enabled: widget.enabled!,
        onTap: widget.onTap,
        onChanged: widget.onChanged,
        onFieldSubmitted: widget.onSubmitted,
        textInputAction: TextInputAction.next,
        maxLength: widget.maxCharacters,
      );
  }
}

class NumberInputFormatter extends TextInputFormatter {
  final NumberFormat formatter;

  NumberInputFormatter({required this.formatter});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    try {
      final value = formatter.parse(newValue.text);
      final formattedValue = formatter.format(value);
      return TextEditingValue(
        text: formattedValue,
        selection: TextSelection.collapsed(offset: formattedValue.length),
      );
    } catch (e) {
      return oldValue;
    }
  }
}

class CurrencyInputFormatter extends TextInputFormatter {
  final String localeTag; // 'en_US' or 'es_CO'
  final String symbol; // usually '$'
  final int maxDecimals; // typically 2

  CurrencyInputFormatter({
    required this.localeTag,
    this.symbol = '\$',
    this.maxDecimals = 2,
  });

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldV, TextEditingValue newV) {
    var text = newV.text;

    // If user cleared everything, allow it
    if (text.trim().isEmpty) return newV;

    // Keep digits and separators only
    text = text.replaceAll(RegExp(r'[^0-9\.,]'), '');

    // Determine separators from locale
    final symbols = NumberFormat.decimalPattern(localeTag).symbols;
    final decSep = symbols.DECIMAL_SEP; // '.' (US) or ',' (CO)
    final grpSep = symbols.GROUP_SEP; // ',' (US) or '.' (CO)

    // Normalize to "dot" decimal for parsing:
    // - remove group separators (',' in US, '.' in CO)
    // - convert locale decimal to '.'
    String normalized = text;
    normalized = normalized.replaceAll(grpSep, '');
    if (decSep == ',') {
      // Colombia: "39.102,4" -> remove '.' then replace ',' -> '.'
      normalized = normalized.replaceAll('.', '');
      normalized = normalized.replaceAll(',', '.');
    }

    // keep only first dot as decimal
    final first = normalized.indexOf('.');
    if (first >= 0) {
      final before = normalized.substring(0, first).replaceAll('.', '');
      var after = normalized.substring(first + 1).replaceAll('.', '');
      if (after.length > maxDecimals) {
        after = after.substring(0, maxDecimals);
      }
      normalized = '$before.${after}';
    }

    // parse safely
    final num value = double.tryParse(normalized) ?? 0;

    // compute decimals actually present (to avoid forcing ".00" while typing)
    int decCount = 0;
    final dotPos = normalized.indexOf('.');
    if (dotPos >= 0)
      decCount = (normalized.length - dotPos - 1).clamp(0, maxDecimals);

    // format back per locale (dynamic decimals)
    final fmt = NumberFormat.currency(
        locale: localeTag, symbol: symbol, decimalDigits: decCount);
    final formatted = fmt.format(value);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
