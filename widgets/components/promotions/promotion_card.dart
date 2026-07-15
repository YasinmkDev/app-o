// promotion_line_card.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../../global/global_functions.dart';
import 'package:resturantpos/constants.dart';

class PromotionLineCard extends StatelessWidget {
  const PromotionLineCard({
    super.key,
    required this.item,
    required this.selected,
  });

  final Map<String, dynamic> item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final name = (item['name'] ?? '').toString();
    final price = getDisplayPriceForItem(item).toString();
    final minPrice =
    (item['min_price'] ?? item['cost'] ?? 0).toString(); // adjust if needed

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
            // background
            Positioned.fill(
              child: bg ?? Container(color: Theme.of(context).cardColor),
            ),

            // top price chips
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

            // gradient bottom for text readability
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [
                      kBlackColor.withValues(alpha: .55),
                      kTransparentColor,
                    ],
                  ),
                ),
              ),
            ),

            // bottom name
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

            // selection outline
            if (selected)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 3,
                      ),
                    ),
                  ),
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
      Uint8List bytes = base64Decode(b64);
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
        style:
        Theme.of(context).textTheme.labelLarge?.copyWith(color: kWhiteColor),
      ),
    );
  }
}
