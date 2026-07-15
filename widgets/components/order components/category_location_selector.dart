import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../services/api_services.dart';

/// User-facing label for category / widget location codes (LEFT, RIGHT, …).
String categoryLocationOptionLabel(BuildContext context, String code) {
  final u = code.toUpperCase();
  switch (u) {
    case 'LEFT':
      return Locales.string(context, 'category_location_left');
    case 'RIGHT':
      return Locales.string(context, 'category_location_right');
    case 'TOP':
      return Locales.string(context, 'category_location_top');
    case 'BOTTOM':
      return Locales.string(context, 'category_location_bottom');
    case 'NON':
    case 'NONE':
      return Locales.string(context, 'category_location_none');
    default:
      return code;
  }
}

class WidgetLocationSelector extends StatefulWidget {
  const WidgetLocationSelector({super.key, this.administration, required this.options, required this.text});
  final Map?administration;
  final String text;
  final List<String> options;
  @override
  State<WidgetLocationSelector> createState() => _WidgetLocationSelectorState();
}

class _WidgetLocationSelectorState extends State<WidgetLocationSelector> {
  String selected = '';

  @override
  void initState() {
    super.initState();
    _syncSelectedFromAdmin();
  }

  @override
  void didUpdateWidget(WidgetLocationSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.administration?["administrationValue"] !=
        widget.administration?["administrationValue"]) {
      setState(_syncSelectedFromAdmin);
    }
  }

  void _syncSelectedFromAdmin() {
    final raw = widget.administration?["administrationValue"]?.toString() ?? 'NON';
    selected = raw.toUpperCase();
    if (selected == 'NONE') selected = 'NON';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
      elevation: 10,
      child: Padding(
        padding: EdgeInsets.all(kPaddingSmall),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                LocaleText(widget.text, style: textNormalStyle),
              ],
            ),
            sizedBoxHeight(5),
            Wrap(
              spacing: 12,
              children: widget.options.map((code) {
                final normalized = code.toUpperCase();
                final isSelected = selected == normalized;
                return ElevatedButton(
                  onPressed: () async {
                    setState(() => selected = normalized);
                    widget.administration?["administrationValue"] = normalized;
                    await updateAdministration(
                        widget.administration!, signedUser?.employeeId ?? nullId);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isSelected ? kBlueColor : kGreyColor.withValues(alpha: 0.3),
                    foregroundColor: isSelected ? kWhiteColor : kBlackColor,
                  ),
                  child: Text(categoryLocationOptionLabel(context, normalized)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}