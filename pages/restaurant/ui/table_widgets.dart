import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../widgets/components/header_back_button.dart';
// import '../../../global/global_vars.dart';
// import '../../../utils.dart';

/// Single source of truth for dine-in table status labels.
///
/// Maps a table's numeric `reservation_status` (the backend [ReservationStatus]
/// enum) to its localization key so the table card and the status filter
/// dropdown always show the same wording.
String tableStatusKey(int? reservationStatus) {
  switch (reservationStatus) {
    case 1:
      return "waiting_for_order";
    case 2:
      return "waiting_kitchen";
    case 3:
      return "need_cleaning";
    case 4:
      return "payed";
    case 5:
      return "served";
    case 0:
    default:
      return "clean";
  }
}

/// Futuristic empty-table placeholder: glass-style with subtle free (green) / busy (red) tint.
/// Uses app radius and theme-aware border; center icon for a modern look.
class _EmptyTablePlaceholder extends StatelessWidget {
  const _EmptyTablePlaceholder({required this.isFree});

  final bool isFree;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Glass base: dark tinted surface (green for free, red for busy)
    final List<Color> gradientColors = isFree
        ? (isDark
            ? [
                Color(0xFF1E3A1E).withValues(alpha: 0.92),
                Color(0xFF0F2510).withValues(alpha: 0.95),
              ]
            : [
                Color(0xFFE8F5E9).withValues(alpha: 0.98),
                Color(0xFFC8E6C9).withValues(alpha: 0.95),
              ])
        : (isDark
            ? [
                Color(0xFF3A1E1E).withValues(alpha: 0.92),
                Color(0xFF250F0F).withValues(alpha: 0.95),
              ]
            : [
                Color(0xFFFCE4EC).withValues(alpha: 0.98),
                Color(0xFFF8BBD9).withValues(alpha: 0.95),
              ]);

    final Color borderColor = theme.colorScheme.outline.withValues(alpha: 0.4);
    final Color iconColor = isFree
        ? (isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32))
        : (isDark ? const Color(0xFFE57373) : const Color(0xFFC62828));

    return Padding(
      padding: const EdgeInsets.only(top: 2, left: 10, right: 10, bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: appSurfaceRadius,
          border: Border.all(color: borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: kBlackColor.withValues(alpha: isDark ? 0.25 : 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
        ),
        child: Stack(
          children: [
            // Top-edge highlight for depth
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 24,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: appSurfaceRadius.topLeft,
                      topRight: appSurfaceRadius.topRight,
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        kWhiteColor.withValues(alpha: isDark ? 0.08 : 0.35),
                        kTransparentColor,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Center icon: table placeholder
            Center(
              child: Icon(
                Icons.table_restaurant_rounded,
                size: 48,
                color: iconColor.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TableCard extends StatelessWidget {
  const TableCard({
    super.key,
    required this.table,
    required this.detailed,
    required this.onTap,
    this.onLongPress,
    this.showTotalOrder = true,
    this.showTimeBusy = true,
    this.showCustomerName = true,
    this.showWaiterName = true,
    this.showGuestQuantity = true,
  });

  final Map table;
  final bool detailed;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool showTotalOrder;
  final bool showTimeBusy;
  final bool showCustomerName;
  final bool showWaiterName;
  final bool showGuestQuantity;

  String _getTableStatusText(BuildContext context, Map? entry) {
    if (entry == null) {
      // No active entry means the table is clean/empty.
      return Locales.string(context, "clean");
    }
    return Locales.string(
        context, tableStatusKey(entry["reservation_status"]));
  }

  @override
  Widget build(BuildContext context) {
    final entry = table["positionEntry"];
    final employee = entry != null
        ? (entry["employee_Name"] ?? entry["employeeName"] ?? "")
        : "";
    // A table is free only when there is no active positionEntry.
    // All non-null entries (Waiting_for_order=1, Waiting_Kitchen=2,
    // Need_Cleaning=3, Payed=4, Served=5) represent an occupied session.
    final isFree = entry == null;
    final statusText = _getTableStatusText(context, entry);

    // Compute new data for enhanced card
    String? totalOrderAmount;
    String? timeBusyMinutes;
    String? customerName;
    String? waiterName = employee.isNotEmpty ? employee : null;
    String guestQuantity = (table["guestNumber"] ?? table["guest_number"] ?? "0").toString();

    String _computeTableTime() {
      if (isFree || entry == null) {
        return '';
      }
      final String? arrivalRaw = entry["arrival_time"];
      final String? departureRaw = entry["departure_time"];
      try {
        final DateTime start = DateTime.parse(arrivalRaw!);
        final DateTime end = (departureRaw == null || departureRaw.isEmpty)
            ? DateTime.now()
            : DateTime.parse(departureRaw);
        final Duration d = end.difference(start);
        if (d.isNegative) return '';

        // Also compute total minutes for time busy
        timeBusyMinutes = d.inMinutes.toString();

        // Format as "1h", "30m", "1h30m"
        final int hours = d.inHours;
        final int minutes = d.inMinutes.remainder(60);

        if (hours > 0 && minutes > 0) {
          return '${hours}h${minutes}m';
        } else if (hours > 0) {
          return '${hours}h';
        } else if (minutes > 0) {
          return '${minutes}m';
        } else {
          return '0m';
        }
      } catch (_) {
        return '';
      }
    }

    final String tableTime = _computeTableTime();

    // Try to get customer name and total order amount from entry or related data
    if (entry != null) {
      customerName = entry["customer_name"] ?? entry["customerName"];
      final total = entry["total"] ?? entry["total_amount"];
      if (total != null) {
        totalOrderAmount = total.toString();
      }
    }

    // Resolve the card image with a fallback: prefer the state-specific image
    // (free -> image_data, busy -> image_data_busy) but fall back to whichever
    // one is configured so a type with a single image still renders instead of
    // collapsing to the placeholder.
    final pt = table["positionType"];
    String? imageData;
    if (pt is Map) {
      final free = (pt["image_data"] ?? '').toString();
      final busy = (pt["image_data_busy"] ?? '').toString();
      final chosen = isFree ? (free.isNotEmpty ? free : busy)
                            : (busy.isNotEmpty ? busy : free);
      if (chosen.isNotEmpty) imageData = chosen;
    }

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      onDoubleTap: onLongPress,
      onSecondaryTap: onLongPress,
      child: detailed
          ? TableStatusCardClassic(
              table: table as Map<String, dynamic>,
              isFree: isFree,
              tableTime: tableTime,
              employee: employee,
              statusText: statusText,
              customerName: customerName,
              waiterName: waiterName,
              timeBusyMinutes: timeBusyMinutes,
              totalOrderAmount: totalOrderAmount,
              guestQuantity: guestQuantity,
              showTotalOrder: showTotalOrder,
              showTimeBusy: showTimeBusy,
              showCustomerName: showCustomerName,
              showWaiterName: showWaiterName,
              showGuestQuantity: showGuestQuantity,
            )
          : Stack(
              children: [
                Column(
                  children: [
                    // ✅ Attractive table name label with accent bar (off-white)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F3F5), // Clean off-white/light slate
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0), // Subtle light border
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: kBlackColor.withValues(alpha: 0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Text(
                        '${table["number"]}',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textSmallStyle.copyWith(
                          color: const Color(0xFF334155), // Slate-dark text
                          fontSize:
                              MediaQuery.of(context).size.width < 600 ? 12 : 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 0), // Removed gap
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.vertical(
                            bottom: appSurfaceRadius.bottomLeft),
                        child: (imageData != null)
                            ? Container(
                                margin: const EdgeInsets.only(top: 2, left: 6, right: 6, bottom: 6),
                                decoration: BoxDecoration(
                                  // ✅ transparent background so PNG blends in
                                  color: kTransparentColor,
                                  borderRadius: roundedRadiusBy10,
                                  // ✅ subtle shadow for contrast against background
                                  boxShadow: [
                                    BoxShadow(
                                      color: kBlackColor.withValues(alpha: 0.08),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Image.memory(
                                  filterQuality: FilterQuality.low,
                                  gaplessPlayback: true,
                                  base64Decode(imageData),
                                  fit: BoxFit
                                      .contain, // ✅ preserve proportions of PNGs
                                  errorBuilder: (_, __, ___) =>
                                      _EmptyTablePlaceholder(isFree: isFree),
                                ),
                              )
                            : _EmptyTablePlaceholder(isFree: isFree),
                      ),
                    ),
                  ],
                ),
                // Status chip positioned in bottom right
                if (statusText.isNotEmpty)
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: kPaddingSmall, vertical: 4),
                      decoration: BoxDecoration(
                        color: isFree
                            ? kGreenColor
                            : kRedColor,
                        borderRadius: appSurfaceRadius,
                        boxShadow: [
                          BoxShadow(
                            color: kBlackColor.withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        statusText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: kWhiteColor,
                          fontSize:
                              MediaQuery.of(context).size.width < 600 ? 9 : 10,
                          fontWeight: FontWeight.w700,
                          fontFamily: appFontFamily,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class TableStatusCardClassic extends StatelessWidget {
  final Map<String, dynamic> table;
  final Map<String, dynamic>? entry; // e.g. contains totals/employee
  final Map<String, dynamic>? employeeData;
  final bool isFree;
  final String tableTime;
  final String employee;
  final String statusText;
  final VoidCallback? onToggle; // ON/OFF button
  final VoidCallback? onGuestTapped; // Pedidos button
  final String? customerName;
  final String? waiterName;
  final String? timeBusyMinutes;
  final String? totalOrderAmount;
  final String guestQuantity;
  // Visibility parameters
  final bool showTotalOrder;
  final bool showTimeBusy;
  final bool showCustomerName;
  final bool showWaiterName;
  final bool showGuestQuantity;

  const TableStatusCardClassic({
    super.key,
    required this.table,
    required this.isFree,
    required this.tableTime,
    required this.employee,
    required this.statusText,
    this.entry,
    this.employeeData,
    this.onToggle,
    this.onGuestTapped,
    this.customerName,
    this.waiterName,
    this.timeBusyMinutes,
    this.totalOrderAmount,
    required this.guestQuantity,
    this.showTotalOrder = true,
    this.showTimeBusy = true,
    this.showCustomerName = true,
    this.showWaiterName = true,
    this.showGuestQuantity = true,
  });

  @override
  Widget build(BuildContext context) {
    final _Palette p = isFree ? _Palette.free() : _Palette.busy();
    final String tableTimeText =
        isFree ? '' : (tableTime.isEmpty ? '—' : tableTime);
    final bool isSmallScreen = getWidth(context) <= 600;

    return Container(
      decoration: BoxDecoration(
        gradient: p.background,
        borderRadius: appSurfaceRadius,
        boxShadow: const [
          BoxShadow(
              blurRadius: 10, offset: Offset(0, 8), color: Color(0x33000000)),
        ],
        border: Border.all(color: p.borderOuter),
      ),
      child: ClipRRect(
        borderRadius: appSurfaceRadius,
        child: Stack(
          children: [
            // Gloss highlight
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [p.gloss.withValues(alpha: .25), kTransparentColor],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(6, 6, 6, 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HeaderStrip(text: table["number"], palette: p),
                  SizedBox(height: isSmallScreen ? 3 : 4),
                  if (!isFree) ...[
                    // Total Order Amount
                    if (showTotalOrder && totalOrderAmount != null) ...[
                      _LabeledInsetField(
                        label: 'Total',
                        value: totalOrderAmount!,
                      ),
                      SizedBox(height: isSmallScreen ? 3 : 4),
                    ],
                    // Time Busy in Minutes
                    if (showTimeBusy && timeBusyMinutes != null) ...[
                      _LabeledInsetField(
                        label: 'Time',
                        value: '$timeBusyMinutes min',
                      ),
                      SizedBox(height: isSmallScreen ? 3 : 4),
                    ],
                    // Customer Name
                    if (showCustomerName && customerName != null) ...[
                      _LabeledInsetField(
                        label: 'Customer',
                        value: customerName!,
                      ),
                      SizedBox(height: isSmallScreen ? 3 : 4),
                    ],
                    // Waiter Name
                    if (showWaiterName && waiterName != null) ...[
                      _LabeledInsetField(
                        label: 'Waiter',
                        value: waiterName!,
                      ),
                      SizedBox(height: isSmallScreen ? 3 : 4),
                    ],
                    // Guest Quantity
                    if (showGuestQuantity) ...[
                      _LabeledInsetField(
                        label: 'Guests',
                        value: guestQuantity,
                      ),
                      SizedBox(height: isSmallScreen ? 3 : 4),
                    ],
                  ],
                  if (!isSmallScreen)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _OnOffButton(
                          isOn: isFree,
                          palette: p,
                          onPressed: onToggle,
                        ),
                        const SizedBox(height: 6),
                        GuestNumberButton(
                          text: 'Guest',
                          onPressed: onGuestTapped,
                          guestNumber: guestQuantity,
                        ),
                      ],
                    ),
                ],
              ),
            ),
            // Status chip positioned in bottom right
            if (statusText.isNotEmpty)
              Positioned(
                bottom: 4,
                right: 4,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
                  decoration: BoxDecoration(
                    color: isFree
                        ? const Color.fromARGB(255, 133, 150, 49)
                        : const Color(0xFF86001D),
                    borderRadius: appSurfaceRadius,
                    boxShadow: [
                      BoxShadow(
                        color: kBlackColor.withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    statusText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: kWhiteColor,
                      fontSize: isSmallScreen ? 9 : 10,
                      fontWeight: FontWeight.w700,
                      fontFamily: appFontFamily,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// —— Smaller pieces ——

class _HeaderStrip extends StatelessWidget {
  final String text;
  final _Palette palette;
  const _HeaderStrip({required this.text, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: palette.header,
        borderRadius: appSurfaceRadius,
        border: Border.all(color: palette.borderInner),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: kWhiteColor,
          fontSize: getWidth(context) < 600 ? 12 : 18,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _LabeledInsetField extends StatelessWidget {
  final String label;
  final String value;
  const _LabeledInsetField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocaleText(
          label,
          style: TextStyle(
            color: kWhiteColor.withValues(alpha: .95),
            fontSize: getWidth(context) < 600 ? 12 : 16,
            fontWeight: FontWeight.w700,
            letterSpacing: .4,
          ),
        ),
        const SizedBox(height: 4),
        InsetFieldBox(
          value: value,
          baseColor: kBlackColor.withValues(alpha: 0.26),
        ),
      ],
    );
  }
}

class InsetFieldBox extends StatelessWidget {
  const InsetFieldBox({
    super.key,
    required this.value,
    this.height = 28,
    this.radius = 8,
    this.padding = const EdgeInsets.symmetric(horizontal: kPaddingSmall),
    this.textStyle = const TextStyle(
        color: kWhiteColor, fontSize: 12, fontWeight: FontWeight.w700),
    this.baseColor, // pass your tintColor here
  });

  final String value;
  final double height;
  final double radius;
  final EdgeInsets padding;
  final TextStyle textStyle;
  final Color? baseColor; // e.g. deep red or your green tint

  @override
  Widget build(BuildContext context) {
    final r = Radius.circular(5);
    final fill = baseColor ??
        const Color(0xFF941227); // default deep red (screenshot vibe)

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: double.infinity),
      child: SizedBox(
        height: height,
        child: CustomPaint(
          painter: _InnerConcavePainter(
            radius: r,
            base: fill,
            lightColor: kWhiteColor.withValues(alpha: 0.35),
            darkColor: kBlackColor.withValues(alpha: 0.50),
            blur: 8,
            offset: const Offset(2, 2),
          ),
          child: Padding(
            padding: padding,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InnerConcavePainter extends CustomPainter {
  _InnerConcavePainter({
    required this.radius,
    required this.base,
    required this.lightColor,
    required this.darkColor,
    required this.blur,
    required this.offset,
  });

  final Radius radius;
  final Color base;
  final Color lightColor;
  final Color darkColor;
  final double blur;
  final Offset offset;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, radius);

    // Subtle vertical gradient for depth
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_tint(base, 0.07), _tint(base, -0.07)],
      ).createShader(rect);
    canvas.drawRRect(rrect, bgPaint);

    // Inner shadow (bottom-right)
    _drawInnerShadow(
        canvas: canvas,
        rect: rect,
        rrect: rrect,
        color: darkColor,
        blurSigma: blur,
        shift: offset);

    // Inner highlight (top-left)
    _drawInnerShadow(
        canvas: canvas,
        rect: rect,
        rrect: rrect,
        color: lightColor,
        blurSigma: blur * 0.8,
        shift: -offset);

    // Thin inner border
    final border = Paint()
      ..color = kWhiteColor.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(rrect.deflate(0.5), border);
  }

  void _drawInnerShadow({
    required Canvas canvas,
    required Rect rect,
    required RRect rrect,
    required Color color,
    required double blurSigma,
    required Offset shift,
  }) {
    canvas.saveLayer(rect, Paint());
    final shadowPaint = Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma);

    canvas.save();
    canvas.translate(shift.dx, shift.dy);
    canvas.drawRRect(rrect, shadowPaint);
    canvas.restore();

    final cutout = Paint()..blendMode = BlendMode.dstOut;
    canvas.drawRRect(rrect, cutout);
    canvas.restore();
  }

  Color _tint(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }

  @override
  bool shouldRepaint(covariant _InnerConcavePainter old) =>
      old.base != base ||
      old.lightColor != lightColor ||
      old.darkColor != darkColor ||
      old.blur != blur ||
      old.offset != offset ||
      old.radius != radius;
}

class _OnOffButton extends StatelessWidget {
  final bool isOn; // true => ON (green card), false => OFF (red card)
  final _Palette palette;
  final VoidCallback? onPressed;
  const _OnOffButton(
      {required this.isOn, required this.palette, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      width: 72,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: palette.smallBtn,
          borderRadius: appSurfaceRadius,
          border: Border.all(color: palette.borderInner),
          boxShadow: const [
            BoxShadow(
                color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1)),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: appSurfaceRadius,
            onTap: onPressed,
            child: Center(
              child: Text(
                isOn ? 'ON' : 'OFF',
                style: const TextStyle(
                    color: kWhiteColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GuestNumberButton extends StatelessWidget {
  final String text;
  final String guestNumber;
  final VoidCallback? onPressed;
  const GuestNumberButton(
      {required this.text, this.onPressed, required this.guestNumber});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3A3A3A), Color(0xFF111111)],
          ),
          borderRadius: appSurfaceRadius,
          border: Border.all(color: const Color(0x33000000)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1)),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: appSurfaceRadius,
            onTap: onPressed,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Icon(
                  Icons.groups,
                  color: kWhiteColor,
                ),
                LocaleText(
                  text,
                  style: const TextStyle(
                      color: kWhiteColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w800),
                ),
                Text(
                  guestNumber,
                  style: const TextStyle(
                      color: kWhiteColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Palette tuned to look like the screenshot.
class _Palette {
  final LinearGradient background;
  final LinearGradient header;
  final LinearGradient insetField;
  final LinearGradient smallBtn;
  final Color borderOuter;
  final Color borderInner;
  final Color gloss;

  _Palette({
    required this.background,
    required this.header,
    required this.insetField,
    required this.smallBtn,
    required this.borderOuter,
    required this.borderInner,
    required this.gloss,
  });

  factory _Palette.free() {
    // Emerald green card — matches app kGreenColor
    return _Palette(
      background: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF10B981), Color(0xFF059669)],
      ),
      header: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF10B981), Color(0xFF059669)],
      ),
      insetField: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF34D399), Color(0xFF10B981)],
      ),
      smallBtn: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF10B981), Color(0xFF059669)],
      ),
      borderOuter: const Color(0x3310B981),
      borderInner: const Color(0x6610B981),
      gloss: const Color(0xFFFFFFFF),
    );
  }

  factory _Palette.busy() {
    // Red card — matches app kRedColor
    return _Palette(
      background: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
      ),
      header: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
      ),
      insetField: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF87171), Color(0xFFEF4444)],
      ),
      smallBtn: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
      ),
      borderOuter: const Color(0x33EF4444),
      borderInner: const Color(0x66EF4444),
      gloss: const Color(0xFFFFFFFF),
    );
  }
}

// String _formatMoney(num? n) {
//   final value = (n ?? 0).toDouble();
//   final s = value.toStringAsFixed(0);
//   final withCommas = s.replaceAllMapped(RegExp(r"\B(?=(\d{3})+(?!\d))"), (m) => ',');
//   return '\$' + withCommas;
// }

// ————————————————————————————————————————————————————————————————————
// Example usage: replace your Container(...) with this widget.
//
// TableStatusCardClassic(
//   table: table,
//   isFree: isFree,
//   arrival: arrival,
//   departure: departure,
//   entry: entry,
//   employee: employee,
//   onToggle: () { /* toggle handler */ },
//   onPedidos: () { /* open orders */ },
// )

// ————————————————————————————————————————————————————————————————————
// Shared header for the table screens
// ————————————————————————————————————————————————————————————————————

/// The header shared by [SelectTablePage] and [RestaurantTablesPage].
///
/// Both screens previously carried ~150 lines of duplicated, drifting header
/// markup (different search widths, localization, fonts, missing chips). This is
/// now the single source of truth so they stay visually identical. Each screen
/// passes its own controllers, callbacks and zone list; the layout, styling and
/// the zone-tab / Tables-Info-toggle / Free-Busy-chip treatment live here.
class TablesHeader extends StatelessWidget {
  const TablesHeader({
    super.key,
    required this.title,
    required this.searchController,
    required this.onSearchChanged,
    required this.statusValue,
    required this.onStatusChanged,
    required this.zones,
    required this.selectedZoneIndex,
    required this.onZoneTap,
    required this.zoneLabelBuilder,
    this.onToggleDetailView,
    this.detailViewEnabled = false,
    this.freeCount,
    this.busyCount,
    this.searchPlaceholderKey = 'Table number',
    this.zoneFlex = 4,
  });

  /// Screen title key (e.g. "Select Table" / "Tables"); rendered via [LocaleText].
  final String title;

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  /// Status filter dropdown.
  final ReservationStatus statusValue;
  final ValueChanged<ReservationStatus> onStatusChanged;

  /// Zone tabs (the raw zone maps; first entry is usually "All").
  final List zones;
  final int selectedZoneIndex;
  final ValueChanged<int> onZoneTap;
  final String Function(Map zone) zoneLabelBuilder;

  /// "Tables Info" detail toggle. When [onToggleDetailView] is null the toggle
  /// is hidden (e.g. the Summary view).
  final VoidCallback? onToggleDetailView;
  final bool detailViewEnabled;

  /// Optional Free / Busy quick-count chips; shown only when both are non-null.
  final int? freeCount;
  final int? busyCount;

  final String searchPlaceholderKey;

  /// Flex of the zone strip relative to the toggle (mobile uses a smaller value).
  final int zoneFlex;

  @override
  Widget build(BuildContext context) {
    final showChips = freeCount != null && busyCount != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kPaddingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Row 1: back · title · search · status filter ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const HeaderBackButton(),
              sizedBoxWidth10,
              LocaleText(
                title,
                style: textLargeStyle.copyWith(
                    color: kTextColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w700),
              ),
              sizedBoxWidth10,
              Expanded(child: _searchField(context)),
              sizedBoxWidth(5),
              _statusFilter(context),
            ],
          ),
          sizedBoxHeight(10),
          // ── Row 2: zone tabs · Tables Info toggle ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: zoneFlex, child: _zoneStrip(context)),
              if (onToggleDetailView != null) ...[
                const SizedBox(width: 8),
                Expanded(child: _detailToggle(context)),
              ],
            ],
          ),
          // ── Row 3: Free / Busy quick-count chips ──
          if (showChips) ...[
            sizedBoxHeight(10),
            Row(
              children: [
                _SummaryChip(
                  label: "$freeCount ${Locales.string(context, "free")}",
                  color: kGreenColor,
                  icon: Icons.check_circle_outline,
                ),
                const SizedBox(width: 10),
                _SummaryChip(
                  label: "$busyCount ${Locales.string(context, "busy")}",
                  color: kRedColor,
                  icon: Icons.people_outline,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _searchField(BuildContext context) {
    return SizedBox(
      height: 40,
      child: CupertinoTextField(
        controller: searchController,
        onChanged: onSearchChanged,
        prefix: const Padding(
          padding: EdgeInsets.only(left: 8.0),
          child: Icon(Icons.search, color: kGreyColor),
        ),
        decoration: BoxDecoration(
          borderRadius: roundedRadiusBy30,
          color: kBlackColor.withValues(alpha: 0.04),
          border: Border.all(color: kBlackColor.withValues(alpha: 0.06)),
        ),
        placeholderStyle:
            TextStyle(fontSize: 14, color: kGreyColor, fontFamily: appFontFamily),
        placeholder: Locales.string(context, searchPlaceholderKey),
      ),
    );
  }

  Widget _statusFilter(BuildContext context) {
    return Semantics(
      button: true,
      label: Locales.string(context, "status"),
      child: Container(
      width: getWidth(context) / 4,
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: kBlackColor.withValues(alpha: 0.04),
        borderRadius: roundedRadiusBy30,
        border: Border.all(color: kBlackColor.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Icon(Icons.filter_list_outlined,
              color: kBlackColor.withValues(alpha: 0.87), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButton<ReservationStatus>(
              isExpanded: true,
              dropdownColor: kWhiteColor,
              borderRadius: appSurfaceRadius,
              padding: EdgeInsets.zero,
              iconSize: 20,
              iconDisabledColor: kBlackColor,
              iconEnabledColor: kBlackColor,
              underline: const SizedBox(),
              value: statusValue,
              items: ReservationStatus.values
                  .map((value) => DropdownMenuItem(
                        value: value,
                        // Same label mapping the table card uses, so the filter
                        // and the cards always read the same wording.
                        child: LocaleText(
                          value == ReservationStatus.All
                              ? "all"
                              : tableStatusKey(value.value),
                          style: textNormalBlackStyle.copyWith(
                              color: kBlackColor, fontSize: 12),
                        ),
                      ))
                  .toList(),
              onChanged: (v) => onStatusChanged(v!),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _zoneStrip(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        padding: const EdgeInsets.only(left: 16, right: 12),
        scrollDirection: Axis.horizontal,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemCount: zones.length,
        itemBuilder: (context, i) {
          final selected = selectedZoneIndex == i;
          final label = zoneLabelBuilder(zones[i] as Map);
          if (label.isEmpty) return const SizedBox.shrink();

          // A quick-scan icon for the system tabs.
          IconData? icon;
          final lower = label.toLowerCase();
          if (lower == 'all') icon = Icons.grid_view_rounded;
          if (lower == 'summary') icon = Icons.analytics_rounded;

          return InkWell(
            borderRadius: appSurfaceRadius,
            onTap: () => onZoneTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(
                  horizontal: kPaddingMedium, vertical: kPaddingSmall),
              constraints: const BoxConstraints(minWidth: 100),
              decoration: BoxDecoration(
                borderRadius: appSurfaceRadius,
                color: selected ? null : kBlackColor.withValues(alpha: 0.04),
                border: Border.all(
                  width: 1,
                  color: selected
                      ? kPrimaryColor
                      : kBlackColor.withValues(alpha: 0.08),
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: kPrimaryColor.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        )
                      ]
                    : null,
                gradient: selected
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          kPrimaryColor,
                          kPrimaryColor.withValues(alpha: 0.85),
                        ],
                      )
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon,
                        size: 18,
                        color: selected
                            ? kWhiteColor
                            : kBlackColor.withValues(alpha: 0.87)),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textNormalBlackStyle.copyWith(
                        color: selected
                            ? kWhiteColor
                            : kBlackColor.withValues(alpha: 0.87),
                        fontSize: 13.5,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _detailToggle(BuildContext context) {
    final on = detailViewEnabled;
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        borderRadius: appSurfaceRadius,
        onTap: onToggleDetailView,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: appSurfaceRadius,
            color: on
                ? kPrimaryColor
                : (kTextColor == kBlackColor
                    ? const Color(0xFFF3F4F6)
                    : kTextColor.withValues(alpha: 0.10)),
            border: Border.all(
              width: on ? 2 : 1,
              color: on ? kPrimaryColor : kTextColor.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: on
                    ? const Icon(Icons.info_rounded,
                        size: 18, color: kWhiteColor, key: ValueKey('on'))
                    : Icon(Icons.info_outline_rounded,
                        size: 18,
                        color: kTextColor.withValues(alpha: 0.8),
                        key: const ValueKey('off')),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: LocaleText(
                  "tables_info",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: on ? kWhiteColor : kTextColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    fontFamily: appFontFamily,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // tiny ON/OFF status chip
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding:
                    const EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 2),
                decoration: BoxDecoration(
                  color: on
                      ? kWhiteColor.withValues(alpha: .15)
                      : kTransparentColor,
                  borderRadius: appSurfaceRadius,
                  border: Border.all(
                    color: on
                        ? kWhiteColor.withValues(alpha: 0.24)
                        : kTransparentColor,
                    width: 1,
                  ),
                ),
                child: Text(
                  on ? "ON" : "OFF",
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: on ? kWhiteColor : kTextColor.withValues(alpha: 0.6),
                    letterSpacing: 0.5,
                    fontFamily: appFontFamily,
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

/// Small rounded pill showing a count + label (Free / Busy), tinted by [color].
class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.color,
    required this.icon,
  });
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
              fontFamily: appFontFamily,
            ),
          ),
        ],
      ),
    );
  }
}
