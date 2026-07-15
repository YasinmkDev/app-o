import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/utils.dart';

/// Compact, premium "open order" tile for the grid view of [CurrentOrders].
///
/// Mirrors the dense order wall used by bars/clubs: each tile shows the order
/// number, type, its first few (non-modifier) lines and the total, colour-coded
/// by status with a soft accent rail. Tapping opens the order directly via
/// [onOpen]. Order lines are read from the embedded `order["lines"]` (the list
/// endpoint returns them with ShowLines=true), so a tile costs no extra call.
class OrderGridTile extends StatelessWidget {
  const OrderGridTile({
    super.key,
    required this.order,
    required this.onOpen,
    this.maxLines = 3,
  });

  final Map order;
  final VoidCallback onOpen;

  /// Maximum number of line rows to render before collapsing into "+N more".
  final int maxLines;

  bool _isModifier(dynamic line) {
    if (line is! Map) return false;
    final v = line["is_modifier"] ?? line["isModifier"];
    return v == true || v == 1 || v == "true";
  }

  /// "DineIn" -> "DINE IN" for a clean, premium type label.
  String _prettyType(String s) {
    if (s.isEmpty) return s;
    final spaced =
        s.replaceAllMapped(RegExp(r'(?<=[a-z])(?=[A-Z])'), (m) => ' ');
    return spaced.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primary = cs.primary;
    final textColor = cs.onSurface;
    final surface = isDark ? cs.surfaceContainerHigh : kWhiteColor;

    final orderNo = (order["order_no"] ?? "").toString();
    final rawStatus = (order["orderStatusName"] ?? "").toString();
    // Backend sometimes returns "Opened = 0" – keep only the name part.
    final status = rawStatus.split('=').first.trim();
    final total = double.tryParse(order["total"]?.toString() ?? "") ?? 0;

    Color statusColor = kGreenColor;
    if (status.contains("OnHold")) {
      statusColor = kOrangeColor;
    } else if (status.contains("Closed")) {
      statusColor = kRedColor;
    } else if (status.contains("Opened")) {
      statusColor = kGreenColor;
    }
    final statusLabel =
        status.replaceAll("Opened", "Open").replaceAll("OnHold", "On Hold");

    String orderType = "";
    final orderTypeId = order["order_type_id"] ?? 0;
    try {
      orderType = OrderType.values
          .elementAt(orderTypeId is int ? orderTypeId : 0)
          .name;
    } catch (_) {}

    final rawLines =
        (order["lines"] is List) ? List.from(order["lines"] as List) : const [];
    final lines = rawLines.where((l) => !_isModifier(l)).toList();
    final shown = lines.take(maxLines).toList();
    final remaining = lines.length - shown.length;

    final radius = BorderRadius.circular(16);

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: radius,
        border: Border.all(
          color: isDark
              ? kWhiteColor.withValues(alpha: 0.06)
              : kBlackColor.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: isDark ? 0.18 : 0.10),
            blurRadius: 16,
            offset: const Offset(0, 8),
            spreadRadius: -6,
          ),
          BoxShadow(
            color: kBlackColor.withValues(alpha: isDark ? 0.32 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: onOpen,
          borderRadius: radius,
          child: ClipRRect(
            borderRadius: radius,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Status accent rail.
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        statusColor,
                        statusColor.withValues(alpha: 0.65),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header: order no + type chip.
                      Padding(
                        padding:
                            const EdgeInsets.fromLTRB(13, 11, 11, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text.rich(
                                TextSpan(children: [
                                  TextSpan(
                                    text: "#",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                      color:
                                          textColor.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  TextSpan(
                                    text: orderNo,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 17,
                                      letterSpacing: 0.2,
                                      color: textColor,
                                    ),
                                  ),
                                ]),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (orderType.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: textColor.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(
                                    color: textColor.withValues(alpha: 0.07),
                                  ),
                                ),
                                child: Text(
                                  _prettyType(orderType),
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    color: textColor.withValues(alpha: 0.6),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: textColor.withValues(alpha: 0.05),
                      ),

                      // Lines (non-modifier) with quantity badges.
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(13, 9, 11, 6),
                          child: ListView(
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              if (shown.isEmpty)
                                Text(
                                  Locales.string(context, 'no_item'),
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: textColor.withValues(alpha: 0.4),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ...shown.map((l) {
                                final name =
                                    (l["product_name"] ?? l["name"] ?? "")
                                        .toString();
                                final qty = l["quantity"] ?? 0;
                                final qtyStr =
                                    (qty is num && qty == qty.toInt())
                                        ? qty.toInt().toString()
                                        : qty.toString();
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 22,
                                        height: 22,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: primary.withValues(
                                              alpha: isDark ? 0.22 : 0.10),
                                          borderRadius:
                                              BorderRadius.circular(7),
                                        ),
                                        child: Text(
                                          qtyStr,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: primary,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures()
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          name.isEmpty ? "—" : name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            height: 1.1,
                                            fontWeight: FontWeight.w600,
                                            color: textColor.withValues(
                                                alpha: 0.88),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              if (remaining > 0)
                                Padding(
                                  padding: const EdgeInsets.only(left: 32),
                                  child: Text(
                                    "+$remaining ${Locales.string(context, 'more')}",
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: primary.withValues(alpha: 0.9),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      // Footer: status dot + label, and the total.
                      Container(
                        padding:
                            const EdgeInsets.fromLTRB(13, 9, 13, 11),
                        decoration: BoxDecoration(
                          color: textColor.withValues(alpha: 0.02),
                          border: Border(
                            top: BorderSide(
                              color: textColor.withValues(alpha: 0.05),
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: statusColor,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        statusColor.withValues(alpha: 0.5),
                                    blurRadius: 5,
                                    spreadRadius: 0.5,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                statusLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                  color: statusColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              Utils.formatCurrency("c", total),
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.2,
                                color: textColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
