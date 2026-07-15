import 'dart:convert';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:intl/intl.dart';
import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../services/api_services.dart';
import '../../repositories/items and modifiers/items_repository.dart';
import 'order components/order_line_ingredients_selector.dart';

/// Beautiful Material Design Product Info Dialog
class ProductInfoDialog extends StatefulWidget {
  final Map<String, dynamic> item;
  final AppType? appType;

  const ProductInfoDialog({
    Key? key,
    required this.item,
    this.appType,
  }) : super(key: key);

  @override
  State<ProductInfoDialog> createState() => _ProductInfoDialogState();
}

class _ProductInfoDialogState extends State<ProductInfoDialog> {
  bool _isLoadingMatrix = false;
  List<dynamic> _balanceList = [];
  List<dynamic> _modifiers = [];
  final NumberFormat _numberFormat = NumberFormat('#,##0.00', 'es');
  bool _isLoadingImages = false;
  List<dynamic> _images = [];
  String? _imageError;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fetchBalances();
    final itemId = widget.item["item_id"] ?? widget.item["itemId"] ?? widget.item["id"];
    if (itemId != null) {
      loadModifiersForItem(itemId.toString()).then((list) {
        if (mounted) setState(() => _modifiers = list);
      });
      _loadItemImages(itemId.toString());
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetchBalances() async {
    if (_isLoadingMatrix) return;
    setState(() {
      _isLoadingMatrix = true;
    });
    try {
      final itemId =
          widget.item["item_id"] ?? widget.item["itemId"] ?? widget.item["id"];
      if (itemId != null) {
        _balanceList = await getAllInventoryBalancesByDynamicFilter(itemId);
      }
    } catch (_) {
      _balanceList = [];
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMatrix = false;
        });
      }
    }
  }

  double _asDouble(dynamic v, [double fallback = 0.0]) {
    if (v == null) return fallback;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString().trim()) ?? fallback;
  }

  Future<void> _loadItemImages(String itemId) async {
    if (_isLoadingImages) return;
    setState(() {
      _isLoadingImages = true;
      _imageError = null;
    });
    try {
      final repo = ItemRepository();
      final result = await repo.getItemImagesByItemId(itemId);
      if (!(result['isSuccessful'] == true)) {
        setState(() {
          _images = [];
          _imageError = result['message']?.toString();
        });
        return;
      }
      final data = result['data'];
      setState(() {
        _images = (data is List) ? data : <dynamic>[];
      });
    } catch (e) {
      setState(() {
        _images = [];
        _imageError = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingImages = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 900;
    final cardColor = isDark ? const Color(0xFF1D1F23) : kWhiteColor;
    final textColor = isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87);
    final dividerColor = isDark ? kGreyColor.withValues(alpha: 0.3) : kGreyColor.withValues(alpha: 0.3);

    final matrixItems = _buildMatrixItems();
    final List modifiers = _modifiers;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 8,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isWide ? 900 : 500,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with image gallery and title
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              padding: EdgeInsets.all(24),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: _buildImageGallery(item),
                  ),
                  const SizedBox(width: 20),
                  // Product Name
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item["name"] ?? "Unknown Product",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item["description"] != null &&
                            item["description"].toString().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            item["description"],
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontSize: 14,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: _buildContentLayout(
                  context,
                  isWide,
                  cardColor,
                  dividerColor,
                  textColor,
                  matrixItems,
                  modifiers,
                ),
              ),
            ),
            // Close Button
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
              ),
              child: Center(
                child: SizedBox(
                  width: 250,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      foregroundColor: kWhiteColor,
                      padding: EdgeInsets.symmetric(vertical: 20),
                      minimumSize: const Size.fromHeight(60),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: kPrimaryColor.withValues(alpha: 0.4),
                    ),
                    child: Text(
                      Locales.string(context, "Close"),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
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

  List<String> _buildMatrixItems() {
    final itemId =
        widget.item["item_id"] ?? widget.item["itemId"] ?? widget.item["id"];
    if (itemId == null) return [];
    final List<String> items = [];
    for (final matrix in matrixes) {
      final matrixItemId =
          matrix["item_id"] ?? matrix["itemId"] ?? matrix["itemID"];
      if (matrixItemId == null ||
          matrixItemId.toString() != itemId.toString()) {
        continue;
      }
      final name = matrix["matrix_atributes_name"] ??
          matrix["matrixAttributesName"] ??
          matrix["matrix_atributes"];
      if (name != null && name.toString().trim().isNotEmpty) {
        items.add(name.toString());
      }
    }
    return items;
  }

  Widget _buildContentLayout(
    BuildContext context,
    bool isWide,
    Color cardColor,
    Color dividerColor,
    Color textColor,
    List<String> matrixItems,
    List modifiers,
  ) {
    final infoContent =
        _buildInfoContent(context, cardColor, dividerColor, textColor);
    final matrixContent = matrixItems.isNotEmpty
        ? _buildMatrixPivotCard(
            context, cardColor, dividerColor, textColor, matrixItems)
        : const SizedBox.shrink();

    final bool hasModifiersFlag = modifiers.isNotEmpty;

    final modifiersContent = (hasModifiersFlag && modifiers.isNotEmpty)
        ? _buildModifiersList(
            context, cardColor, dividerColor, textColor, modifiers)
        : const SizedBox.shrink();

    if (isWide) {
      Widget? rightPane;
      if (matrixItems.isNotEmpty) {
        // When product has variants, show matrix panel on the right
        rightPane = matrixContent;
      } else if (hasModifiersFlag && modifiers.isNotEmpty) {
        // Otherwise, if it has modifiers, show them on the right
        rightPane = modifiersContent;
      }

      if (rightPane != null) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: infoContent),
            const SizedBox(width: 16),
            Expanded(child: rightPane),
          ],
        );
      }

      return infoContent;
    }

    // Narrow layout: stack sections vertically
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        infoContent,
        if (matrixItems.isNotEmpty) ...[
          const SizedBox(height: 16),
          matrixContent,
        ] else if (hasModifiersFlag && modifiers.isNotEmpty) ...[
          const SizedBox(height: 16),
          modifiersContent,
        ],
      ],
    );
  }

  Widget _buildMatrixPivotCard(
    BuildContext context,
    Color cardColor,
    Color dividerColor,
    Color textColor,
    List<String> matrixItems,
  ) {
    return _buildInfoCard(
      context,
      title: Locales.string(context, "matrixes"),
      cardColor: cardColor,
      dividerColor: dividerColor,
      children: [
        if (_isLoadingMatrix)
          const Center(child: CircularProgressIndicator())
        else if (matrixItems.isEmpty)
          Text(
            Locales.string(context, "no_data"),
            style: TextStyle(
              fontSize: 13,
              color: textColor.withValues(alpha: 0.7),
            ),
          )
        else
          _buildMatrixPivotGrid(context),
      ],
    );
  }

  String? _matrixAttributeId(Map attr) {
    final value = attr["matrixAttributesId"] ??
        attr["matrix_atributes_id"] ??
        attr["matrix_attributes_id"];
    return value?.toString();
  }

  String? _matrixAttributeType(Map attr) {
    final value = attr["matrixAttributesType"] ??
        attr["matrix_atributes_type"] ??
        attr["matrix_attributes_type"];
    return value?.toString();
  }

  String? _matrixAttributeName(Map attr) {
    final value = attr["matrixAttributesName"] ??
        attr["matrix_atributes_name"] ??
        attr["matrix_attributes_name"];
    return value?.toString();
  }

  List<Map> _getAttributesFromMatrix(Map matrix) {
    final attrsStr = matrix["matrix_atributes"];
    if (attrsStr == null ||
        attrsStr.toString().isEmpty ||
        attrsStr.toString().toLowerCase() == "null") {
      return [];
    }

    final attrIds = attrsStr.toString().split(",").map((s) => s.trim()).toList();
    final List<Map> attributes = [];

    for (var id in attrIds) {
      if (id.isEmpty) continue;
      try {
        final attr = matrixAttributes.firstWhere(
          (ma) {
            final maId = _matrixAttributeId(ma);
            return maId != null && maId.trim() == id.trim();
          },
          orElse: () => <String, dynamic>{},
        );
        if (attr.isNotEmpty) {
          attributes.add(attr);
        }
      } catch (_) {}
    }

    return attributes;
  }

  String? _getMatrixIdFromMatrix(Map matrix) {
    final value = matrix["r_item_matrix_id"] ??
        matrix["rItemMatrixId"] ??
        matrix["item_matrix_id"] ??
        matrix["itemMatrixId"] ??
        matrix["itemMatrixID"];
    return value?.toString();
  }

  String? _getMatrixIdFromBalance(Map balance) {
    final value = balance["itemMatrixId"] ??
        balance["item_matrix_id"] ??
        balance["itemMatrixID"] ??
        balance["r_item_matrix_id"] ??
        balance["rItemMatrixId"];
    return value?.toString();
  }

  bool _matchesBalanceFilters(Map balance) {
    final itemId =
        balance["itemId"] ?? balance["item_id"] ?? balance["itemID"];
    final targetItemId =
        widget.item["item_id"] ?? widget.item["itemId"] ?? widget.item["id"];
    if (itemId != null &&
        targetItemId != null &&
        itemId.toString() != targetItemId.toString()) {
      return false;
    }

    final balanceBranchId = balance["branchId"] ?? balance["branch_id"];
    if (balanceBranchId != null &&
        branchId.isNotEmpty &&
        balanceBranchId.toString() != branchId.toString()) {
      return false;
    }

    final invIdKey = balance["inventoryListId"] ??
        balance["inventory_list_id"] ??
        balance["inventoryListID"];
    if (selectedInventory?["inventoryListId"] != null) {
      if (invIdKey != null &&
          invIdKey.toString() !=
              selectedInventory?["inventoryListId"].toString()) {
        return false;
      }
    }

    return true;
  }

  String _resolveXAxisType(List<Map> allAttributes) {
    final adminValue = getLocalAdministrationByName(matrixXAtributeKey)?[
            "administrationValue"]
        ?.toString()
        .toLowerCase();
    final availableTypes = allAttributes
        .map((a) => (_matrixAttributeType(a) ?? '').toLowerCase())
        .where((t) => t.isNotEmpty)
        .toSet();

    if (adminValue == "color" || adminValue == "size") {
      if (availableTypes.contains(adminValue)) return adminValue!;
    }

    if (availableTypes.contains("color")) return "color";
    if (availableTypes.contains("size")) return "size";
    return availableTypes.isNotEmpty ? availableTypes.first : "color";
  }

  Widget _buildMatrixPivotGrid(BuildContext context) {
    final itemId =
        widget.item["item_id"] ?? widget.item["itemId"] ?? widget.item["id"];
    final itemMatrices = matrixes.where((matrix) {
      final matrixItemId =
          matrix["item_id"] ?? matrix["itemId"] ?? matrix["itemID"];
      return matrixItemId != null &&
          itemId != null &&
          matrixItemId.toString() == itemId.toString();
    }).toList();

    if (itemMatrices.isEmpty) {
      return Text(Locales.string(context, "no_data"));
    }

    final List<Map> filteredBalances = _balanceList
        .where((b) => b is Map && _matchesBalanceFilters(b))
        .map<Map>((b) => b as Map)
        .toList();

    final List<Map> allAttributes = [];
    for (final matrix in itemMatrices) {
      allAttributes.addAll(_getAttributesFromMatrix(matrix));
    }

    final xAxisType = _resolveXAxisType(allAttributes);

    final Set<String> columnHeaders = {};
    final Map<String, Map<String, double>> rowToColumns = {};
    final Map<String, double> columnTotals = {};

    for (final matrix in itemMatrices) {
      final attributes = _getAttributesFromMatrix(matrix);
      if (attributes.isEmpty) continue;

      final xAttr = attributes.firstWhere(
        (a) => (_matrixAttributeType(a) ?? '').toLowerCase() == xAxisType,
        orElse: () => <String, dynamic>{},
      );
      final xHeader = _matrixAttributeName(xAttr) ?? '';
      if (xHeader.isEmpty) continue;

      final rowKey = attributes
          .where((a) =>
              (_matrixAttributeType(a) ?? '').toLowerCase() != xAxisType)
          .map((a) => _matrixAttributeName(a) ?? '')
          .where((n) => n.isNotEmpty)
          .join(", ");

      final matrixId = _getMatrixIdFromMatrix(matrix);
      double balance = 0.0;
      for (final bal in filteredBalances) {
        final balId = _getMatrixIdFromBalance(bal);
        if (balId != null && balId == matrixId) {
          final value = bal["balance"];
          if (value is num) {
            balance += value.toDouble();
          } else if (value is String) {
            balance += double.tryParse(value) ?? 0.0;
          }
        }
      }

      columnHeaders.add(xHeader);
      final resolvedRowKey = rowKey.isNotEmpty ? rowKey : xHeader;
      rowToColumns.putIfAbsent(resolvedRowKey, () => {});
      rowToColumns[resolvedRowKey]![xHeader] = balance;
      columnTotals[xHeader] = (columnTotals[xHeader] ?? 0.0) + balance;
    }

    final headers = columnHeaders.toList()..sort();
    final rowKeys = rowToColumns.keys.toList()..sort();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(kBlackColor),
        columns: [
          DataColumn(
            label: Text(
              Locales.string(context, "matrix"),
              style: textNormalWhiteStyle.copyWith(fontSize: 12),
            ),
          ),
          ...headers.map(
            (h) => DataColumn(
              label: Text(
                h,
                style: textNormalWhiteStyle.copyWith(fontSize: 12),
              ),
              numeric: true,
            ),
          ),
          DataColumn(
            label: Text(
              Locales.string(context, "grand_total"),
              style: textNormalWhiteStyle.copyWith(fontSize: 12),
            ),
            numeric: true,
          ),
        ],
        rows: [
          ...rowKeys.map((rowKey) {
            double rowTotal = 0.0;
            final cells = [
              DataCell(
                  Text(rowKey, style: textNormalStyle.copyWith(fontSize: textSmallStyle.fontSize))),
              ...headers.map((h) {
                final value = rowToColumns[rowKey]?[h] ?? 0.0;
                rowTotal += value;
                return DataCell(Text(
                  value != 0.0 ? _numberFormat.format(value) : "0",
                  style: textNormalStyle.copyWith(fontSize: textSmallStyle.fontSize),
                  textAlign: TextAlign.center,
                ));
              }),
              DataCell(Text(
                rowTotal != 0.0 ? _numberFormat.format(rowTotal) : "0",
                style: textNormalStyle.copyWith(fontSize: textSmallStyle.fontSize),
                textAlign: TextAlign.center,
              )),
            ];
            return DataRow(cells: cells);
          }),
          DataRow(
            color: MaterialStateProperty.resolveWith((states) {
              return kGreyColor.withValues(alpha: 0.8);
            }),
            cells: [
              DataCell(
                Text(
                  Locales.string(context, "grand_total"),
                  style: textNormalWhiteStyle.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ...headers.map((h) {
                final total = columnTotals[h] ?? 0.0;
                return DataCell(
                  Text(
                    total != 0.0 ? _numberFormat.format(total) : "0",
                    style: textNormalWhiteStyle.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              }),
              DataCell(
                Text(
                  _numberFormat.format(
                    columnTotals.values.fold<double>(
                        0.0, (sum, v) => sum + v),
                  ),
                  style: textNormalWhiteStyle.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModifiersList(
    BuildContext context,
    Color cardColor,
    Color dividerColor,
    Color textColor,
    List modifiers,
  ) {
    final showPrices =
        getLocalAdministrationByName(showModifiersWithPriceKey)?["value"] ==
            "true";

    List<Widget> children;
    if (modifiers.isEmpty) {
      children = [
        Text(
          Locales.string(context, "no_data"),
          style: TextStyle(
            fontSize: 13,
            color: textColor.withValues(alpha: 0.7),
          ),
        ),
      ];
    } else {
      children = [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: modifiers.map<Widget>((m) {
            final Map data =
                m is Map ? m : <String, dynamic>{};
            final name = (data["name"] ??
                    data["modifier_name"] ??
                    data["product_name"] ??
                    "")
                .toString();
            final priceValue = getDisplayPriceForItem(Map<String, dynamic>.from(data));
            final showPrice = showPrices && priceValue > 0;
            final imageBase64 = data["image"];
            final hasImage = imageBase64 != null &&
                imageBase64.toString().trim().isNotEmpty;

            return Container(
              width: 200,
              padding: EdgeInsets.all(kPaddingSmall),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).colorScheme.surfaceContainerHighest : kGreyColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: dividerColor.withValues(alpha: 0.7),
                ),
                boxShadow: [
                  BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (hasImage)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.memory(
                        base64Decode(imageBase64.toString()),
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 40,
                          height: 40,
                          color: kGreyColor.withValues(alpha: 0.2),
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 18,
                            color: kGreyColor,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                      ),
                      child: Icon(
                        Icons.tune,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        if (showPrice) ...[
                          const SizedBox(height: 2),
                          Text(
                            doFormat(priceValue),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: kPrimaryColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ];
    }

    return _buildInfoCard(
      context,
      title: Locales.string(context, "modifiers"),
      children: children,
      cardColor: cardColor,
      dividerColor: dividerColor,
    );
  }

  List<Widget> _buildProductDetailRows(
    BuildContext context,
    Map<String, dynamic> item,
    Color textColor,
  ) {
    final rows = <Widget>[];

    String? desc = item['description']?.toString().trim();
    if (desc == null || desc.isEmpty) {
      final pd = item['product_description']?.toString().trim();
      if (pd != null && pd.isNotEmpty) desc = pd;
    }
    if (desc != null && desc.isNotEmpty) {
      rows.add(
        _buildInfoRow(
          context,
          Locales.string(context, 'description'),
          desc,
          textColor,
        ),
      );
    }

    final mv = item['matrix_variant']?.toString().trim();
    if (mv != null && mv.isNotEmpty) {
      rows.add(
        _buildInfoRow(
          context,
          Locales.string(context, 'matrix'),
          mv,
          textColor,
        ),
      );
    }

    final cid =
        (item['item_id'] ?? item['itemId'] ?? item['id'])?.toString().trim();
    if (cid != null && cid.isNotEmpty && cid != nullId) {
      rows.add(
        _buildInfoRow(
          context,
          Locales.string(context, 'id'),
          cid,
          textColor,
        ),
      );
    }

    if (item['upc_sku'] != null && item['upc_sku'].toString().isNotEmpty) {
      rows.add(
        _buildInfoRow(
          context,
          Locales.string(context, 'sku'),
          item['upc_sku'].toString(),
          textColor,
        ),
      );
    }
    if (item['plu'] != null && item['plu'].toString().isNotEmpty) {
      rows.add(
        _buildInfoRow(
          context,
          Locales.string(context, 'plu'),
          item['plu'].toString(),
          textColor,
        ),
      );
    }
    if (widget.appType != AppType.Waiter &&
        item['barcode'] != null &&
        item['barcode'].toString().isNotEmpty) {
      rows.add(
        _buildInfoRow(
          context,
          Locales.string(context, 'Barcode'),
          item['barcode'].toString(),
          textColor,
        ),
      );
    }
    if (item['manufacturer'] != null &&
        item['manufacturer'].toString().isNotEmpty) {
      rows.add(
        _buildInfoRow(
          context,
          Locales.string(context, 'manufacturer'),
          item['manufacturer'].toString(),
          textColor,
        ),
      );
    }
    if (item['group_name'] != null &&
        item['group_name'].toString().isNotEmpty) {
      rows.add(
        _buildInfoRow(
          context,
          Locales.string(context, 'group'),
          item['group_name'].toString(),
          textColor,
        ),
      );
    }

    if (rows.isEmpty) {
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: Text(
            Locales.string(context, 'no_extra_catalog_info'),
            style: TextStyle(
              fontSize: 13,
              color: textColor.withValues(alpha: 0.65),
            ),
          ),
        ),
      );
    }

    return rows;
  }

  Widget _buildInfoContent(
    BuildContext context,
    Color cardColor,
    Color dividerColor,
    Color textColor,
  ) {
    final item = widget.item;
    final ingredientsList = parseIngredients(item["ingredients"]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ingredients Section (supports comma- or semicolon-separated)
        if (ingredientsList.isNotEmpty) ...[
          _buildSectionTitle(
              Locales.string(context, "ingredients"), textColor),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ingredientsList
                .map<Widget>((ingredient) {
              return Chip(
                label: Text(
                  ingredient,
                  style: const TextStyle(fontSize: 12),
                ),
                backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
                labelStyle: TextStyle(color: kPrimaryColor),
                padding: EdgeInsets.symmetric(
                    horizontal: kPaddingSmall, vertical: 4),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
        ],

        // Price Information Card (one price row based on showPriceWithTaxKey)
        _buildInfoCard(
          context,
          title: Locales.string(context, "price_information"),
          children: [
            _buildInfoRow(
              context,
              getLocalAdministrationByName(showPriceWithTaxKey)?["administrationValue"]?.toString().toLowerCase() == "true"
                  ? Locales.string(context, "price_with_tax")
                  : Locales.string(context, "Price"),
              doFormat(getDisplayPriceForItem(item)),
              textColor,
              isHighlight: true,
            ),
            _buildInfoRow(
              context,
              Locales.string(context, "Tax"),
              doFormat(_asDouble(item["tax"])),
              textColor,
            ),
          ],
          cardColor: cardColor,
          dividerColor: dividerColor,
        ),

        const SizedBox(height: 16),

        // Product Details Card (description / matrix / catalog id + catalog fields)
        _buildInfoCard(
          context,
          title: Locales.string(context, "product_details"),
          children: _buildProductDetailRows(context, item, textColor),
          cardColor: cardColor,
          dividerColor: dividerColor,
        ),

        // Inventory Information (if available)
        if (item["stockmin"] != null || item["stockmax"] != null) ...[
          const SizedBox(height: 16),
          _buildInfoCard(
            context,
            title: Locales.string(context, "inventory"),
            children: [
              if (item["stockmin"] != null)
                _buildInfoRow(
                  context,
                  Locales.string(context, "min_stock"),
                  item["stockmin"].toString(),
                  textColor,
                ),
              if (item["stockmax"] != null)
                _buildInfoRow(
                  context,
                  Locales.string(context, "max_stock"),
                  item["stockmax"].toString(),
                  textColor,
                ),
            ],
            cardColor: cardColor,
            dividerColor: dividerColor,
          ),
        ],
      ],
    );
  }

  Widget _buildImageGallery(Map<String, dynamic> item) {
    final theme = Theme.of(context);
    final hasApiImages = _images.isNotEmpty;

    Widget buildSingleImage(String base64) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.memory(
          base64Decode(base64),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: kGreyColor.withValues(alpha: 0.3),
              child: const Icon(Icons.image_not_supported, color: kGreyColor),
            );
          },
        ),
      );
    }

    // Fallback to existing single image if gallery is empty.
    if (!hasApiImages) {
      final base64 = item["item_image"]?.toString();
      if (base64 != null && base64.isNotEmpty) {
        return Container(
          height: 110,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kWhiteColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: kBlackColor.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: buildSingleImage(base64),
        );
      }

      return Container(
        height: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: kWhiteColor.withValues(alpha: 0.2),
          border: Border.all(color: kWhiteColor, width: 2),
        ),
        child: const Icon(
          Icons.inventory_2,
          color: kWhiteColor,
          size: 40,
        ),
      );
    }

    return SizedBox(
      height: 110,
      child: Column(
        children: [
          // Main carousel
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: kWhiteColor.withValues(alpha: 0.7),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 8),
                  ),
                ],
                gradient: LinearGradient(
                  colors: [
                    kWhiteColor.withValues(alpha: 0.15),
                    kWhiteColor.withValues(alpha: 0.03),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _images.length,
                  itemBuilder: (context, index) {
                    final img = _images[index];
                    final base64 = (img is Map
                            ? (img["image"] ??
                                img["item_image"] ??
                                img["imageBase64"] ??
                                img["image_base64"])
                            : img)
                        ?.toString();
                    if (base64 == null || base64.isEmpty) {
                      return Container(
                        color: kGreyColor.withValues(alpha: 0.3),
                        child: const Icon(Icons.image_not_supported,
                            color: kGreyColor),
                      );
                    }
                    return buildSingleImage(base64);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Futuristic dots / thumbnails
          SizedBox(
            height: 18,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_images.length, (index) {
                return AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, child) {
                    double selectedIndex = 0;
                    if (_pageController.hasClients &&
                        _pageController.page != null) {
                      selectedIndex = _pageController.page!;
                    }
                    final isActive =
                        (selectedIndex.round().clamp(0, _images.length - 1) ==
                            index);
                    final baseColor = theme.colorScheme.secondary;
                    return GestureDetector(
                      onTap: () {
                        _pageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: EdgeInsets.symmetric(horizontal: 3),
                        width: isActive ? 14 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: isActive
                              ? LinearGradient(
                                  colors: [
                                    baseColor,
                                    baseColor.withValues(alpha: 0.2),
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                )
                              : null,
                          color: isActive
                              ? baseColor
                              : kWhiteColor.withValues(alpha: 0.5),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: baseColor.withValues(alpha: 0.7),
                                    blurRadius: 8,
                                    offset: const Offset(0, 0),
                                  ),
                                ]
                              : [],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required List<Widget> children,
    required Color cardColor,
    required Color dividerColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: dividerColor,
          width: 1,
        ),
      ),
      padding: EdgeInsets.all(kPaddingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    Color textColor, {
    bool isHighlight = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: textColor.withValues(alpha: 0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                color: isHighlight ? kPrimaryColor : textColor,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper function to show the product info dialog
Future<void> showProductInfoDialog(
  BuildContext context,
  Map<String, dynamic> item, {
  AppType? appType,
}) {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) => ProductInfoDialog(
      item: item,
      appType: appType,
    ),
  );
}
