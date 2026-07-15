import 'dart:convert';
import 'package:resturantpos/constants.dart';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';
import '../models/category.dart';
import '../../widgets/components/order components/drag_payloads.dart';
import '../../widgets/components/order components/drag_drop_widgets.dart';

List selectedItems = [];

/// Order-flow product picker: categories, responsive grid, optional drag-and-drop,
/// [selQuantity], and [onSelect] `(item, {fromDrag})`.
///
/// For **inventory / combos / modifiers**, use `ChooseProducts`
/// (`lib/pages/catalogs/choose_products.dart` — simple list + callback).
class SelectProduct extends StatefulWidget {
  final void Function(Map item, {bool fromDrag}) onSelect;
  final double selQuantity;
  const SelectProduct({
    Key? key,
    required this.onSelect,
    required this.selQuantity,
  }) : super(key: key);

  @override
  State<SelectProduct> createState() => _SelectProductState();
}

class _SelectProductState extends State<SelectProduct> {
  List posItems = [];
  List allItems = [];
  List filteredItems = [];
  String? selectedCategoryId;
  final scrollController = ScrollController();
  final categoryScrollController = ScrollController();
  final txtSearch = TextEditingController();
  List<ItemCategory> allCategories = [];
  List<ItemCategory> parentCategories = [];
  bool showCategories = false;
  bool _initialShowCategoriesFromScreen = false;
  bool _isDragging = false;

  bool get _isDragDropEnabled =>
      getLocalAdministrationByName(dragAndDropProductKey)?["administrationValue"] == "true";
  bool get _animationsEnabled =>
      getLocalAdministrationByName(enableAnimationsKey)?["administrationValue"] == "true";

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchCategories();
    fetchItems();
    // scrollController.addListener(scrollListener);
    // categoryScrollController.addListener(categoryScrollListener);
  }

  Future<void> fetchItems() async {
    List newItems = items;
    posItems.clear();
    allItems.clear();
    posItems.addAll(newItems);
    allItems.addAll(newItems);
    setState(() {});
  }

  Widget _buildCategoryImage(String imageBase64, double width, double height) {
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
      return _buildCategoryPlaceholder(width, height);
    }

    if (imgBytes == null || imgBytes.isEmpty) {
      return _buildCategoryPlaceholder(width, height);
    }

    return Image.memory(
      imgBytes,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildCategoryPlaceholder(width, height),
    );
  }

  Widget _buildCategoryPlaceholder(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: kPrimaryColor.withValues(alpha: 0.1),
        borderRadius: appSurfaceRadius,
      ),
      child: Icon(
        Icons.category,
        color: kPrimaryColor,
        size: width * 0.5,
      ),
    );
  }

  void fetchCategories() async {
    for (var category in categories) {
      ItemCategory itemCategory = ItemCategory.fromJson(category);
      allCategories.add(itemCategory);
      if (itemCategory.parentCategoryId == itemCategory.categoryId ||
          itemCategory.parentCategoryId ==
              "00000000-0000-0000-0000-000000000000") {
        parentCategories.add(itemCategory);
      }
    }
    // for(var parentCategory in allCategories){
    //   for(var category in categories){
    //   if(parentCategory.categoryId == category["parent_category_id"]){
    //     parentCategory.childCategories!.add(ItemCategory.fromJson(category));
    //   }
    // }
    //   print(parentCategory.toJsonTest().toString());
    //   print("is the parent category");
    //
    // }
    // parentCategories.addAll(categories);
    setState(() {});
    fetchItems();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = getWidth(context);
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;

    // Default showCategories to true when screen is wider than 600 (one-time)
    if (!_initialShowCategoriesFromScreen) {
      _initialShowCategoriesFromScreen = true;
      if (screenWidth > 600) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => showCategories = true);
        });
      }
    }

    // Responsive grid columns
    final crossAxisCount = isMobile
        ? 2
        : isTablet
            ? 4
            : 6;
    final categoryWidth = isMobile
        ? 0.0
        : isTablet
            ? 200.0
            : 250.0;

    return Scaffold(
      backgroundColor: isDarkMode ? kGreyColor.withValues(alpha: 0.9) : kGreyColor.withValues(alpha: 0.1),
      appBar: _buildAppBar(context, isMobile),
      persistentFooterButtons: (isMobile && _isDragDropEnabled)
          ? [_buildSelectProductDropTarget(context, isCompact: true)]
          : null,
      body: Row(
        children: [
          // Category Sidebar (when drag enabled: full zone is drop target with shade overlay)
          if (showCategories && !isMobile)
            Container(
              width: categoryWidth,
              decoration: BoxDecoration(
                color: isDarkMode ? kGreyColor.withValues(alpha: 0.85) : kWhiteColor,
                border: Border(
                  right: BorderSide(
                    color: kGreyColor.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
              ),
              child: _isDragDropEnabled
                  ? _buildCategorySidebarAsDropZone(context)
                  : _buildCategorySidebarContent(context),
            ),
          // Main Content
          Expanded(
            child: Stack(
              children: [
                Column(
                  children: [
                    // When categories are hidden on large screen, show drop target at top so it's always visible
                    if (_isDragDropEnabled && !isMobile && !showCategories)
                      _buildSelectProductDropTarget(context, isCompact: true),
                    // Search Bar
                    _buildSearchBar(context, isMobile),
                    // Category Toggle Button (Mobile)
                    if (isMobile) _buildCategoryToggleButton(context),
                    // Products Grid
                    Expanded(
                      child: _buildProductsGrid(
                        context,
                        crossAxisCount,
                        isMobile,
                      ),
                    ),
                  ],
                ),
                // Mobile Category Drawer
                if (isMobile && showCategories)
                  _buildMobileCategoryDrawer(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, bool isMobile) {
    final cs = Theme.of(context).colorScheme;
    return AppBar(
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: cs.onSurface),
        onPressed: () => Navigator.pop(context),
      ),
      title: LocaleText(
        "Products",
        style: TextStyle(
          color: cs.onSurface,
          fontSize: isMobile ? 20 : 24,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
      actions: [
        if (!isMobile)
          Row(
            children: [
              LocaleText("categories",style: textNormalStyle,),

              IconButton(
                icon: Icon(
                  showCategories ? Icons.view_list : Icons.view_module,
                  color: cs.onSurface,
                ),
                onPressed: () {
                  setState(() {
                    showCategories = !showCategories;
                  });
                },
                tooltip: 'Toggle Categories',
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: isDarkMode ? kGreyColor.withValues(alpha: 0.85) : kWhiteColor,
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: txtSearch,
        onChanged: (String v) {
          filteredItems = posItems
              .where((item) =>
                  item["name"]
                      .toString()
                      .toLowerCase()
                      .contains(v.toLowerCase()) ||
                  item["barcode"]
                      .toString()
                      .toLowerCase()
                      .contains(v.toLowerCase()))
              .toList();
          setState(() {});
          if (txtSearch.text.isEmpty) {
            filteredItems.clear();
          }
        },
        decoration: InputDecoration(
          hintText: Locales.string(context, 'Name Or Barcode'),
          hintStyle: TextStyle(color: kGreyColor.withValues(alpha: 0.5)),
          prefixIcon: Icon(Icons.search, color: kGreyColor.withValues(alpha: 0.6)),
          suffixIcon: txtSearch.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: kGreyColor.withValues(alpha: 0.6)),
                  onPressed: () {
                    txtSearch.clear();
                    filteredItems.clear();
                    setState(() {});
                  },
                )
              : null,
          filled: true,
          fillColor: isDarkMode ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.1),
          border: OutlineInputBorder(
            borderRadius: appSurfaceRadius,
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: kPaddingMedium,
            vertical: isMobile ? 12 : 16,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryToggleButton(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: () {
            setState(() {
              showCategories = !showCategories;
            });
          },
          borderRadius: appSurfaceRadius,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 12),
            decoration: BoxDecoration(
              color: showCategories
                  ? kPrimaryColor.withValues(alpha: 0.1)
                  : isDarkMode
                      ? Theme.of(context).colorScheme.surfaceContainer
                      : Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: appSurfaceRadius,
              border: Border.all(
                color: showCategories
                    ? kPrimaryColor
                    : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    LocaleText(
                      "category",
                      style: TextStyle(
                        color: showCategories ? kPrimaryColor : Theme.of(context).colorScheme.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4),
                    LocaleText(
                      "categories",
                      style: TextStyle(
                        color: showCategories ? kPrimaryColor : Theme.of(context).colorScheme.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Icon(
                  showCategories
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: showCategories ? kPrimaryColor : kTextColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileCategoryDrawer(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () {
          setState(() {
            showCategories = false;
          });
        },
        child: Container(
          color: kBlackColor.withValues(alpha: 0.5),
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: EdgeInsets.only(top: 60),
              height: getHeight(context) * 0.6,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDarkMode ? kGreyColor.withValues(alpha: 0.85) : kWhiteColor,
                borderRadius: BorderRadius.vertical(
                  top: appSurfaceRadius.topLeft,
                ),
                boxShadow: [
                  BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Handle bar
                  Container(
                    margin: EdgeInsets.only(top: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: kGreyColor.withValues(alpha: 0.4),
                      borderRadius: appSurfaceRadius,
                    ),
                  ),
                  // Header
                  Padding(
                    padding: EdgeInsets.all(kPaddingMedium),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            LocaleText(
                              "category",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: kTextColor,
                              ),
                            ),
                            SizedBox(width: 4),
                            LocaleText(
                              "categories",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: kTextColor,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () {
                            setState(() {
                              showCategories = false;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  // Categories List
                  Expanded(
                    child: allCategories.isEmpty
                        ? Center(
                            child: LocaleText(
                              "no_categories",
                              style: TextStyle(color: kGreyColor),
                            ),
                          )
                        : ListView.builder(
                            controller: categoryScrollController,
                            padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                            itemCount:
                                parentCategories.length + 1, // +1 for "All"
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return _buildAllCategoryItem(context);
                              }
                              return _buildModernCategoryItem(
                                context,
                                parentCategories[index - 1],
                              );
                            },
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

  /// Category list + header only (no drag wrapper).
  Widget _buildCategorySidebarContent(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(kPaddingMedium),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: kGreyColor.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.category, color: kPrimaryColor, size: 20),
              SizedBox(width: 4),
              LocaleText(
                "categories",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kTextColor,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: allCategories.isEmpty
              ? Center(
                  child: LocaleText(
                    "no_categories",
                    style: TextStyle(color: kGreyColor),
                  ),
                )
              : ListView.builder(
                  controller: categoryScrollController,
                  padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
                  itemCount: parentCategories.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) return _buildAllCategoryItem(context);
                    return _buildModernCategoryItem(
                      context,
                      parentCategories[index - 1],
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// Full category zone as DragTarget: when dragging, show green/primary shade over entire zone (like new order).
  Widget _buildCategorySidebarAsDropZone(BuildContext context) {
    return DragTarget<DragPayload>(
      onWillAcceptWithDetails: (details) => details.data is DragPayloadProduct,
      onAcceptWithDetails: (details) {
        if (details.data is DragPayloadProduct) {
          final product = (details.data as DragPayloadProduct).product;
          widget.onSelect(Map<String, dynamic>.from(product), fromDrag: true);
          if (_animationsEnabled) HapticFeedback.mediumImpact();
          if (mounted) Navigator.pop(context);
        }
      },
      builder: (BuildContext context, List<DragPayload?> candidateData, List<dynamic> rejectedData) {
        // Show shade immediately when dragging starts; show hint when hovered over this zone.
        final isHovered = candidateData.any((d) => d != null && d is DragPayloadProduct);
        final showShade = _isDragging;
        final showHint = isHovered;
        final duration = _animationsEnabled
            ? const Duration(milliseconds: 300)
            : Duration.zero;
        return Stack(
          children: [
            // Category content (header + list)
            Positioned.fill(child: _buildCategorySidebarContent(context)),
            // Shade overlay when dragging over category zone (like new order)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: showShade ? 1.0 : 0.0,
                  duration: duration,
                  curve: Curves.easeInOut,
                  child: Container(
                    color: kPrimaryColor.withValues(alpha: 0.15),
                  ),
                ),
              ),
            ),
            // Center hint (animated) - only when hovered to keep UI clean.
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: showHint ? 1.0 : 0.0,
                  duration: duration,
                  curve: Curves.easeInOut,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_shopping_cart,
                          color: kPrimaryColor,
                          size: 48,
                        ),
                        SizedBox(height: 12),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
                          child: Text(
                            Locales.string(context, "drop_item_here_to_add"),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: kPrimaryColor,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSelectProductDropTarget(BuildContext context, {required bool isCompact}) {
    return DragTarget<DragPayload>(
      onWillAcceptWithDetails: (details) => details.data is DragPayloadProduct,
      onAcceptWithDetails: (details) {
        if (details.data is DragPayloadProduct) {
          final product = (details.data as DragPayloadProduct).product;
          widget.onSelect(Map<String, dynamic>.from(product), fromDrag: true);
          if (_animationsEnabled) {
            HapticFeedback.mediumImpact();
          }
          if (mounted) Navigator.pop(context);
        }
      },
      builder: (BuildContext context, List<DragPayload?> candidateData, List<dynamic> rejectedData) {
        final isHovered = candidateData.any((d) => d != null && d is DragPayloadProduct);
        final isHighlighted = _isDragging || isHovered;
        final duration = _animationsEnabled
            ? const Duration(milliseconds: 200)
            : Duration.zero;
        return AnimatedContainer(
          duration: duration,
          curve: Curves.easeInOut,
          margin: isCompact ? EdgeInsets.zero : EdgeInsets.all(12),
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 16 : 12,
            vertical: isCompact ? 12 : 14,
          ),
          decoration: BoxDecoration(
            color: isHighlighted
                ? kPrimaryColor.withValues(alpha: 0.2)
                : kPrimaryColor.withValues(alpha: 0.08),
            borderRadius: appSurfaceRadius,
            border: Border.all(
              color: isHighlighted ? kPrimaryColor : kPrimaryColor.withValues(alpha: 0.4),
              width: isHighlighted ? 2 : 1,
            ),
            boxShadow: isHighlighted
                ? [
                    BoxShadow(
                      color: kPrimaryColor.withValues(alpha: 0.25),
                      blurRadius: 12,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: isCompact
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Icon(
                      Icons.add_shopping_cart,
                      color: kPrimaryColor,
                      size: 22,
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        Locales.string(context, "drop_item_here_to_add"),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: kPrimaryColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_shopping_cart,
                      color: kPrimaryColor,
                      size: 28,
                    ),
                    SizedBox(height: 6),
                    Text(
                      Locales.string(context, "drop_item_here_to_add"),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kPrimaryColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildAllCategoryItem(BuildContext context) {
    final isSelected = selectedCategoryId == null;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: () {
            setState(() {
              selectedCategoryId = null;
              posItems = List.from(allItems);
            });
          },
          borderRadius: appSurfaceRadius,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? kPrimaryColor.withValues(alpha: 0.15)
                  : kTransparentColor,
              borderRadius: appSurfaceRadius,
              border: Border.all(
                color: isSelected ? kPrimaryColor : kTransparentColor,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withValues(alpha: 0.1),
                    borderRadius: appSurfaceRadius,
                  ),
                  child: Icon(
                    Icons.grid_view,
                    color: kPrimaryColor,
                    size: 20,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: LocaleText(
                    "all",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? kPrimaryColor : kTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernCategoryItem(BuildContext context, ItemCategory category) {
    final isSelected = selectedCategoryId == category.categoryId;
    final children = getCategoryChildren(category);
    final hasChildren = children.isNotEmpty;

    if (hasChildren) {
      // Use ExpansionTile for categories with children
      return Container(
        margin: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
          onExpansionChanged: (value) {
            if (value) {
              setState(() {
                selectedCategoryId = category.categoryId;
                filterItems(category.categoryId!);
              });
            }
          },
          childrenPadding: EdgeInsets.only(left: 20),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: appSurfaceRadius,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: appSurfaceRadius,
          ),
          collapsedBackgroundColor:
              isSelected ? kPrimaryColor.withValues(alpha: 0.15) : kTransparentColor,
          backgroundColor:
              isSelected ? kPrimaryColor.withValues(alpha: 0.15) : kTransparentColor,
          collapsedIconColor: isSelected ? kPrimaryColor : kGreyColor,
          iconColor: isSelected ? kPrimaryColor : kGreyColor,
          title: Row(
            children: [
              if (category.image != null && category.image!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: appSurfaceRadius,
                  child: _buildCategoryImage(category.image!, 40, 40),
                ),
                SizedBox(width: 12),
              ] else ...[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withValues(alpha: 0.1),
                    borderRadius: appSurfaceRadius,
                  ),
                  child: Icon(
                    Icons.category,
                    color: kPrimaryColor,
                    size: 20,
                  ),
                ),
                SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  category.categoryName ?? "",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? kPrimaryColor : kTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          children: children
              .map((childCategory) => _buildModernCategoryItem(
                    context,
                    childCategory,
                  ))
              .toList(),
        ),
      );
    } else {
      // Regular item for categories without children
      return Container(
        margin: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
        child: Material(
          color: kTransparentColor,
          child: InkWell(
            onTap: () {
              setState(() {
                selectedCategoryId = category.categoryId;
                filterItems(category.categoryId!);
              });
            },
            borderRadius: appSurfaceRadius,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? kPrimaryColor.withValues(alpha: 0.15)
                    : kTransparentColor,
                borderRadius: appSurfaceRadius,
                border: Border.all(
                  color: isSelected ? kPrimaryColor : kTransparentColor,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  if (category.image != null && category.image!.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: appSurfaceRadius,
                      child: _buildCategoryImage(category.image!, 40, 40),
                    ),
                    SizedBox(width: 12),
                  ] else ...[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withValues(alpha: 0.1),
                        borderRadius: appSurfaceRadius,
                      ),
                      child: Icon(
                        Icons.category,
                        color: kPrimaryColor,
                        size: 20,
                      ),
                    ),
                    SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      category.categoryName ?? "",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? kPrimaryColor : kTextColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildProductsGrid(
      BuildContext context, int crossAxisCount, bool isMobile) {
    final itemsToShow = txtSearch.text.isNotEmpty ? filteredItems : posItems;

    if (itemsToShow.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: kGreyColor.withValues(alpha: 0.4),
            ),
            SizedBox(height: 16),
            LocaleText(
              "no_products_found",
              style: TextStyle(
                fontSize: 18,
                color: kGreyColor.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.all(isMobile ? 8 : 12),
      controller: scrollController,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: isMobile ? 8 : 12,
        mainAxisSpacing: isMobile ? 8 : 12,
        childAspectRatio: isMobile ? 0.75 : 0.8,
      ),
      itemCount: itemsToShow.length,
      itemBuilder: (context, index) {
        final item = itemsToShow[index];
        final card = _ModernProductCard(
          item: item,
          selQuantity: widget.selQuantity,
          onTap: () {
            _handleProductTap(item, index);
          },
          isSelected: false,
        );
        if (!_isDragDropEnabled) return card;
        final payload = DragPayloadProduct(
          productId: extractProductId(item),
          product: item,
        );
        Uint8List? imgBytes;
        try {
          if (item["item_image"] != null && item["item_image"].toString().isNotEmpty) {
            final cleaned = item["item_image"].toString().contains(',')
                ? item["item_image"].toString().split(',').last
                : item["item_image"].toString();
            imgBytes = base64Decode(cleaned);
          }
        } catch (_) {}
        final name = item["name"]?.toString() ?? "";
        return Draggable<DragPayload>(
          data: payload,
          onDragStarted: () {
            setState(() => _isDragging = true);
            if (_animationsEnabled) HapticFeedback.lightImpact();
          },
          onDragEnd: (_) {
            setState(() => _isDragging = false);
          },
          onDragCompleted: () {
            setState(() => _isDragging = false);
          },
          feedback: DragFeedbackContainer(
            child: Container(
              width: 200,
              height: 100,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (imgBytes != null && imgBytes.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        imgBytes,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                  if (imgBytes != null && imgBytes.isNotEmpty) SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: kTextBlackColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          childWhenDragging: DragGhost(
            borderRadius: appSurfaceRadius,
            child: card,
          ),
          child: card,
        );
      },
    );
  }


  void _handleProductTap(Map item, int index) {
    // When drag-and-drop is enabled, do not add on tap; user must drag to the drop zone
    if (_isDragDropEnabled) {
      if (mounted) {
        showErrorSnackBar(context, Locales.string(context, 'drag_and_drop_enabled_message'));
      }
      return;
    }
    widget.onSelect(item);
    Navigator.pop(context);
  }


  @override
  void dispose() {
    scrollController.dispose();
    categoryScrollController.dispose();
    txtSearch.dispose();
    super.dispose();
  }


  void filterItems(String categoryId) {
    posItems = allItems
        .where((item) =>
            item["menu_category_id"] == categoryId ||
            item["menuCategoryId"] == categoryId)
        .toList();
    setState(() {});
  }

  List<ItemCategory> getCategoryChildren(ItemCategory parentCategory) {
    return allCategories
        .where((category) =>
            category.parentCategoryId == parentCategory.categoryId &&
            category.categoryId != parentCategory.categoryId)
        .toList();
  }
}

// Modern Product Card Widget
class _ModernProductCard extends StatelessWidget {
  final Map item;
  final double selQuantity;
  final VoidCallback onTap;
  final bool isSelected;

  const _ModernProductCard({
    required this.item,
    required this.selQuantity,
    required this.onTap,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = getWidth(context) < 600;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isDarkMode ? kGreyColor.withValues(alpha: 0.85) : kWhiteColor,
          borderRadius: appSurfaceRadius,
          border: Border.all(
            color: isSelected ? kPrimaryColor : kGreyColor.withValues(alpha: 0.2),
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? kPrimaryColor.withValues(alpha: 0.3)
                  : kBlackColor.withValues(alpha: 0.08),
              blurRadius: isSelected ? 12 : 8,
              offset: Offset(0, isSelected ? 4 : 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Product Image
                Expanded(
                  flex: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: appSurfaceRadius.topLeft,
                    ),
                    child: item["item_image"] != null
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.memory(
                                base64Decode(item["item_image"]),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return _buildPlaceholderImage();
                                },
                              ),
                              // Gradient overlay for better text readability
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        kTransparentColor,
                                        kBlackColor.withValues(alpha: 0.6),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : _buildPlaceholderImage(),
                  ),
                ),
                // Product Name
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: kPaddingSmall,
                    ),
                    child: Center(
                      child: Text(
                        item["name"] ?? "",
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isMobile ? 13 : 14,
                          fontWeight: FontWeight.w600,
                          color: kTextColor,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Selection Indicator
            if (isSelected)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: kPrimaryColor.withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.onSurface,
                    size: 20,
                  ),
                ),
              ),
            // Selection Overlay
            if (isSelected)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withValues(alpha: 0.1),
                    borderRadius: appSurfaceRadius,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: kGreyColor.withValues(alpha: 0.2),
      child: Center(
        child: Icon(
          Icons.image_not_supported,
          size: 40,
          color: kGreyColor.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}
