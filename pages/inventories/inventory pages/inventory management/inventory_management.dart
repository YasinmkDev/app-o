import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../../constants.dart';
import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import 'adjust_inventory.dart';
import 'update_item_inventory.dart';
import 'package:resturantpos/constants.dart';

class InventoryManagementPage extends StatefulWidget {
  const InventoryManagementPage({Key? key, this.payload}) : super(key: key);
  final String? payload;

  @override
  State<InventoryManagementPage> createState() =>
      _InventoryManagementPageState();
}

class _InventoryManagementPageState extends State<InventoryManagementPage> {
  bool isBulk =
      getLocalAdministrationByName(enableDefaultBulkKey)?["administrationValue"] == "true";

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: kTransparentColor,
      statusBarIconBrightness: Brightness.light,
    ));

    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const LocaleText("in Management"),
        centerTitle: true,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // Bulk toggle
          Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
            ),
            child: SwitchListTile.adaptive(
              value: isBulk,
              onChanged: (value) {
                setState(() {
                  isBulk = value;
                });
              },
              activeColor: kPrimaryColor,
              title: Row(
                children: [
                  Icon(Icons.inventory_2_outlined, color: kPrimaryColor),
                  const SizedBox(width: 8),
                  const LocaleText("bulk"),
                ],
              ),
              subtitle: Text(
                Locales.string(context, "apply_changes_in_bulk_mode"),
                style: TextStyle(color: cs.outline),
              ),
            ),
          ),
          sizedBoxHeight(16),

          // Actions section
          _SectionHeader(label: Locales.string(context, "actions")),

          CustomCard(
            text: Locales.string(context, "Internal Use"),
            color: kGreenColor,
            callBack: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UpdateItemInventoryPage(
                    inventory: selectedInventory!,
                    isBulk: isBulk,
                    entryType: 26,
                  ),
                ),
              );
            },
          ),
          CustomCard(
            text: Locales.string(context, "Throw Out"),
            color: const Color(0xff9575CD),
            callBack: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UpdateItemInventoryPage(
                    inventory: selectedInventory!,
                    isBulk: isBulk,
                    entryType: 22,
                  ),
                ),
              );
            },
          ),
          CustomCard(
            text: Locales.string(context, "Adjust Inventory"),
            color: const Color(0xffEFC84A),
            callBack: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdjustInventoryPage(
                    inventory: selectedInventory!,
                    isBulk: isBulk,
                  ),
                ),
              );
            },
          ),
          CustomCard(
            text: Locales.string(context, "Increase Inventory"),
            color: kBlueColor,
            callBack: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UpdateItemInventoryPage(
                    inventory: selectedInventory!,
                    isBulk: isBulk,
                    entryType: 5,
                  ),
                ),
              );
            },
          ),
          CustomCard(
            text: Locales.string(context, "Decrease Inventory"),
            color: kRedColor,
            callBack: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UpdateItemInventoryPage(
                    inventory: selectedInventory!,
                    isBulk: isBulk,
                    entryType: 6,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(Icons.tune_rounded, color: cs.primary),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class CustomCard extends StatefulWidget {
  final String text;
  final VoidCallback callBack;
  final Color color;
  final double? padding;

  const CustomCard({
    Key? key,
    required this.text,
    required this.callBack,
    required this.color,
    this.padding,
  }) : super(key: key);

  @override
  State<CustomCard> createState() => _CustomCardState();
}

class _CustomCardState extends State<CustomCard> {
  IconData _pickIcon(String label) {
    final l = label.toLowerCase();
    if (l.contains('internal')) return Icons.domain_verification_outlined;
    if (l.contains('throw')) return Icons.delete_outline;
    if (l.contains('adjust')) return Icons.compare_arrows_outlined;
    if (l.contains('increase')) return Icons.trending_up_rounded;
    if (l.contains('decrease')) return Icons.trending_down_rounded;
    return Icons.inventory_2_outlined;
  }

  Color _onColor(Color bg) {
    return bg.computeLuminance() > 0.55 ? kBlackColor.withValues(alpha: 0.87) : kWhiteColor;
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.color;
    final hsl = HSLColor.fromColor(base);
    final start =
        hsl.withLightness((hsl.lightness + 0.10).clamp(0.0, 1.0)).toColor();
    final end =
        hsl.withLightness((hsl.lightness - 0.12).clamp(0.0, 1.0)).toColor();
    final onColor = _onColor(end);

    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Material(
        elevation: 3,
        borderRadius: roundedRadiusBy15,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.callBack,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: roundedRadiusBy15,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [start, end],
              ),
              boxShadow: [
                BoxShadow(
                  color: base.withValues(alpha: .28),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
              border: Border.all(color: kBlackColor.withValues(alpha: .05)),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                  vertical: widget.padding ?? 28, horizontal: kPaddingMedium),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: kBlackColor.withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kWhiteColor.withValues(alpha: .18)),
                    ),
                    child:
                        Icon(_pickIcon(widget.text), color: onColor, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: LocaleText(
                            widget.text,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: onColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                              letterSpacing: .2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.arrow_forward_ios_rounded,
                            size: 18, color: onColor.withValues(alpha: .85)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
