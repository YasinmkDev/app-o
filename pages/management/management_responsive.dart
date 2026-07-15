import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';

/// Phone vs larger layouts for management / business-structure pages.
const double kManagementCompactWidth = 600;

bool managementIsCompactLayout(BuildContext context) {
  return MediaQuery.sizeOf(context).width < kManagementCompactWidth;
}

/// Standard AppBar title: smaller on narrow screens so leading + actions fit.
TextStyle managementAppBarTitleStyle(
  BuildContext context, {
  Color? color,
}) {
  final compact = managementIsCompactLayout(context);
  return TextStyle(
    fontSize: compact ? 17 : 24,
    fontWeight: FontWeight.bold,
    color: color,
  );
}

/// Hero / Sliver header titles (mail, resolution, etc.).
double managementHeroTitleFontSize(BuildContext context) {
  return managementIsCompactLayout(context) ? 20 : 28;
}

/// List card primary title (company / branch / mail server names).
double managementCardTitleFontSize(BuildContext context) {
  return managementIsCompactLayout(context) ? 16 : 18;
}

/// Icon + text row that cannot horizontal-overflow (phone / email / etc.).
Widget managementLabeledIconLine({
  required IconData icon,
  required String text,
  Color? iconColor,
  TextStyle? textStyle,
  int maxLines = 3,
}) {
  final grey = kGreyColor.withValues(alpha: 0.6);
  final ic = iconColor ?? grey;
  final style = textStyle ?? TextStyle(fontSize: 14, color: grey);
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: EdgeInsets.only(top: 2),
        child: Icon(icon, size: 14, color: ic),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          text,
          style: style,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          softWrap: true,
        ),
      ),
    ],
  );
}
