import 'dart:convert';
import 'package:resturantpos/constants.dart';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resturantpos/controllers/measures_provider.dart';
import 'package:resturantpos/controllers/items/item_providers.dart';
import 'package:resturantpos/models/category.dart';
import 'package:resturantpos/models/item.dart';
import 'package:resturantpos/pages/management/category%20management/categories.dart';
import '../../../constants.dart';
import '../../../controllers/tax_provider.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../utils.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/reusable_input.dart';
import '../../../widgets/tax/async_tax_map_dropdown.dart';
import 'add_modifier.dart';
import 'composed_items_tab.dart';

final selectedMeasureProvider = StateProvider<Map?>((ref) => null);

class AddProduct extends ConsumerStatefulWidget {
  final Product? product; // For update functionality
  const AddProduct({Key? key, this.product}) : super(key: key);

  @override
  ConsumerState<AddProduct> createState() => _AddProductState();
}

class _AddProductState extends ConsumerState<AddProduct>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController txtName;
  late TextEditingController txtPrice;
  late TextEditingController txtDescription;
  late TextEditingController txtCost;
  late TextEditingController txtUpcSku;
  late TextEditingController txtQuantityInaBox;
  ItemCategory? selectedCategory;
  final formKey = GlobalKey<FormState>();
  File? selImage;
  var txtCategory = TextEditingController();

  var txtBarcode = TextEditingController();

  var txtStockMin = TextEditingController();
  var txtStockMax = TextEditingController();
  var txtNote = TextEditingController();
  SellInventoryMethod selectedSaleInventoryMethod = SellInventoryMethod.Sale;

  bool requiresQuantity = false;
  bool enabled = false;
  bool priceChangeAtSale = false;
  bool isFavorite = false;
  bool showOnPos = false;

  bool inventoryControl = false;
  bool isSaving = false;
  bool get isUpdateMode => widget.product != null;
  bool _inventoryExpanded = true;
  bool _advancedExpanded = false;

  /// Ingredients as list; saved as semicolon-separated string to API.
  List<String> _ingredientsList = [];

  static List<String> _parseIngredients(dynamic v) {
    if (v == null) return [];
    if (v is List) {
      return v.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
    }
    if (v is String) {
      return v.split(';').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
    return [];
  }

  @override
  void initState() {
    super.initState();
    txtName = TextEditingController();
    txtPrice = TextEditingController();
    txtDescription = TextEditingController();
    txtUpcSku = TextEditingController();
    txtQuantityInaBox = TextEditingController();
    txtCost = TextEditingController();

    // Initialize tab controller only in edit mode
    if (isUpdateMode) {
      _tabController = TabController(length: 2, vsync: this);
    }

    // Populate fields if in update mode
    if (isUpdateMode && widget.product != null) {
      _populateFieldsForUpdate();
    }
  }

  void _populateFieldsForUpdate() {
    final product = widget.product!;

    // Find full item data from items list
    Map<String, dynamic>? fullItemData;
    if (product.itemId != null) {
      try {
        fullItemData = items.firstWhere(
          (item) =>
              item['item_id'] == product.itemId ||
              item['itemId'] == product.itemId,
          orElse: () => <String, dynamic>{},
        );
      } catch (e) {
        // Item not found in list, use product data only
      }
    }

    // Populate text fields
    txtName.text = product.name ?? '';
    txtPrice.text = product.price?.toString() ?? '';
    txtDescription.text = product.description ?? '';
    txtUpcSku.text = product.upcSku ?? '';
    txtQuantityInaBox.text = product.quantityInaBox?.toString() ?? '';
    txtCost.text = product.cost?.toString() ?? '';
    txtBarcode.text = product.barcode ?? '';

    // Get values from full item data if available
    txtStockMin.text = fullItemData?['stockmin']?.toString() ?? '';
    txtStockMax.text = fullItemData?['stockmax']?.toString() ?? '';
    txtNote.text = fullItemData?['note']?.toString() ??
        fullItemData?['externalNote']?.toString() ??
        '';

    // Set boolean values
    requiresQuantity = product.requiresQuantity;
    enabled = fullItemData?['enabled'] ?? true;
    priceChangeAtSale = product.priceChangeAtSale ?? false;
    isFavorite = fullItemData?['is_favorite'] ?? false;
    showOnPos = fullItemData?['show_on_POS'] ?? true;
    inventoryControl = fullItemData?['inventory_control'] ?? false;

    // Set category if available
    if (product.menuCategoryId != null) {
      try {
        final categoryData = categories.firstWhere(
          (cat) => cat['category_id'] == product.menuCategoryId,
          orElse: () => <String, dynamic>{},
        );
        if (categoryData.isNotEmpty) {
          selectedCategory = ItemCategory.fromJson(categoryData);
          txtCategory.text = selectedCategory?.categoryName ?? '';
        }
      } catch (e) {
        // Category not found
      }
    }

    // Set tax if available - will be set in build method when providers are ready
    // Store tax_id for later use
    final taxId = fullItemData?['tax_id'];
    final sellMeasureId = fullItemData?['sell_measure'];

    // Set tax and measure in a post-frame callback after providers are ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (taxId != null) {
        try {
          final allTaxes = ref.read(taxProvider).value;
          if (allTaxes != null) {
            final taxData = allTaxes.firstWhere(
              (tax) => tax['tax_id'] == taxId,
              orElse: () => <String, dynamic>{},
            );
            if (taxData.isNotEmpty) {
              ref.read(selectedTaxProvider.notifier).state = taxData;
            }
          }
        } catch (e) {
          // Tax not found
        }
      }

      // Set measure if available
      if (sellMeasureId != null) {
        try {
          final allMeasures = ref.read(measuresProvider).value;
          if (allMeasures != null) {
            final measureData = allMeasures.firstWhere(
              (measure) => measure['measure_unit_id'] == sellMeasureId,
              orElse: () => <String, dynamic>{},
            );
            if (measureData.isNotEmpty) {
              ref.read(selectedMeasureProvider.notifier).state = measureData;
            }
          }
        } catch (e) {
          // Measure not found
        }
      }
    });

    // Set sell inventory method
    if (fullItemData?['sell_inventoryMethod'] != null) {
      final methodIndex = fullItemData?['sell_inventoryMethod'];
      if (methodIndex is int &&
          methodIndex >= 0 &&
          methodIndex < SellInventoryMethod.values.length) {
        selectedSaleInventoryMethod = SellInventoryMethod.values[methodIndex];
      }
    }

    _ingredientsList = _parseIngredients(fullItemData?['ingredients']);
  }

  @override
  void dispose() {
    if (isUpdateMode) {
      _tabController.dispose();
    }
    txtName.dispose();
    txtPrice.dispose();
    txtDescription.dispose();
    txtCost.dispose();
    txtUpcSku.dispose();
    txtQuantityInaBox.dispose();
    txtCategory.dispose();
    txtBarcode.dispose();
    txtStockMin.dispose();
    txtStockMax.dispose();
    txtNote.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    // Navigator.pop(context);
    var selectedTax = ref.watch(selectedTaxProvider);
    var selectedMeasure = ref.watch(selectedMeasureProvider);

    final productItemId = widget.product?.itemId;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: isUpdateMode
          ? AppBar(
              title: LocaleText(
                'edit_product',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
              elevation: 0,
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: kPrimaryColor,
                indicatorWeight: 3,
                labelColor: kPrimaryColor,
                unselectedLabelColor: theme.colorScheme.onSurface.withValues(alpha: 0.60),
                tabs: const [
                  Tab(
                    icon: Icon(Icons.info_outline),
                    text: "Product Details",
                  ),
                  Tab(
                    icon: Icon(Icons.layers_outlined),
                    text: "Composed Items",
                  ),
                ],
              ),
            )
          : AppBar(
              elevation: 0,
              backgroundColor: isDark
                  ? theme.colorScheme.surfaceContainerHigh
                  : kWhiteColor,
              foregroundColor:
                  theme.colorScheme.onSurface,
              iconTheme: IconThemeData(
                color: theme.colorScheme.onSurface,
              ),
              title: LocaleText(
                'new_item',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              centerTitle: true,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: theme.colorScheme.onSurface,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
              child: isUpdateMode
                  ? TabBarView(
                      controller: _tabController,
                      children: [
                        _buildProductFormContent(
                          selectedTax,
                          selectedMeasure,
                        ),
                        productItemId != null
                            ? ComposedItemsTab(parentItemId: productItemId)
                            : const Center(
                                child: Text('Product ID not available')),
                      ],
                    )
                  : _buildProductFormContent(
                      selectedTax,
                      selectedMeasure,
                    ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: isUpdateMode
          ? null
          : SafeArea(
              top: false,
              child: _AddProductBottomBar(
                isSaving: isSaving,
                onSave: () async {
                  if (isSaving) return;
                  if (await isValidate()) await _handleSave();
                },
                onSaveAndNew: () async {
                  if (isSaving) return;
                  if (await isValidate()) await _handleSave(addAnother: true);
                },
              ),
            ),
    );
  }

  int _gridCols(double w) {
    if (w >= 900) return 4;
    if (w >= 560) return 2;
    return 1;
  }

  Widget _adaptiveGrid({
    required double maxWidth,
    required List<Widget> children,
  }) {
    final cols = _gridCols(maxWidth);
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += cols) {
      final end = (i + cols > children.length) ? children.length : i + cols;
      final chunk = children.sublist(i, end);
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var j = 0; j < chunk.length; j++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: j < chunk.length - 1 ? 10 : 0),
                    child: chunk[j],
                  ),
                ),
              for (var j = chunk.length; j < cols; j++)
                const Expanded(child: SizedBox()),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  Widget _surfaceCard(BuildContext context, {required Widget child}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      elevation: isDark ? 0 : 1.5,
      shadowColor: kBlackColor.withValues(alpha: 0.26),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark
              ? theme.dividerColor.withValues(alpha: 0.35)
              : kBlackColor.withValues(alpha: 0.06),
        ),
      ),
      color: isDark ? theme.colorScheme.surfaceContainerHigh : kWhiteColor,
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: child,
      ),
    );
  }

  Widget _buildImageBlock(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              elevation: 1,
              borderRadius: BorderRadius.circular(14),
              color: theme.colorScheme.surfaceContainerHighest,
              child: InkWell(
                onTap: showImagePickerOptions,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    image: selImage == null
                        ? null
                        : DecorationImage(
                            image: FileImage(selImage!),
                            fit: BoxFit.cover,
                          ),
                  ),
                  child: selImage == null
                      ? Icon(
                          Icons.add_photo_alternate_outlined,
                          color: theme.iconTheme.color?.withValues(alpha: 0.55),
                          size: 44,
                        )
                      : null,
                ),
              ),
            ),
            Positioned(
              right: -6,
              bottom: -6,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Material(
                    elevation: 2,
                    shape: const CircleBorder(),
                    color: theme.colorScheme.primary,
                    child: IconButton(
                      iconSize: 18,
                      constraints:
                          const BoxConstraints.tightFor(width: 34, height: 34),
                      icon: Icon(
                        CupertinoIcons.photo_on_rectangle,
                        color: theme.colorScheme.onPrimary,
                      ),
                      onPressed: showImagePickerOptions,
                    ),
                  ),
                  if (selImage != null) ...[
                    const SizedBox(width: 4),
                    Material(
                      elevation: 2,
                      shape: const CircleBorder(),
                      color: theme.colorScheme.error,
                      child: IconButton(
                        iconSize: 18,
                        constraints:
                            const BoxConstraints.tightFor(width: 34, height: 34),
                        icon: const Icon(CupertinoIcons.delete, color: kWhiteColor),
                        onPressed: () => setState(() => selImage = null),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LocaleText(
          'product_image',
          style: TextStyle(
            fontSize: 13,
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
      ],
    );
  }

  Widget _trackInventoryRow(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Checkbox(
            activeColor: kPrimaryColor,
            value: inventoryControl,
            onChanged: (v) {
              if (v != null) setState(() => inventoryControl = v);
            },
          ),
          Expanded(
            child: LocaleText(
              'track_inventory',
              style: TextStyle(color: theme.textTheme.bodyLarge?.color),
            ),
          ),
          Switch(
            value: inventoryControl,
            activeColor: kPrimaryColor,
            onChanged: (v) => setState(() => inventoryControl = v),
          ),
        ],
      ),
    );
  }

  Widget _buildProductFormContent(
    Map? selectedTax,
    Map? selectedMeasure,
  ) {
    final taxesAsync = ref.watch(taxProvider);
    final measuresAsync = ref.watch(measuresProvider);
    return Form(
      key: formKey,
      child: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.only(
          bottom: isUpdateMode ? 32 : 100,
          right: 10,
          left: 10,
          top: 16,
        ),
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 640;
              final headerFields = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReusableInput(
                    height: 40,
                    borderRadius: 10,
                    controller: txtName,
                    labelText: Locales.string(context, 'product_name'),
                    errorText: Locales.string(context, 'required_field'),
                    keyboardType: TextInputType.text,
                  ),
                  sizedBox10,
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => CategoriesPage(
                            onSelect: (value) {
                              selectedCategory = ItemCategory.fromJson(value);
                              setState(() {
                                txtCategory.text =
                                    selectedCategory!.categoryName!;
                              });
                            },
                            isSelecting: true,
                          ),
                        ),
                      );
                    },
                    child: ReusableInput(
                      height: 40,
                      borderRadius: 10,
                      controller: txtCategory,
                      enabled: false,
                      labelText: Locales.string(context, 'category'),
                    ),
                  ),
                  _trackInventoryRow(context),
                ],
              );
              return _surfaceCard(
                context,
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildImageBlock(context),
                          const SizedBox(width: 16),
                          Expanded(child: headerFields),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(child: _buildImageBlock(context)),
                          const SizedBox(height: 16),
                          headerFields,
                        ],
                      ),
              );
            },
          ),
          LayoutBuilder(
            builder: (context, c) {
              return _collapsibleInventoryCard(
                context,
                c.maxWidth,
                taxesAsync,
                measuresAsync,
                selectedTax,
                selectedMeasure,
              );
            },
          ),
          LayoutBuilder(
            builder: (context, c) {
              return _collapsibleAdvancedCard(
                context,
                c.maxWidth,
                taxesAsync,
                measuresAsync,
                selectedTax,
                selectedMeasure,
              );
            },
          ),
          if (isUpdateMode) ...[
            sizedBox20,
            CustomButton(
              onTap: () async {
                if (isSaving) return;
                if (await isValidate()) {
                  await _handleSave();
                }
              },
              margin: 15,
              borderRadius: 30,
              widget: LocaleText(
                "update_product",
                style: TextStyle(
                  color: kTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _collapsibleInventoryCard(
    BuildContext context,
    double maxWidth,
    AsyncValue<List<dynamic>> taxesAsync,
    AsyncValue<List<dynamic>> measuresAsync,
    Map? selectedTax,
    Map? selectedMeasure,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      elevation: isDark ? 0 : 1.5,
      shadowColor: kBlackColor.withValues(alpha: 0.26),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark
              ? theme.dividerColor.withValues(alpha: 0.35)
              : kBlackColor.withValues(alpha: 0.06),
        ),
      ),
      color: isDark ? theme.colorScheme.surfaceContainerHigh : kWhiteColor,
      margin: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
            onTap: () =>
                setState(() => _inventoryExpanded = !_inventoryExpanded),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: LocaleText(
                      'inventory_settings',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: theme.textTheme.titleMedium?.color,
                      ),
                    ),
                  ),
                  Icon(
                    _inventoryExpanded
                        ? Icons.expand_less
                        : Icons.expand_more,
                    color: theme.iconTheme.color,
                  ),
                ],
              ),
            ),
          ),
          if (_inventoryExpanded)
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: _adaptiveGrid(
                maxWidth: maxWidth,
                children: [
                  ReusableInput(
                    height: 40,
                    borderRadius: 10,
                    controller: txtPrice,
                    labelText: Locales.string(context, 'price'),
                    errorText: Locales.string(context, 'required_field'),
                    keyboardType: TextInputType.number,
                  ),
                  ReusableInput(
                    height: 40,
                    borderRadius: 10,
                    controller: txtCost,
                    labelText: Locales.string(context, 'cost'),
                    keyboardType: TextInputType.number,
                  ),
                  ReusableInput(
                    height: 40,
                    borderRadius: 10,
                    controller: txtStockMin,
                    labelText: Locales.string(context, 'min_stock'),
                  ),
                  ReusableInput(
                    height: 40,
                    borderRadius: 10,
                    controller: txtStockMax,
                    labelText: Locales.string(context, 'max_stock'),
                  ),
                  DropdownButtonFormField<SellInventoryMethod>(
                    initialValue: selectedSaleInventoryMethod,
                    items: SellInventoryMethod.values
                        .map<DropdownMenuItem<SellInventoryMethod>>(
                          (item) => DropdownMenuItem<SellInventoryMethod>(
                            value: item,
                            child: Text(item.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedSaleInventoryMethod = value;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      labelText:
                          Locales.string(context, 'sell_inventory_method'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _collapsibleAdvancedCard(
    BuildContext context,
    double maxWidth,
    AsyncValue<List<dynamic>> taxesAsync,
    AsyncValue<List<dynamic>> measuresAsync,
    Map? selectedTax,
    Map? selectedMeasure,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      elevation: isDark ? 0 : 1.5,
      shadowColor: kBlackColor.withValues(alpha: 0.26),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark
              ? theme.dividerColor.withValues(alpha: 0.35)
              : kBlackColor.withValues(alpha: 0.06),
        ),
      ),
      color: isDark ? theme.colorScheme.surfaceContainerHigh : kWhiteColor,
      margin: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
            onTap: () =>
                setState(() => _advancedExpanded = !_advancedExpanded),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
              child: Row(
                children: [
                  Checkbox(
                    activeColor: kPrimaryColor,
                    value: _advancedExpanded,
                    onChanged: (v) =>
                        setState(() => _advancedExpanded = v ?? false),
                  ),
                  Expanded(
                    child: LocaleText(
                      'advanced_settings',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: theme.textTheme.titleMedium?.color,
                      ),
                    ),
                  ),
                  Icon(
                    _advancedExpanded
                        ? Icons.expand_less
                        : Icons.expand_more,
                    color: theme.iconTheme.color,
                  ),
                ],
              ),
            ),
          ),
          if (_advancedExpanded)
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _adaptiveGrid(
                    maxWidth: maxWidth,
                    children: [
                      ReusableInput(
                        height: 40,
                        borderRadius: 10,
                        controller: txtUpcSku,
                        labelText: Locales.string(context, 'upc_sku'),
                      ),
                      ReusableInput(
                        height: 40,
                        borderRadius: 10,
                        controller: txtBarcode,
                        labelText: Locales.string(context, 'barcode'),
                        keyboardType: TextInputType.text,
                      ),
                      ReusableInput(
                        height: 40,
                        borderRadius: 10,
                        controller: txtQuantityInaBox,
                        labelText: Locales.string(context, 'quantity_in_a_box'),
                        keyboardType: TextInputType.phone,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _adaptiveGrid(
                    maxWidth: maxWidth,
                    children: [
                      AsyncTaxMapDropdown(
                        taxesAsync: taxesAsync,
                        selectedTax: selectedTax,
                        onChanged: (value) {
                          ref.read(selectedTaxProvider.notifier).state = value;
                        },
                        onRetry: () => ref.read(taxProvider.notifier).refresh(),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return Locales.string(
                              context,
                              'please_select_a_tax',
                            );
                          }
                          return null;
                        },
                      ),
                      measuresAsync.when(
                        data: (measures) {
                          return DropdownButtonFormField<Map>(
                            initialValue: selectedMeasure,
                            items: measures
                                .map<DropdownMenuItem<Map>>(
                                  (item) => DropdownMenuItem<Map>(
                                    value: item,
                                    child: Text(item['measureName'] ?? ''),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              ref.read(selectedMeasureProvider.notifier).state =
                                  value;
                            },
                            decoration: InputDecoration(
                              labelText:
                                  Locales.string(context, 'select_measure'),
                              border: const OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return Locales.string(
                                  context,
                                  'please_select_a_measure',
                                );
                              }
                              return null;
                            },
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, _) => Row(
                          children: [
                            Expanded(
                              child: Text('Error loading measures: $e'),
                            ),
                            sizedBoxWidth5,
                            SizedBox(
                              height: 40,
                              width: 70,
                              child: CustomButton(
                                padding: 0,
                                onTap: () {
                                  ref.read(measuresProvider.notifier).refresh();
                                },
                                widget: Center(
                                  child: LocaleText("Retry"),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, c) {
                      final twoCol = c.maxWidth >= 560;
                      final descNote = Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ReusableInput(
                              maxLines: 4,
                              padding: 20,
                              controller: txtDescription,
                              labelText:
                                  Locales.string(context, 'description'),
                              keyboardType: TextInputType.text,
                            ),
                          ),
                          sizedBoxWidth(10),
                          Expanded(
                            child: ReusableInput(
                              padding: 20,
                              maxLines: 4,
                              controller: txtNote,
                              labelText: Locales.string(context, 'note'),
                              keyboardType: TextInputType.text,
                            ),
                          ),
                        ],
                      );
                      return twoCol
                          ? descNote
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ReusableInput(
                                  maxLines: 4,
                                  padding: 20,
                                  controller: txtDescription,
                                  labelText:
                                      Locales.string(context, 'description'),
                                  keyboardType: TextInputType.text,
                                ),
                                sizedBox10,
                                ReusableInput(
                                  padding: 20,
                                  maxLines: 4,
                                  controller: txtNote,
                                  labelText: Locales.string(context, 'note'),
                                  keyboardType: TextInputType.text,
                                ),
                              ],
                            );
                    },
                  ),
                  _buildIngredientsSection(),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    runSpacing: 2,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: priceChangeAtSale,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  priceChangeAtSale = value;
                                });
                              }
                            },
                          ),
                          const LocaleText('price_change_at_sale'),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: requiresQuantity,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  requiresQuantity = value;
                                });
                              }
                            },
                          ),
                          const LocaleText('requires_quantity'),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: enabled,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  enabled = value;
                                });
                              }
                            },
                          ),
                          const LocaleText('enabled'),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: isFavorite,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  isFavorite = value;
                                });
                              }
                            },
                          ),
                          const LocaleText('favorite'),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: showOnPos,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  showOnPos = value;
                                });
                              }
                            },
                          ),
                          const LocaleText('show_on_pos'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static const _ingredientChipColors = [
    Color(0xFF6366F1),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFFF59E0B),
    Color(0xFF10B981),
    Color(0xFF06B6D4),
    Color(0xFFEF4444),
    Color(0xFF84CC16),
  ];

  Widget _buildIngredientsSection() {
    return Container(
      margin: EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            kWhiteColor,
            kPrimaryColor.withValues(alpha: 0.04),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: kPrimaryColor.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(kPaddingSmall),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        kPrimaryColor.withValues(alpha: 0.2),
                        kPrimaryColor.withValues(alpha: 0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.restaurant_rounded, color: kPrimaryColor, size: 24),
                ),
                const SizedBox(width: 12),
                LocaleText(
                  'ingredients',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kTextBlackColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ..._ingredientsList.asMap().entries.map((entry) {
                  final i = entry.key;
                  final name = entry.value;
                  final color = _ingredientChipColors[i % _ingredientChipColors.length];
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withValues(alpha: 0.8)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: kTransparentColor,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {},
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: kPaddingSmall),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  color: kWhiteColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _ingredientsList.removeAt(i);
                                  });
                                },
                                child: const Icon(Icons.close_rounded, color: kWhiteColor, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                Material(
                  color: kTransparentColor,
                  child: InkWell(
                    onTap: _showAddIngredientDialog,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: kPaddingSmall),
                      decoration: BoxDecoration(
                        border: Border.all(color: kPrimaryColor.withValues(alpha: 0.6), width: 2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_rounded, color: kPrimaryColor, size: 22),
                          const SizedBox(width: 8),
                          LocaleText(
                            'add_ingredient',
                            style: TextStyle(
                              color: kPrimaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddIngredientDialog() {
    showDialog<String?>(
      context: context,
      builder: (ctx) => _AddIngredientDialog(
        onAdd: (value) => Navigator.pop(ctx, value),
        onCancel: () => Navigator.pop(ctx),
      ),
    ).then((value) {
      if (value != null && value.isNotEmpty && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _ingredientsList.add(value));
        });
      }
    });
  }

  void _resetNewProductForm() {
    txtName.clear();
    txtPrice.clear();
    txtDescription.clear();
    txtCost.clear();
    txtUpcSku.clear();
    txtQuantityInaBox.clear();
    txtCategory.clear();
    txtBarcode.clear();
    txtStockMin.clear();
    txtStockMax.clear();
    txtNote.clear();
    selectedCategory = null;
    selImage = null;
    selectedSaleInventoryMethod = SellInventoryMethod.Sale;
    requiresQuantity = false;
    enabled = false;
    priceChangeAtSale = false;
    isFavorite = false;
    showOnPos = false;
    inventoryControl = false;
    _ingredientsList = [];
    ref.read(selectedTaxProvider.notifier).state = null;
    ref.read(selectedMeasureProvider.notifier).state = null;
    formKey.currentState?.reset();
    if (mounted) setState(() {});
  }

  Future<void> _handleSave({bool addAnother = false}) async {
    setState(() {
      isSaving = true;
    });
    showLoadingProgress(context);

    try {
      // Helper function to get default values
      double? parseDoubleOrZero(String? text) {
        if (text == null || text.trim().isEmpty) return 0.0;
        return Utils.parseDoubleFromTextField(text);
      }

      // Calculate pricewithTax
      final price = Utils.parseDoubleFromTextField(txtPrice.text);
      final selectedTaxData = ref.read(selectedTaxProvider);
      double pricewithTax = price;
      if (selectedTaxData != null && selectedTaxData['rate'] != null) {
        final taxRate = (selectedTaxData['rate'] ?? 0.0) as double;
        pricewithTax = price * (1 + taxRate / 100);
      }

      // Step 1: Body exactly like generic product dialog (add only; extras commented out)
      final productData = <String, dynamic>{
        "name": txtName.text.trim(),
        "price": price,
        "pricewithTax": pricewithTax,
        "cost": parseDoubleOrZero(txtCost.text) ?? 0.0,
        "barcode": txtBarcode.text.trim(),
        "upc_sku": txtUpcSku.text.trim(),
        "menu_category_id": selectedCategory?.categoryId?.toString() ?? nullId,
        "description": txtDescription.text.trim(),
        "employeeId": signedUser?.employeeId?.toString() ?? nullId,
        "companyId": (signedBranch?["companyId"] ?? defaultCompany?["companyId"])?.toString() ?? nullId,
        "branchId": (branchId.isNotEmpty ? branchId : signedBranch?["branchId"])?.toString() ?? nullId,
        "tax_id": ref.read(selectedTaxProvider)?["tax_id"]?.toString() ?? nullId,
        "requires_quantity": requiresQuantity,
        "price_change_at_sale": priceChangeAtSale,
        "enabled": enabled,
        "show_on_POS": showOnPos,
        "inventory_control": inventoryControl,
        "is_active": true,
      };

      if (selImage != null) {
        productData["item_image"] = base64Encode(selImage!.readAsBytesSync());
      } else if (isUpdateMode &&
          widget.product?.itemImage != null &&
          widget.product!.itemImage!.isNotEmpty) {
        productData["item_image"] = widget.product!.itemImage!;
      }
      productData["quantity_in_a_box"] = txtQuantityInaBox.text.trim();
      productData["note"] = txtNote.text.trim();
      productData["stockmin"] = intParser(txtStockMin.text);
      productData["stockmax"] = intParser(txtStockMax.text);
      productData["sell_inventoryMethod"] = selectedSaleInventoryMethod.index;
      productData["is_favorite"] = isFavorite;
      final measureId = ref.read(selectedMeasureProvider)?["measure_unit_id"];
      if (measureId != null && measureId.toString() != nullId) {
        productData["sell_measure"] = measureId.toString();
        productData["buy_measure"] = measureId.toString();
        productData["inventory_measure"] = measureId.toString();
      }
      if (_ingredientsList.isNotEmpty) {
        productData["ingredients"] = _ingredientsList.join(';');
      }

      print("is the product");

      if (isUpdateMode) {
        // Update existing product
        final product = Product.fromJson({
          ...productData,
          'item_id': widget.product!.itemId,
        });
        await ref.read(updateProductProvider.notifier).updateProduct(product);
        final providerState = ref.read(updateProductProvider);
        final result = providerState.value ?? {};
        
        Navigator.pop(context); // Hide loading
        
        if (providerState.hasError) {
          showError(
            providerState.error?.toString() ?? 'Failed to update product',
            context,
          );
        } else if (result['isSuccessful'] == true) {
          // Note: The item is already updated in global items list by the provider
          showAlert(
            context,
            'Product updated successfully!',
          );
          Navigator.pop(context); 
        } else {
          showError(
            result['message'] ?? 'Failed to update product',
            context,
          );
        }
      } else {
        // Add new product
        await ref.read(addProductProvider.notifier).addProduct(productData);
        final providerState = ref.read(addProductProvider);
        final result = providerState.value ?? {};
        
        Navigator.pop(context); // Hide loading
        
        if (providerState.hasError) {
          showError(
            providerState.error?.toString() ?? 'Failed to add product',
            context,
          );
        } else if (result['isSuccessful'] == true) {
          showAlert(
            context,
            'Product added successfully!',
          );
          if (addAnother) {
            _resetNewProductForm();
          } else {
            Navigator.pop(context);
          }
        } else {
          showError(
            result['message'] ?? 'Failed to add product',
            context,
          );
        }
      }
    } catch (e) {
      Navigator.pop(context); // Hide loading
      showError(
        'Error: ${e.toString()}',
        context,
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Future<bool> isValidate() async {
    // Only validate name and price as required
    if (txtName.text.trim().isEmpty) {
      showErrorSnackBar(context, 'Product name is required');
      return false;
    }
    if (txtPrice.text.trim().isEmpty) {
      showErrorSnackBar(context, 'Price is required');
      return false;
    }
    final priceValue = Utils.parseDoubleFromTextField(txtPrice.text);
    if (priceValue <= 0) {
      showErrorSnackBar(context, 'Price must be greater than 0');
      return false;
    }
    return true;
  }

  Future pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile =
        await picker.pickImage(imageQuality: 50, source: source);
    if (pickedFile != null) {
      setState(() {
        selImage = File(pickedFile.path);
      });
    }
  }

  void showImagePickerOptions() {
    showCupertinoModalPopup(
        context: context,
        builder: (context) => Material(
              borderRadius:
                  BorderRadius.vertical(top: appSurfaceRadius.topLeft),
              child: CupertinoActionSheet(
                title: const Text(
                  'Select From',
                  style: TextStyle(fontSize: 16),
                ),
                cancelButton: CloseButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                actions: [
                  CupertinoActionSheetAction(
                      onPressed: () {
                        pickImage(ImageSource.camera);
                        Navigator.pop(context);
                      },
                      child: const LocaleText("Camera")),
                  CupertinoActionSheetAction(
                      onPressed: () {
                        pickImage(ImageSource.gallery);
                        Navigator.pop(context);
                      },
                      child: const LocaleText("Gallery")),
                ],
              ),
            ));
  }

  uploadImage() {
    return "";
  }
}

class _AddProductBottomBar extends StatelessWidget {
  const _AddProductBottomBar({
    required this.isSaving,
    required this.onSave,
    required this.onSaveAndNew,
  });

  final bool isSaving;
  final VoidCallback onSave;
  final VoidCallback onSaveAndNew;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      elevation: 12,
      color: theme.colorScheme.surface,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: isSaving ? null : onSave,
                style: FilledButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: kWhiteColor,
                  padding: EdgeInsets.symmetric(vertical: kPaddingMedium),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: LocaleText(
                  'save',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: kWhiteColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: isSaving ? null : onSaveAndNew,
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      isDark ? theme.colorScheme.onSurface : kPrimaryColor,
                  side: BorderSide(
                    color: isDark
                        ? theme.dividerColor
                        : kPrimaryColor,
                    width: 1.5,
                  ),
                  padding: EdgeInsets.symmetric(vertical: kPaddingMedium),
                  backgroundColor:
                      isDark ? theme.colorScheme.surfaceContainerHigh : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: LocaleText(
                  'save_and_new',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog that owns its TextEditingController and disposes it when closed.
class _AddIngredientDialog extends StatefulWidget {
  final void Function(String?) onAdd;
  final VoidCallback onCancel;

  const _AddIngredientDialog({
    required this.onAdd,
    required this.onCancel,
  });

  @override
  State<_AddIngredientDialog> createState() => _AddIngredientDialogState();
}

class _AddIngredientDialogState extends State<_AddIngredientDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(Icons.add_circle_outline, color: kPrimaryColor),
          const SizedBox(width: 10),
          const Text('Add ingredient'),
        ],
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'e.g. tomato, cheese',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          prefixIcon: const Icon(Icons.edit_rounded),
        ),
        onSubmitted: (value) {
          final trimmed = value.trim();
          if (trimmed.isNotEmpty) {
            widget.onAdd(trimmed);
          }
        },
      ),
      actions: [
        TextButton(
          onPressed: widget.onCancel,
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final trimmed = _controller.text.trim();
            if (trimmed.isNotEmpty) {
              widget.onAdd(trimmed);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryColor,
            foregroundColor: kWhiteColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Add'),
        ),
      ],
    );
  }
}
