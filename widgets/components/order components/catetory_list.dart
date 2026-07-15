import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:resturantpos/widgets/components/pos_category_card.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../models/category.dart';
import '../../animations/fade_bounce_in_widget.dart';

class CategoryList extends StatefulWidget {
  const CategoryList({
    super.key,
    required this.allCategories,
    required this.categoryScrollController,
    required this.onCategoryTapped,
  });

  final Function(ItemCategory) onCategoryTapped;
  final List<ItemCategory> allCategories;
  final ScrollController categoryScrollController;

  @override
  State<CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends State<CategoryList> {
  List<ItemCategory> get allCategories => widget.allCategories;
  ScrollController get categoryScrollController => widget.categoryScrollController;
  Function(ItemCategory) get onCategoryTapped => widget.onCategoryTapped;

  String? _expandedCategoryId;
  final Map<String, ExpansionTileController> _controllers = {};

  static double _barHeight = 150; // height for TOP/BOTTOM horizontal bar
  static const double _arrowWidth = 40;

  Widget _buildCategoryImage(String imageBase64, double height) {
    Uint8List? imgBytes;
    try {
      final cleaned = imageBase64.contains(',') 
          ? imageBase64.split(',').last 
          : imageBase64;
      if (cleaned.isNotEmpty) {
        imgBytes = base64Decode(cleaned);
      }
    } catch (e) {
      // Invalid base64 data, return placeholder
      return _buildPlaceholder(height);
    }

    if (imgBytes == null || imgBytes.isEmpty) {
      return _buildPlaceholder(height);
    }

    return Image.memory(
      imgBytes,
      height: height,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.low,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(height),
    );
  }

  Widget _buildPlaceholder(double height) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            kGreyColor.withValues(alpha: 0.1),
            kGreyColor.withValues(alpha: 0.2),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.category_rounded,
          color: kGreyColor.withValues(alpha: 0.5),
          size: height * 0.4,
        ),
      ),
    );
  }

  void _scrollLeft() {
    categoryScrollController.animateTo(
      categoryScrollController.offset - 200,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _scrollRight() {
    categoryScrollController.animateTo(
      categoryScrollController.offset + 200,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isCategoryListLocationActive()) {
      return const SizedBox.shrink();
    }
    final location = getLocalAdministrationByName(
        categoryListLocationKey)?["administrationValue"];
    final forceHorizontal =
        getLocalAdministrationByName(showProductsAndCategoriesHorizontalKey)?[
                "administrationValue"] ==
            "true";
    final isLeftOrRightVertical = (location == "LEFT" || location == "RIGHT") &&
        !forceHorizontal;
    final isTopOrBottom = (location == "TOP" || location == "BOTTOM") ||
        forceHorizontal;
    final isLeft = location == "LEFT" && isLeftOrRightVertical;
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        _barHeight = screenHeight * .9;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
            child: Column(
              children: [
                // Title only when location is LEFT (your original behavior)
                if (isLeft)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.grid_view_rounded,
                          size: screenWidth * 0.08,
                          color: isDarkMode ? Colors.white70 : Colors.black54,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: LocaleText(
                            "Categories",
                            style: TextStyle(
                              fontSize: screenWidth * 0.09,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: isDarkMode ? kWhiteColor : kBlackColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                if (allCategories.isNotEmpty)
                  // TOP / BOTTOM: horizontal list needs a bounded height
                  if (isTopOrBottom)
                    Expanded(
                      child: Row(
                        children: [
                          SizedBox(
                            width: _arrowWidth,
                            height: double.infinity,
                            child: IconButton(
                              style: IconButton.styleFrom(
                                backgroundColor: kPrimaryColor.withAlpha(100),
                                shape: RoundedRectangleBorder(
                                  borderRadius: roundedRadiusBy5,
                                ),
                              ),
                              icon: const Icon(Icons.arrow_back_ios),
                              onPressed: _scrollLeft,
                            ),
                          ),
                          Expanded(
                            child: Scrollbar(
                              controller: categoryScrollController,
                              thumbVisibility: true,
                              thickness: 15,
                              child: ListView.builder(
                                controller: categoryScrollController,
                                scrollDirection: Axis.horizontal,
                                itemCount: allCategories.length,
                                itemBuilder: (context, index) {
                                  return SizedBox(
                                    width: screenWidth * 0.12,
                                    child: GestureDetector(
                                      onTap: () => onCategoryTapped(
                                          allCategories[index]),
                                      child: PosCategoryCard(
                                        category: allCategories[index],
                                        horizontal: true,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          SizedBox(
                            width: _arrowWidth,
                            height: double.infinity,
                            child: IconButton(
                              style: IconButton.styleFrom(
                                backgroundColor: kPrimaryColor.withAlpha(100),
                                shape: RoundedRectangleBorder(
                                  borderRadius: roundedRadiusBy5,
                                ),
                              ),
                              icon: const Icon(Icons.arrow_forward_ios),
                              onPressed: _scrollRight,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    // LEFT (vertical) list: give it an Expanded to fill the remaining height safely
                    Expanded(
                      child: SizedBox(
                        width: 200,
                      child: ListView.builder(
                        itemCount: allCategories.length,
                        itemBuilder: (context, index) {
                          return FadeBounceInWidget(
                            duration: 1200,
                            child: Row(
                              children: [
                                Expanded(
                                  child: buildCategoryItem(
                                      category: allCategories[index],
                                      context: context),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  )
                else
                  const SizedBox.shrink(),
              ],
          ),
        );
      },
    );
  }

  List<ItemCategory> _getCategoryChildren(ItemCategory parentCategory) {
    return allCategories
        .where((category) =>
            category.parentCategoryId == parentCategory.categoryId &&
            category.categoryId != parentCategory.categoryId)
        .toList();
  }

  Widget buildCategoryItem(
      {required ItemCategory category,
      Color? textColor,
      Color? backgroundColor,
      required context}) {
    List<ItemCategory> children = _getCategoryChildren(category);
    // Beautiful expansion color that works for both themes
    final expansionColor = isDarkMode
        ? kPrimaryColor.withValues(alpha: 0.6) // Soft blue tint for dark mode
        : kPrimaryColor
            .withValues(alpha: 0.3); // Very subtle blue tint for light mode

    final String catId = category.categoryId ?? category.categoryName ?? "";
    _controllers[catId] ??= ExpansionTileController();
    final controller = _controllers[catId];
    final isExpanded = _expandedCategoryId == catId;

    return Theme(
      data: Theme.of(context).copyWith(
        hoverColor: Colors.transparent,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      child: ExpansionTile(
      controller: controller,
      tilePadding: EdgeInsets.zero,
      expandedAlignment: Alignment.center,
      expandedCrossAxisAlignment: CrossAxisAlignment.center,
      showTrailingIcon: false,
      onExpansionChanged: (value) {
        if (value) {
          onCategoryTapped(category);
          setState(() {
            if (_expandedCategoryId != null && _expandedCategoryId != catId) {
              _controllers[_expandedCategoryId]?.collapse();
            }
            _expandedCategoryId = catId;
          });
        } else {
          setState(() {
            if (_expandedCategoryId == catId) {
              _expandedCategoryId = null;
            }
          });
        }
      },
      childrenPadding: EdgeInsets.only(left: 10),
      collapsedShape: const Border(),
      shape: const Border(),
      collapsedBackgroundColor: kTransparentColor,
      backgroundColor: kTransparentColor, // removed purple background
      iconColor: kPrimaryColor.withValues(alpha: 0.7),
      collapsedIconColor: kPrimaryColor.withValues(alpha: 0.5),
      title: Padding(
        padding: const EdgeInsets.only(bottom: 6.0),
        child: _HoverCategoryTitle(
          isExpanded: isExpanded,
          category: category,
          isDarkMode: isDarkMode,
          buildCategoryImage: _buildCategoryImage,
          buildPlaceholder: _buildPlaceholder,
        ),
      ),
      subtitle: null,
      children: children.isNotEmpty
          ? children
              .map((childCategory) => buildCategoryItem(
                    category: childCategory,
                    textColor: textColor,
                    backgroundColor: backgroundColor,
                    context: context,
                  ))
              .toList()
          : List.empty(),
      // Show nested list if there are children
    ),
    );
  }
}

class _HoverCategoryTitle extends StatefulWidget {
  final bool isExpanded;
  final ItemCategory category;
  final bool isDarkMode;
  final Widget Function(String, double) buildCategoryImage;
  final Widget Function(double) buildPlaceholder;

  const _HoverCategoryTitle({
    required this.isExpanded,
    required this.category,
    required this.isDarkMode,
    required this.buildCategoryImage,
    required this.buildPlaceholder,
  });

  @override
  State<_HoverCategoryTitle> createState() => _HoverCategoryTitleState();
}

class _HoverCategoryTitleState extends State<_HoverCategoryTitle> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.isExpanded 
        ? kPrimaryColor.withValues(alpha: _isHovered ? 0.5 : 1.0)
        : Theme.of(context).colorScheme.outline.withValues(alpha: _isHovered ? 0.05 : 0.1);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: widget.isDarkMode ? Theme.of(context).colorScheme.surfaceContainerHighest : Colors.white,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
            width: widget.isExpanded ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image
            SizedBox(
              height: 90,
              child: (widget.category.image != null && widget.category.image!.isNotEmpty)
                  ? widget.buildCategoryImage(widget.category.image!, 90)
                  : widget.buildPlaceholder(90),
            ),
            // Text area
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              color: widget.isDarkMode 
                  ? Theme.of(context).colorScheme.surfaceContainerHighest 
                  : Colors.white,
              child: Text(
                widget.category.categoryName ?? "",
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: widget.isDarkMode ? Colors.white : Colors.black87,
                  fontSize: getWidth(context) < 700 ? 12 : 14,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

