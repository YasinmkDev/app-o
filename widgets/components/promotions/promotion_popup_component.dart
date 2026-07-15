import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/global/global_functions.dart';

import '../../../controllers/promotions/promotions_provider.dart';
import 'package:resturantpos/constants.dart';

Future<void> showPromotionsDialog(
    BuildContext context, {
      required VoidCallback onOk,
      required Function onPromotionTapped,
    }) {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => ProviderScope(
      // use existing scope; remove ProviderScope if you already have one up-tree
      parent: ProviderScope.containerOf(context),
      child: _PromotionsDialog(onOk: onOk, onPromotionTapped: onPromotionTapped,),
    ),
  );
}

class _PromotionsDialog extends ConsumerStatefulWidget {
  const _PromotionsDialog({required this.onOk,required this.onPromotionTapped});
  final VoidCallback onOk;
  final Function onPromotionTapped;

  @override
  ConsumerState<_PromotionsDialog> createState() => _PromotionsDialogState();
}

class _PromotionsDialogState extends ConsumerState<_PromotionsDialog> {
  String? _selectedPromotionId;

  @override
  Widget build(BuildContext context) {
    final promotions = ref.watch(activePromotionsProvider);
    final itemsForSelected = _selectedPromotionId == null
        ? const <Map<String, dynamic>>[]
        : ref.watch(promotionLineItemsProvider(_selectedPromotionId!));

    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: SizedBox(
        width: getWidth(context)/1.3,
        height: getHeight(context)/1.3,
        child: Row(
          children: [
            // LEFT: promotions list
            SizedBox(
              width: 300,
              child: Column(
                children: [
                  sizedBoxHeight(30),
                  Expanded(
                    child: promotions.isEmpty
                        ? Center(
                      child: LocaleText('No active promotions',
                          style: Theme.of(context).textTheme.bodyMedium),
                    )
                        : ListView.separated(
                      padding: EdgeInsets.all(12),
                      itemCount: promotions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final promo = promotions[i];
                        final id = (promo['promotionId'] ?? '').toString();
                        final selected = id == _selectedPromotionId;
                        return InkWell(
                          onTap: () {
                            setState(() => _selectedPromotionId = id);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context)
                                    .dividerColor
                                    .withValues(alpha: .5),
                                width: selected ? 2 : 1,
                              ),
                              color: selected
                                  ? Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: .06)
                                  : null,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${promo['name'] ?? 'Promotion'}',
                                    style: Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: 6),
                                _PromoDateRange(promo: promo),
                                if ((promo['description'] ?? '') != '')
                                  Padding(
                                    padding: EdgeInsets.only(top: 6.0),
                                    child: Text(
                                      promo['description'],
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            Container(width: 1, color: Theme.of(context).dividerColor),

            // RIGHT: grid of line items (no selection, just view)
            Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: LocaleText('dont_miss_our_special_week_deals',
                            style: Theme.of(context).textTheme.titleLarge),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('OK'),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _selectedPromotionId == null
                        ? Center(
                      child: LocaleText('Choose a promotion to see its products',
                          style: Theme.of(context).textTheme.bodyMedium),
                    )
                        : itemsForSelected.isEmpty
                        ? Center(
                      child: LocaleText('No products in this promotion',
                          style: Theme.of(context).textTheme.bodyMedium),
                    )
                        : GridView.builder(
                      padding: EdgeInsets.all(kPaddingMedium),
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 4 / 5,
                      ),
                      itemCount: itemsForSelected.length,
                      itemBuilder: (_, i) {
                        final item = itemsForSelected[i];
                        return InkWell(
                            onTap: (){
                              widget.onPromotionTapped(item);
                            },
                            child: PromotionLineCard(item: item));
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoDateRange extends StatelessWidget {
  const _PromoDateRange({required this.promo});
  final Map<String, dynamic> promo;

  @override
  Widget build(BuildContext context) {
    String fmt(String? s) {
      if (s == null || s.isEmpty) return '—';
      try {
        final d = DateTime.parse(s).toLocal();
        return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      } catch (_) {
        return '—';
      }
    }

    final from = promo['fromDateTime']?.toString();
    final to = (promo['toDate'] ?? promo['toDateTime'])?.toString();

    return Text('${fmt(from)}  →  ${fmt(to)}',
        style: Theme.of(context).textTheme.bodySmall);
  }
}

// ---------------- line card (no selection) ----------------

class PromotionLineCard extends StatelessWidget {
  const PromotionLineCard({super.key, required this.item});

  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final name = (item['name'] ?? '').toString();
    final price = getDisplayPriceForItem(item).toString();
    final minPrice = (item['min_price'] ?? item['cost'] ?? 0).toString(); // adjust if you have specific field
    final bg = _imageFromItem(item);
    final radius = BorderRadius.circular(16);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            color: kBlackColor.withValues(alpha: .08),
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(child: bg ?? Container(color: Theme.of(context).cardColor)),

            // top badges
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Row(
                children: [
                  _chip(context, 'Price: $price', color: kGreenColor),
                  const SizedBox(width: 8),
                  _chip(context, 'Min: $minPrice', color: kRedColor),
                ],
              ),
            ),

            // bottom gradient for readability
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [kBlackColor.withValues(alpha: .55), kTransparentColor],
                  ),
                ),
              ),
            ),

            // name
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: kWhiteColor, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _imageFromItem(Map<String, dynamic> it) {
    final b64 = it['item_image']?.toString();
    if (b64 == null || b64.isEmpty) return null;
    try {
      final bytes = base64Decode(b64);
      return Image.memory(bytes, fit: BoxFit.cover);
    } catch (_) {
      return null;
    }
  }

  Widget _chip(BuildContext context, String text, {required Color color}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: kWhiteColor),
      ),
    );
  }
}
