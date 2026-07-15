import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../controllers/tax_provider.dart';
import '../../models/item.dart';
import '../../models/category.dart';
import '../../widgets/custom_button.dart';
import 'package:resturantpos/constants.dart';

class GenericProductDialog extends ConsumerStatefulWidget {
  final String defaultBarcode;
  final List<ItemCategory> categories;
  final Future<void> Function(
      Product product, bool addAsNewProduct, String? taxId) onConfirm;

  /// When true the form renders embedded inside the order panel (same slot as
  /// the Numpad/Surcharge inline panel) instead of as a modal bottom sheet.
  final bool isInline;

  /// Called to dismiss the form. In inline mode this clears the inline panel
  /// instead of popping a route. Falls back to [Navigator.pop] when null.
  final VoidCallback? onClose;

  const GenericProductDialog({
    Key? key,
    required this.defaultBarcode,
    required this.categories,
    required this.onConfirm,
    this.isInline = false,
    this.onClose,
  }) : super(key: key);

  @override
  ConsumerState<GenericProductDialog> createState() =>
      _GenericProductDialogState();
}

Uint8List? _decodeCategoryImageBytes(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final s =
        raw.contains(',') ? raw.split(',').last.trim() : raw.trim();
    if (s.isEmpty) return null;
    return base64Decode(s);
  } catch (_) {
    return null;
  }
}

Widget _categoryDropdownLeading(
  ItemCategory cat, {
  required BuildContext context,
  double size = 28,
}) {
  final bytes = _decodeCategoryImageBytes(cat.image);
  final radius = BorderRadius.circular(6);
  if (bytes != null && bytes.isNotEmpty) {
    return ClipRRect(
      borderRadius: radius,
      child: Image.memory(
        bytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) =>
            _categoryDropdownPlaceholder(size, context),
      ),
    );
  }
  return _categoryDropdownPlaceholder(size, context);
}

Widget _categoryDropdownPlaceholder(double size, BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Icon(Icons.category_outlined,
        size: size * 0.5, color: colorScheme.onSurfaceVariant),
  );
}

class _GenericProductDialogState extends ConsumerState<GenericProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final txtName = TextEditingController(text: 'Generic Item');
  final txtQuantity = TextEditingController(text: '1');
  final txtPrice = TextEditingController();
  final txtPriceWithTax = TextEditingController();
  final txtCost = TextEditingController(text: '0.00');
  final txtBarcode = TextEditingController();
  final txtSku = TextEditingController();
  final txtCategory = TextEditingController();
  final txtGroup = TextEditingController();
  final txtManufacture = TextEditingController();
  final txtDescription = TextEditingController();
  bool addAsNewProduct = false;
  Map? selectedTax;
  ItemCategory? selectedCategory;
  bool _isLoading = false;
  bool _showAdvancedFields = false;

  @override
  void initState() {
    super.initState();
    txtBarcode.text = widget.defaultBarcode;
    final taxesAsync = ref.read(taxProvider);
    if (taxesAsync.hasValue && taxesAsync.value!.isNotEmpty) {
      selectedTax = taxesAsync.value!.first;
    }
  }

  @override
  void dispose() {
    txtName.dispose();
    txtQuantity.dispose();
    txtPrice.dispose();
    txtPriceWithTax.dispose();
    txtCost.dispose();
    txtBarcode.dispose();
    txtSku.dispose();
    txtCategory.dispose();
    txtGroup.dispose();
    txtManufacture.dispose();
    txtDescription.dispose();
    super.dispose();
  }

  double? _parseDouble(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      return double.parse(value);
    } catch (e) {
      return null;
    }
  }

  void _calculatePriceWithTax() {
    final price = _parseDouble(txtPrice.text);
    if (price != null && selectedTax != null) {
      final taxRate = (selectedTax!['rate'] ?? 0.0) as double;
      final priceWithTax = price * (1 + taxRate / 100);
      txtPriceWithTax.text = priceWithTax.toStringAsFixed(2);
    }
  }

  /// Dismisses the form. Uses [GenericProductDialog.onClose] when provided
  /// (inline mode) and otherwise pops the modal route.
  void _close() {
    if (widget.onClose != null) {
      widget.onClose!();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final taxesAsync = ref.watch(taxProvider);
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;
    final dialogWidth = isSmallScreen ? screenSize.width * 0.95 : 500.0;
    final maxHeight =
        widget.isInline ? 400.0 : screenSize.height * 0.85;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dialogBg = theme.dialogTheme.backgroundColor ?? colorScheme.surface;

    final container = Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: maxHeight),
      clipBehavior: widget.isInline ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: dialogBg,
        borderRadius: widget.isInline
            ? BorderRadius.circular(16)
            : const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
        border: Border.all(color: colorScheme.outlineVariant, width: 1),
      ),
      child: SafeArea(
        top: false,
        bottom: !widget.isInline,
        child: Form(
            key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 12),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: LocaleText(
                        'generic_product',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        size: 20,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: _close,
                    ),
                  ],
                ),
              ),
              // Scrollable content
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Name and Quantity row
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildTextField(
                              context: context,
                              controller: txtName,
                              label: 'Name',
                              required: true,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTextField(
                              context: context,
                              controller: txtQuantity,
                              label: 'Quantity',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Checkbox(
                            value: addAsNewProduct,
                            onChanged: (value) {
                              setState(() {
                                addAsNewProduct = value ?? false;
                              });
                            },
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          Flexible(
                            child: LocaleText(
                              'add_as_new_product',
                              style: TextStyle(
                                fontSize: 14,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Price row
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              context: context,
                              controller: txtPrice,
                              label: 'Price',
                              keyboardType: TextInputType.number,
                              onChanged: (_) => _calculatePriceWithTax(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTextField(
                              context: context,
                              controller: txtPriceWithTax,
                              label: 'Price with Tax',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTextField(
                              context: context,
                              controller: txtCost,
                              label: 'Cost',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Barcode
                      _buildTextField(
                        context: context,
                        controller: txtBarcode,
                        label: 'Barcode',
                      ),
                      // Show More / Advanced button
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _showAdvancedFields = !_showAdvancedFields;
                            });
                          },
                          icon: Icon(
                            _showAdvancedFields
                                ? Icons.expand_less
                                : Icons.expand_more,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                          label: Text(
                            _showAdvancedFields ? 'Show Less' : 'Show More',
                            style: TextStyle(
                              fontSize: 14,
                              color: colorScheme.primary,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                          ),
                        ),
                      ),
                      // Advanced fields (hidden by default)
                      if (_showAdvancedFields) ...[
                        const SizedBox(height: 8),
                        // SKU
                        _buildTextField(
                          context: context,
                          controller: txtSku,
                          label: 'SKU',
                        ),
                        const SizedBox(height: 8),
                        // Category and VAT row
                        Row(
                          children: [
                            Expanded(
                              child: _buildCategoryDropdown(context),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: taxesAsync.when(
                                data: (taxes) => _buildTaxDropdown(context, taxes),
                                loading: () => const SizedBox(
                                  height: 40,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  ),
                                ),
                                error: (_, __) => SizedBox(
                                  height: 40,
                                  child: Center(
                                    child: Text(
                                      'Error loading taxes',
                                      style: TextStyle(
                                        fontSize: textSmallStyle.fontSize,
                                        color: colorScheme.error,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Group and Manufacture row
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                context: context,
                                controller: txtGroup,
                                label: 'Group',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildTextField(
                                context: context,
                                controller: txtManufacture,
                                label: 'Manufacture',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Description
                        _buildTextField(
                          context: context,
                          controller: txtDescription,
                          label: 'Description',
                          maxLines: 2,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Footer buttons
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isSmall = constraints.maxWidth < 300;
                    return isSmall
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: _isLoading
                                    ? Container(
                                        padding: EdgeInsets.all(kPaddingSmall),
                                        decoration: BoxDecoration(
                                          color: colorScheme.primary.withValues(alpha: 0.8),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Center(
                                          child: SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                      kWhiteColor),
                                            ),
                                          ),
                                        ),
                                      )
                                    : CustomButton(
                                        color: colorScheme.primary,
                                        borderColor: colorScheme.primary,
                                        padding: 8,
                                        onTap: _isLoading
                                            ? () {}
                                            : () async {
                                                if (_formKey.currentState!.validate()) {
                                                  setState(() {
                                                    _isLoading = true;
                                                  });
                                                  try {
                                                    final price = _parseDouble(
                                                            txtPrice.text) ??
                                                        0.0;
                                                    final priceWithTax =
                                                        _parseDouble(
                                                                txtPriceWithTax
                                                                    .text) ??
                                                            price;
                                                    final cost = _parseDouble(
                                                            txtCost.text) ??
                                                        0.0;

                                                    final product = Product(
                                                      name: txtName.text.trim(),
                                                      price: price,
                                                      pricewithTax:
                                                          priceWithTax,
                                                      cost: cost,
                                                      barcode: txtBarcode.text
                                                              .trim()
                                                              .isEmpty
                                                          ? widget
                                                              .defaultBarcode
                                                          : txtBarcode.text
                                                              .trim(),
                                                      upcSku: txtSku.text
                                                              .trim()
                                                              .isEmpty
                                                          ? null
                                                          : txtSku.text.trim(),
                                                      menuCategoryId:
                                                          selectedCategory
                                                              ?.categoryId,
                                                      description:
                                                          txtDescription.text
                                                                  .trim()
                                                                  .isEmpty
                                                              ? null
                                                              : txtDescription
                                                                  .text
                                                                  .trim(),
                                                    );

                                                    await widget.onConfirm(
                                                        product,
                                                        addAsNewProduct,
                                                        selectedTax?["tax_id"]);

                                                    if (mounted) {
                                                      _close();
                                                    }
                                                  } catch (e) {
                                                    setState(() {
                                                      _isLoading = false;
                                                    });
                                                    // Error is handled in the callback
                                                  }
                                                }
                                              },
                                        widget: LocaleText(
                                          'OK',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: colorScheme.onPrimary,
                                          ),
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: CustomButton(
                                  color: colorScheme.error,
                                  borderColor: colorScheme.error,
                                  padding: 8,
                                  onTap: _isLoading ? () {} : _close,
                                  widget: LocaleText(
                                    'Cancel',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onError,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Flexible(
                                child: CustomButton(
                                  color: colorScheme.error,
                                  borderColor: colorScheme.error,
                                  padding: 8,
                                  onTap: _isLoading ? () {} : _close,
                                  widget: LocaleText(
                                    'Cancel',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onError,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: _isLoading
                                    ? Container(
                                        padding: EdgeInsets.all(kPaddingSmall),
                                        decoration: BoxDecoration(
                                          color: colorScheme.primary.withValues(alpha: 0.8),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Center(
                                          child: SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                      kWhiteColor),
                                            ),
                                          ),
                                        ),
                                      )
                                    : CustomButton(
                                        color: colorScheme.primary,
                                        borderColor: colorScheme.primary,
                                        padding: 8,
                                        onTap: _isLoading
                                            ? () {}
                                            : () async {
                                                if (_formKey.currentState!
                                                    .validate()) {
                                                  setState(() {
                                                    _isLoading = true;
                                                  });
                                                  try {
                                                    final price = _parseDouble(
                                                            txtPrice.text) ??
                                                        0.0;
                                                    final priceWithTax =
                                                        _parseDouble(
                                                                txtPriceWithTax
                                                                    .text) ??
                                                            price;
                                                    final cost = _parseDouble(
                                                            txtCost.text) ??
                                                        0.0;

                                                    final product = Product(
                                                      name: txtName.text.trim(),
                                                      price: price,
                                                      pricewithTax:
                                                          priceWithTax,
                                                      cost: cost,
                                                      barcode: txtBarcode.text
                                                              .trim()
                                                              .isEmpty
                                                          ? widget
                                                              .defaultBarcode
                                                          : txtBarcode.text
                                                              .trim(),
                                                      upcSku: txtSku.text
                                                              .trim()
                                                              .isEmpty
                                                          ? null
                                                          : txtSku.text.trim(),
                                                      menuCategoryId:
                                                          selectedCategory
                                                              ?.categoryId,
                                                      description:
                                                          txtDescription.text
                                                                  .trim()
                                                                  .isEmpty
                                                              ? null
                                                              : txtDescription
                                                                  .text
                                                                  .trim(),
                                                    );

                                                    await widget.onConfirm(
                                                        product,
                                                        addAsNewProduct,
                                                        selectedTax?["tax_id"]);

                                                    if (mounted) {
                                                      _close();
                                                    }
                                                  } catch (e) {
                                                    setState(() {
                                                      _isLoading = false;
                                                    });
                                                    // Error is handled in the callback
                                                  }
                                                }
                                              },
                                        widget: LocaleText(
                                          'OK',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: colorScheme.onPrimary,
                                          ),
                                        ),
                                      ),
                              ),
                            ],
                          );
                  },
                ),
              ),
            ],
          ),
        ),
        ),
      );

    if (widget.isInline) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: container,
      );
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: container,
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    bool required = false,
    int maxLines = 1,
    void Function(String)? onChanged,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      style: TextStyle(fontSize: 15, color: colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderSide: BorderSide(width: 1, color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(width: 1, color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(width: 1.5, color: colorScheme.primary),
        ),
        contentPadding:
            EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
        isDense: true,
      ),
      validator: required
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Required';
              }
              return null;
            }
          : null,
    );
  }

  Widget _buildCategoryDropdown(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return DropdownButtonFormField<ItemCategory>(
      value: selectedCategory,
      style: TextStyle(fontSize: 15, color: colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: 'Category',
        labelStyle:
            TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderSide: BorderSide(width: 1, color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(width: 1, color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(width: 1.5, color: colorScheme.primary),
        ),
        contentPadding:
            EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
        isDense: true,
        isCollapsed: false,
      ),
      menuMaxHeight: 200,
      dropdownColor: colorScheme.surface,
      isExpanded: true,
      items: widget.categories
          .map((cat) => DropdownMenuItem<ItemCategory>(
                value: cat,
                child: Row(
                  children: [
                    _categoryDropdownLeading(cat, context: context),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        cat.categoryName ?? '',
                        style: TextStyle(
                          fontSize: 15,
                          color: colorScheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
      onChanged: (value) {
        setState(() {
          selectedCategory = value;
          txtCategory.text = value?.categoryName ?? '';
        });
      },
    );
  }

  Widget _buildTaxDropdown(BuildContext context, List taxes) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return DropdownButtonFormField<Map>(
      value: selectedTax,
      style: TextStyle(fontSize: 15, color: colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: 'VAT',
        labelStyle:
            TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderSide: BorderSide(width: 1, color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(width: 1, color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(width: 1.5, color: colorScheme.primary),
        ),
        contentPadding:
            EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
        isDense: true,
      ),
      menuMaxHeight: 200,
      dropdownColor: colorScheme.surface,
      items: taxes
          .map((tax) => DropdownMenuItem<Map>(
                value: tax,
                child: Text(
                  tax['name'] ?? '',
                  style: TextStyle(
                    fontSize: 15,
                    color: colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: (value) {
        setState(() {
          selectedTax = value;
          _calculatePriceWithTax();
        });
      },
      onTap: () {
        if (selectedTax == null && taxes.isNotEmpty) {
          setState(() {
            selectedTax = taxes.first;
          });
        }
      },
    );
  }
}
