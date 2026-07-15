import 'dart:convert';
import 'package:resturantpos/constants.dart';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/widgets/components/combo_group_dialog.dart';
import 'package:resturantpos/widgets/custom_button.dart';

import '../../constants.dart';
import '../../controllers/combos/combos_provider.dart';
import '../management/combo management/add_combo.dart';

class ComboPage extends ConsumerWidget {
  final bool? isFromMenu;

  const ComboPage({super.key, this.isFromMenu});

  /// Fewer columns on narrow widths so combo tiles stay large and readable.
  static int _gridCrossAxisCount(double width) {
    if (width >= 1400) return 5;
    if (width >= 1000) return 4;
    if (width >= 640) return 3;
    return 2;
  }

  /// Slightly taller than wide when few columns — more room for combo names.
  static double _gridChildAspectRatio(int crossAxisCount) {
    switch (crossAxisCount) {
      case 2:
        return 0.88;
      case 3:
        return 0.92;
      case 4:
        return 0.96;
      default:
        return 1.0;
    }
  }

  static double _titleFontSize(int crossAxisCount) {
    if (crossAxisCount <= 2) return 18;
    if (crossAxisCount == 3) return 16;
    return 14;
  }

  static Widget _buildComboTile(
    BuildContext context,
    dynamic combo,
    double titleFontSize,
  ) {
    final rawColor = combo['color'];
    final int colorValue = (rawColor is int && rawColor != 0)
        ? rawColor
        : 0xFF2196F3;
    final Color cardColor = Theme.of(context).brightness == Brightness.dark
        ? Color(colorValue).withValues(alpha: 0.35)
        : Color(colorValue);
    final bool useLightText = cardColor.computeLuminance() < 0.5;
    final String? photoBase64 = combo['photo'] is String &&
            (combo['photo'] as String).isNotEmpty
        ? combo['photo'] as String
        : null;
    Uint8List? photoBytes;
    if (photoBase64 != null) {
      try {
        photoBytes = base64Decode(photoBase64);
      } catch (_) {
        photoBytes = null;
      }
    }
    final bool hasPhoto = photoBytes != null && photoBytes.isNotEmpty;
    return InkWell(
      onTap: () {
        showComboGroupDialog(context, combo['id']);
      },
      child: Card(
        color: hasPhoto ? null : cardColor,
        shape: RoundedRectangleBorder(borderRadius: appSurfaceRadius),
        elevation: 3,
        clipBehavior: Clip.antiAlias,
        child: hasPhoto
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(
                    photoBytes,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: kPaddingSmall,
                        vertical: kPaddingSmall,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            kTransparentColor,
                            kBlackColor.withValues(alpha: 0.75),
                          ],
                        ),
                      ),
                      child: Text(
                        combo['name'] ?? '',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                          color: kWhiteColor,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Center(
                child: Padding(
                  padding: EdgeInsets.all(kPaddingSmall),
                  child: Text(
                    combo['name'] ?? '',
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.bold,
                      color: useLightText ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final combosAsync = ref.watch(comboProvider);
    final combosNotifier = ref.read(comboProvider.notifier);
    return Scaffold(
      appBar:( isFromMenu??false)?AppBar(
        title: LocaleText("Combo"),
      ):null,
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 140, maxWidth: 220),
            child: SizedBox(
              height: 56,
              child: CustomButton(
                onTap: () async {
                  await Navigator.push(
                    context,
                    CupertinoPageRoute(builder: (_) => AddComboPage()),
                  );
                  if (context.mounted) combosNotifier.refreshData();
                },
                widget: Center(
                  child: LocaleText(
                    'add_combo',
                    style: textNormalWhiteStyle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Refresh Row
          Padding(
            padding: EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: Locales.string(context,'Search'),
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: appSurfaceRadius),
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark
                          ? kGreyColor.withValues(alpha: 0.8)
                          : kGreyColor.withValues(alpha: 0.1),
                    ),
                    onChanged: combosNotifier.setSearch,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 50,
                  width: 50,
                  child: combosAsync.when(
                    loading: () => Container(
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withValues(alpha: 0.9),
                        borderRadius: appSurfaceRadius,
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(kWhiteColor),
                          ),
                        ),
                      ),
                    ),
                    data: (_) {

                      return CustomButton(
                      padding: 5,
                      onTap: () => combosNotifier.refreshData(),
                      widget: const Center(
                        child: Icon(Icons.refresh, color: kWhiteColor, size: 24),
                      ),
                    );
                    },
                    error: (_, __) => CustomButton(
                      padding: 5,
                      onTap: () => combosNotifier.refreshData(),
                      widget: const Center(
                        child: Icon(Icons.refresh, color: kWhiteColor, size: 24),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: combosAsync.when(
              data: (combos) {
                if (combos.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.auto_awesome_outlined,
                          size: 56,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.35),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          Locales.string(context, 'no_combos'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.55),
                              ),
                        ),
                      ],
                    ),
                  );
                }
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final cross = _gridCrossAxisCount(constraints.maxWidth);
                    final ratio = _gridChildAspectRatio(cross);
                    final titleSize = _titleFontSize(cross);
                    return GridView.builder(
                      padding: EdgeInsets.fromLTRB(12, 4, 12, 88),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cross,
                        childAspectRatio: ratio,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                      ),
                      itemCount: combos.length,
                      itemBuilder: (context, index) {
                        return _buildComboTile(
                          context,
                          combos[index],
                          titleSize,
                        );
                      },
                    );
                  },
                );
              },
              loading: () => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 48,
                      height: 48,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      Locales.string(context, 'refreshing'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              error: (err, _) => Center(child: Text("Error: $err")),
            ),
          )
        ],
      ),
    );
  }
}
