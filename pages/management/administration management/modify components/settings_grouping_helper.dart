import 'package:flutter/material.dart';

import '../../../../data/administration_metadata.dart';
import 'package:resturantpos/constants.dart';

class SettingsGroupBucket {
  SettingsGroupBucket({required this.name, required this.order});

  final String name;
  final int order;
  final List<Widget> cards = [];
}

class SettingsGroupingHelper {
  static const double defaultMinTileWidth = 420;
  static const double defaultSpacing = 12;

  static SettingsGroupBucket ensureBucket(
    Map<String, SettingsGroupBucket> buckets,
    String administrationName,
  ) {
    final meta =
        AdministrationMetadata.getAdministrationMetaData(administrationName);
    final groupName =
        meta?.group ?? AdministrationMetadata.defaultGroupName;
    final order = meta?.order ?? AdministrationMetadata.defaultGroupOrder;
    return buckets.putIfAbsent(
      groupName,
      () => SettingsGroupBucket(name: groupName, order: order),
    );
  }

  static List<SettingsGroupBucket> sortedBuckets(
      Map<String, SettingsGroupBucket> buckets) {
    final groups = buckets.values.toList();
    groups.sort((a, b) {
      final byOrder = a.order.compareTo(b.order);
      return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
    });
    return groups;
  }

  static Widget buildGroupedContent({
    required BuildContext context,
    required BoxConstraints constraints,
    required Iterable<SettingsGroupBucket> groups,
    double minTileWidth = defaultMinTileWidth,
    double spacing = defaultSpacing,
  }) {
    final availableWidth = constraints.maxWidth;
    int crossAxisCount = (availableWidth / minTileWidth).floor();
    crossAxisCount = crossAxisCount.clamp(1, 4);
    final horizontalSpacing = spacing;
    final double itemWidth = crossAxisCount == 1
        ? availableWidth
        : (availableWidth - horizontalSpacing * (crossAxisCount - 1)) /
            crossAxisCount;

    final children = <Widget>[];
    for (final group in groups) {
      if (group.cards.isEmpty) continue;
      children.add(
        Padding(
          padding: EdgeInsets.only(top: 8, bottom: 6),
          child: Text(
            group.name,
            style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700) ??
                const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      );
      children.add(
        Wrap(
          spacing: horizontalSpacing,
          runSpacing: horizontalSpacing,
          children: group.cards
              .map(
                (card) => SizedBox(
                  width: itemWidth,
                  child: card,
                ),
              )
              .toList(),
        ),
      );
    }

    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

