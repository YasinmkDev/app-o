import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/models/category.dart';
import 'package:resturantpos/pages/management/category%20management/add_category.dart';
import 'package:resturantpos/controllers/items/category_providers.dart';
import 'package:resturantpos/widgets/custom_button.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';

String? _categoryImageStringFromMap(dynamic category) {
  if (category is! Map) return null;
  final m = Map<String, dynamic>.from(category);
  for (final key in ['image', 'Image']) {
    final v = m[key];
    if (v != null && v.toString().trim().isNotEmpty) {
      return v.toString().trim();
    }
  }
  return null;
}

Uint8List? _decodeCategoryImageBase64(String raw) {
  try {
    final cleaned =
        raw.contains(',') ? raw.split(',').last.trim() : raw.trim();
    if (cleaned.isEmpty) return null;
    return base64Decode(cleaned);
  } catch (_) {
    return null;
  }
}

Widget _categoryListThumbnail({
  required BuildContext context,
  required dynamic category,
  double width = 100,
  double height = 80,
}) {
  final raw = _categoryImageStringFromMap(category);
  final bytes = raw != null ? _decodeCategoryImageBase64(raw) : null;
  final radius = appButtonRadius;

  if (bytes != null && bytes.isNotEmpty) {
    return ClipRRect(
      borderRadius: radius,
      child: Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: width,
        height: height,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => _categoryPlaceholder(context, width, height),
      ),
    );
  }

  return _categoryPlaceholder(context, width, height);
}

Widget _categoryPlaceholder(BuildContext context, double width, double height) {
  return Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: kPrimaryColor.withValues(alpha: 0.12),
      borderRadius: appButtonRadius,
    ),
    child: Icon(
      Icons.category_outlined,
      color: kPrimaryColor,
      size: width * 0.4,
    ),
  );
}

class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({Key? key, required this.isSelecting, this.onSelect})
      : super(key: key);
  final Function? onSelect;
  final bool isSelecting;

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final categoriesNotifier = ref.read(categoriesProvider.notifier);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            CupertinoPageRoute(builder: (_) => const AddOrEditCategory()),
          );
          // Always refresh when coming back
          categoriesNotifier.refreshData();
        },
        child: Center(child: Icon(Icons.add, color: kTextColor)),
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
                      hintText: Locales.string(context, 'search'),
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: appButtonRadius,
                      ),
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark
                          ? kGreyColor.withValues(alpha: 0.8)
                          : kGreyColor.withValues(alpha: 0.1),
                    ),
                    onChanged: categoriesNotifier.setSearch,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 50,
                  width: 50,
                  child: Material(
                    color: kPrimaryColor,
                    borderRadius: appButtonRadius,
                    child: InkWell(
                      borderRadius: appButtonRadius,
                      onTap: () async {
                        await categoriesNotifier.refreshData();
                      },
                      child: Center(
                        child: categoriesAsync.when(
                          data: (_) => const Icon(Icons.refresh, color: kWhiteColor, size: 24),
                          loading: () => const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: kWhiteColor, strokeWidth: 2),
                          ),
                          error: (_, __) => const Icon(Icons.refresh, color: kWhiteColor, size: 24),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Categories List
          Expanded(
            child: categoriesAsync.when(
              data: (categories) {
                if (categories.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.category_outlined,
                            size: 64, color: kGreyColor),
                        const SizedBox(height: 16),
                        LocaleText('no_categories'),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: scrollController,
                  padding:
                      EdgeInsets.symmetric(vertical: kPaddingSmall, horizontal: kPaddingSmall),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];

                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? kGreyColor.withValues(alpha: 0.9)
                          : kWhiteColor,
                      shape: RoundedRectangleBorder(
                          borderRadius: appButtonRadius),
                      child: InkWell(
                        onTap: () {
                          if (widget.isSelecting) {
                            widget.onSelect!(category);
                            Navigator.pop(context);
                          } else {
                            Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => AddOrEditCategory(
                                    category: ItemCategory.fromJson(category)),
                              ),
                            ).then((_) {
                              // Refresh after editing
                              categoriesNotifier.refreshData();
                            });
                          }
                        },
                        borderRadius: appButtonRadius,
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
                          child: Row(
                            children: [
                              const SizedBox(width: 8),

                              _categoryListThumbnail(
                                context: context,
                                category: category,
                              ),

                              sizedBoxWidth10,

                              // Category Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: getWidth(context) - 150,
                                      child: Text(
                                        category["category_name"] ?? "",
                                        overflow: TextOverflow.ellipsis,
                                        style: textLargeStyle.copyWith(
                                          color: kTextColor,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    if (category["parent_category_name"] !=
                                        null)
                                      Text(
                                        '${Locales.string(context, 'parent_label')}: ${category["parent_category_name"]}',
                                        style: textSmallStyle.copyWith(
                                          color: kGreyColor.withValues(alpha: 0.6),
                                          fontSize: 12,
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              // Arrow for navigation
                              if (!widget.isSelecting)
                                const Icon(Icons.arrow_forward_ios,
                                    color: kGreyColor, size: 16),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 64, color: kRedColor),
                    const SizedBox(height: 16),
                    Text(
                        '${Locales.string(context, 'error')}: $err',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    CustomButton(
                      onTap: () => categoriesNotifier.refreshData(),
                      widget: LocaleText('retry', style: textNormalWhiteStyle),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
