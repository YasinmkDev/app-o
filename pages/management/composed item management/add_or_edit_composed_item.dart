import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/composed_item.dart';
import 'package:resturantpos/repositories/composed_item/composed_item_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/widgets/reusable_input.dart';

class AddOrEditComposedItemPage extends ConsumerStatefulWidget {
  final ComposedItem? composedItem;
  final String? parentItemId; // For pre-filling parent item when creating new

  const AddOrEditComposedItemPage({
    Key? key,
    this.composedItem,
    this.parentItemId,
  }) : super(key: key);

  @override
  ConsumerState<AddOrEditComposedItemPage> createState() =>
      _AddOrEditComposedItemPageState();
}

class _AddOrEditComposedItemPageState
    extends ConsumerState<AddOrEditComposedItemPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = ComposedItemRepository();
  bool _isLoading = false;

  // Controllers
  final _quantityController = TextEditingController();
  final _actualQuantityController = TextEditingController();
  final _matrixCodeController = TextEditingController();
  final _matrixCodeNameController = TextEditingController();
  final _matrixSkuController = TextEditingController();
  final _pluController = TextEditingController();

  // Dropdown values
  String? _parentItemId;
  String? _productId;
  String? _measureId;
  String? _rItemMatrixId;

  // Boolean values
  bool _isMust = false;

  bool get isEditMode => widget.composedItem != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _populateFields();
    } else if (widget.parentItemId != null) {
      // Pre-fill parent item ID when creating new composed item from product page
      _parentItemId = widget.parentItemId;
    }
  }

  void _populateFields() {
    final item = widget.composedItem!;
    _parentItemId = item.parentItemId;
    _productId = item.productId;
    _measureId = item.measureId;
    _rItemMatrixId = item.rItemMatrixId;

    _quantityController.text = item.quantity?.toString() ?? '0';
    _actualQuantityController.text = item.actualQuantity?.toString() ?? '0';
    _matrixCodeController.text = item.matrixCode ?? '';
    _matrixCodeNameController.text = item.matrixCodeName ?? '';
    _matrixSkuController.text = item.matrixSku ?? '';
    _pluController.text = item.plu ?? '';

    _isMust = item.isMust ?? false;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _actualQuantityController.dispose();
    _matrixCodeController.dispose();
    _matrixCodeNameController.dispose();
    _matrixSkuController.dispose();
    _pluController.dispose();
    super.dispose();
  }

  ComposedItem _buildComposedItem() {
    // Get values from global vars
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    final companyIdValue = signedBranch?['companyId'] ??
        defaultCompany?['companyId'] ??
        '00000000-0000-0000-0000-000000000000';

    return ComposedItem(
      menuProductItemId:
          isEditMode ? widget.composedItem!.menuProductItemId : null,
      parentItemId: _parentItemId ?? nullId,
      productId: _productId ?? nullId,
      matrixCode: _matrixCodeController.text.trim().isEmpty
          ? null
          : _matrixCodeController.text.trim(),
      rItemMatrixId: _rItemMatrixId ?? nullId,
      matrixCodeName: _matrixCodeNameController.text.trim().isEmpty
          ? null
          : _matrixCodeNameController.text.trim(),
      matrixSku: _matrixSkuController.text.trim().isEmpty
          ? null
          : _matrixSkuController.text.trim(),
      isMust: _isMust,
      quantity: int.tryParse(_quantityController.text.trim()) ?? 0,
      actualQuantity: int.tryParse(_actualQuantityController.text.trim()) ??
          int.tryParse(_quantityController.text.trim()) ??
          0,
      plu: _pluController.text.trim().isEmpty
          ? null
          : _pluController.text.trim(),
      measureId: _measureId ?? nullId,
      employeeId: signedUser?.employeeId ?? nullId,
      branchId: branchIdValue ?? nullId,
      companyId: companyIdValue,
    );
  }

  Future<void> _saveComposedItem() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate required fields
    if (_parentItemId == null || _parentItemId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocaleText('parent_item_required'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    if (_productId == null || _productId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocaleText('product_required'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    final quantity = int.tryParse(_quantityController.text.trim());
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocaleText('quantity_must_be_greater_than_zero'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    // Validate branch ID from global vars
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    if (branchIdValue == null || branchIdValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocaleText('please_select_a_branch'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final composedItem = _buildComposedItem();
      final composedItemData = composedItem.toMap();
      Map<String, dynamic> result;

      if (isEditMode) {
        result = await _repository.update(composedItemData);
      } else {
        result = await _repository.add(composedItemData);
      }

      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(isEditMode
                  ? 'composed_item_updated_successfully'
                  : 'composed_item_created_successfully'),
              backgroundColor: kGreenColor,
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(result['message'] ??
                  (isEditMode
                      ? 'failed_to_update_composed_item'
                      : 'failed_to_create_composed_item')),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Save composed item', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildDropdownField({
    required String labelKey,
    required String? value,
    required List<Map<String, dynamic>> items,
    required String displayKey,
    required String valueKey,
    required Function(String?) onChanged,
    bool required = false,
  }) {
    // Filter and deduplicate items
    final Map<String, String> uniqueItems = {};
    for (final item in items) {
      // Handle both item_id and itemId keys
      final itemValue = item[valueKey]?.toString() ??
          (valueKey == 'item_id' ? item['itemId']?.toString() : null);
      if (itemValue != null &&
          itemValue.isNotEmpty &&
          itemValue != '00000000-0000-0000-0000-000000000000') {
        // Handle both name and item_name keys
        final itemDisplay = item[displayKey]?.toString() ??
            (displayKey == 'name' ? item['item_name']?.toString() : null) ??
            Locales.string(context, 'unknown');
        if (!uniqueItems.containsKey(itemValue)) {
          uniqueItems[itemValue] = itemDisplay;
        }
      }
    }

    // Normalize value
    String? normalizedValue;
    if (value != null &&
        value.isNotEmpty &&
        value != '00000000-0000-0000-0000-000000000000') {
      if (uniqueItems.containsKey(value)) {
        normalizedValue = value;
      } else {
        normalizedValue = null;
      }
    } else {
      normalizedValue = null;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: normalizedValue,
        decoration: InputDecoration(
          labelText:
              '${Locales.string(context, labelKey)}${required ? ' *' : ''}',
          labelStyle: TextStyle(color: kTextColor),
          border: OutlineInputBorder(
            borderRadius: appSurfaceRadius,
          ),
          filled: true,
          fillColor: kWhiteColor.withValues(alpha: 0.06),
        ),
        items: [
          DropdownMenuItem<String>(
            value: null,
            child: Text(
                '${Locales.string(context, 'select')} ${Locales.string(context, labelKey)}'),
          ),
          ...uniqueItems.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text(entry.value),
            );
          }),
        ],
        onChanged: onChanged,
        validator: required
            ? (value) {
                if (value == null || value.isEmpty) {
                  return Locales.string(context, 'field_required');
                }
                return null;
              }
            : null,
      ),
    );
  }

  // Filter matrices by product
  List<Map<String, dynamic>> _getFilteredMatrices(String? productId) {
    if (productId == null || productId.isEmpty) {
      return [];
    }

    // Find the product in items list
    Map<String, dynamic>? product;
    try {
      product = items.firstWhere(
        (item) => item['item_id'] == productId || item['itemId'] == productId,
        orElse: () => <String, dynamic>{},
      );
    } catch (e) {
      return [];
    }

    if (product == null || product.isEmpty) return [];

    // Get product's matrix ID if it has one
    final productMatrixId = product['r_item_matrix_id'] ??
        product['rItemMatrixId'] ??
        product['matrix_id'] ??
        product['matrixId'];

    if (productMatrixId == null || productMatrixId.isEmpty) {
      return [];
    }

    // Filter matrices that match the product's matrix
    return matrixes
        .where((matrix) {
          final matrixId = matrix['r_item_matrix_id'] ??
              matrix['rItemMatrixId'] ??
              matrix['matrix_id'] ??
              matrix['matrixId'];
          return matrixId == productMatrixId;
        })
        .cast<Map<String, dynamic>>()
        .toList();
  }

  Widget _buildResponsiveRow({
    required double screenWidth,
    required List<Widget> children,
    bool fullWidth = false,
  }) {
    if (fullWidth || screenWidth < 600) {
      return Column(children: children);
    }

    int columns = screenWidth > 1200 ? 3 : 2;
    List<Widget> rows = [];
    for (int i = 0; i < children.length; i += columns) {
      List<Widget> rowChildren = [];
      for (int j = 0; j < columns && i + j < children.length; j++) {
        rowChildren.add(Expanded(child: children[i + j]));
        if (j < columns - 1 && i + j < children.length - 1) {
          rowChildren.add(const SizedBox(width: 16));
        }
      }
      rows.add(Row(children: rowChildren));
      if (i + columns < children.length) {
        rows.add(const SizedBox(height: 0));
      }
    }
    return Column(children: rows);
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: appSurfaceRadius,
      ),
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Locales.string(context, title),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;

    // Get filtered matrices based on selected product
    final filteredMatrices = _getFilteredMatrices(_productId);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          isEditMode ? 'edit_composed_item' : 'create_composed_item',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(kPaddingMedium),
          children: [
            // Section 1: Core Information
            _buildSection(
              title: 'core_information',
              children: [
                _buildDropdownField(
                  labelKey: 'parent_item',
                  value: _parentItemId,
                  items: items.cast<Map<String, dynamic>>(),
                  displayKey: 'name',
                  valueKey: 'item_id',
                  onChanged: (value) => setState(() => _parentItemId = value),
                  required: true,
                ),
                _buildDropdownField(
                  labelKey: 'product',
                  value: _productId,
                  items: items.cast<Map<String, dynamic>>(),
                  displayKey: 'name',
                  valueKey: 'item_id',
                  onChanged: (value) {
                    setState(() {
                      _productId = value;
                      // Reset matrix when product changes
                      _rItemMatrixId = null;
                      _matrixCodeController.clear();
                      _matrixCodeNameController.clear();
                      _matrixSkuController.clear();
                    });
                  },
                  required: true,
                ),
                // Is must means, it wouldn't give you to sell if there is no product exist , and when you going to add the product it will return you error
                SwitchListTile(
                  title: const LocaleText('is_must'),
                  value: _isMust,
                  onChanged: (value) {
                    setState(() {
                      _isMust = value;
                    });
                  },
                ),
              ],
            ),

            // Section 2: Quantity & Measure
            _buildSection(
              title: 'quantity_and_measure',
              children: [
                _buildResponsiveRow(
                  screenWidth: screenWidth,
                  children: [
                    ReusableInput(
                      controller: _quantityController,
                      labelText: 'quantity',
                      keyboardType: TextInputType.number,
                      errorText: Locales.string(
                          context, 'quantity_must_be_greater_than_zero'),
                    ),
                    ReusableInput(
                      controller: _actualQuantityController,
                      labelText: 'actual_quantity',
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
                _buildDropdownField(
                  labelKey: 'measure',
                  value: _measureId,
                  items: measures.cast<Map<String, dynamic>>(),
                  displayKey: 'measure_unit_name',
                  valueKey: 'measure_unit_id',
                  onChanged: (value) => setState(() => _measureId = value),
                ),
              ],
            ),

            // Section 3: Matrix Information (only show if matrices available for product)
            if (filteredMatrices.isNotEmpty || _rItemMatrixId != null)
              _buildSection(
                title: 'matrix_information',
                children: [
                  _buildDropdownField(
                    labelKey: 'matrix',
                    value: _rItemMatrixId,
                    items: filteredMatrices,
                    displayKey: 'matrix_name',
                    valueKey: 'r_item_matrix_id',
                    onChanged: (value) =>
                        setState(() => _rItemMatrixId = value),
                  ),
                  _buildResponsiveRow(
                    screenWidth: screenWidth,
                    children: [
                      ReusableInput(
                        controller: _matrixCodeController,
                        labelText: 'matrix_code',
                      ),
                      ReusableInput(
                        controller: _matrixCodeNameController,
                        labelText: 'matrix_code_name',
                      ),
                    ],
                  ),
                  ReusableInput(
                    controller: _matrixSkuController,
                    labelText: 'matrix_sku',
                  ),
                ],
              ),

            // Section 4: Additional Information
            _buildSection(
              title: 'additional_information',
              children: [
                ReusableInput(
                  controller: _pluController,
                  labelText: 'plu',
                ),
              ],
            ),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveComposedItem,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: appSurfaceRadius,
                  ),
                ),
                child: _isLoading
                    ? const CupertinoActivityIndicator(color: kWhiteColor)
                    : LocaleText(
                        isEditMode ? 'update' : 'create',
                        style: const TextStyle(
                          color: kWhiteColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
