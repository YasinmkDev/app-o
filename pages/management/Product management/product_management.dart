import 'dart:collection';
import 'package:resturantpos/constants.dart';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/management/Product%20management/add_product.dart';
import 'package:resturantpos/pages/management/Product%20management/add_modifier.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../../../constants.dart';
import '../../../data/product_management_data_source.dart';
import '../../../global/global_functions.dart';
import '../../../models/item.dart';
import '../../../repositories/modifiers_repository.dart';
import '../../../widgets/components/data_grid_component.dart';
import '../../../widgets/product_card.dart';

class ProductsManagement extends StatefulWidget {
  const ProductsManagement({
    Key? key,
  }) : super(key: key);
  @override
  State<ProductsManagement> createState() => _ProductsManagementState();
}

class _ProductsManagementState extends State<ProductsManagement> {
  int offset = 0;
  List posItems = [];
  final scrollController = ScrollController();
  final txtSearch = TextEditingController();
  bool _showTable = false;
  Map<String, dynamic>? _selectedProduct;
  final ScrollController _dataGridScrollController = ScrollController();
  final DataGridController _dataGridController = DataGridController();
  // bool isLoadingMore = false;
  // bool isLoading = true;
  @override
  void initState() {
    super.initState();
    fetchItems();
    _ensureModifierGroupsForTitles();
  }

  /// Branch catalog gives real `modifier_group_name` when item payloads omit it.
  Future<void> _ensureModifierGroupsForTitles() async {
    if (modifierGroups.isNotEmpty) return;
    if (branchId.trim().isEmpty) return;
    try {
      modifierGroups = await ModifiersRepository().getAllModifierGroups();
      if (mounted) setState(() {});
    } catch (_) {}
  }

  void fetchItems() {
    posItems = List<dynamic>.from(items);
    if (mounted) setState(() {});
  }

  bool get _useMatrixEnabled =>
      getLocalAdministrationByName(useMatrixKey)?["administrationValue"] ==
      "true";

  bool get _showModifiersWithPrice =>
      getLocalAdministrationByName(showModifiersWithPriceKey)?["value"] ==
      "true";

  void _onProductSelected(Map<String, dynamic> item) {
    final screenWidth = MediaQuery.of(context).size.width;
    _ensureModifierGroupsForTitles();
    setState(() {
      _selectedProduct = item;
    });
    if (screenWidth < 600) {
      _showProductDetailsSheet(item);
    }
  }

  void _showProductDetailsSheet(Map<String, dynamic> item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kTransparentColor,
      builder: (ctx) {
        final screenHeight = MediaQuery.of(ctx).size.height;
        final height = (screenHeight * 0.6).clamp(320.0, screenHeight * 0.9);
        return Container(
          height: height,
          decoration: BoxDecoration(
            color: Theme.of(ctx).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
            ),
            boxShadow: [
              BoxShadow(
                color: kBlackColor.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: _buildProductDetailsPanel(ctx, item, isCompact: true),
        );
      },
    );
  }

  String _modifierName(dynamic modifier) {
    if (modifier is Map) {
      return (modifier["name"] ??
              modifier["modifier_name"] ??
              modifier["modifierName"] ??
              modifier["product_name"] ??
              modifier["productName"] ??
              "")
          .toString();
    }
    return modifier?.toString() ?? "";
  }

  Widget _buildModifierCard(BuildContext context, Map modifier) {
    final name = _modifierName(modifier);
    final priceValue = (modifier["price"] ?? 0) is num
        ? (modifier["price"] as num).toDouble()
        : double.tryParse((modifier["price"] ?? "").toString()) ?? 0.0;
    final showPrice =
        _showModifiersWithPrice && priceValue > 0;
    final imageBase64 = modifier["image"];
    final hasImage = imageBase64 != null &&
        imageBase64.toString().trim().isNotEmpty;

    return Material(
      elevation: 1.5,
      borderRadius: BorderRadius.circular(10),
      color: Theme.of(context).cardColor,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: kGreyColor.withValues(alpha: 0.18),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (hasImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.memory(
                    base64Decode(imageBase64.toString()),
                    width: 42,
                    height: 42,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 42,
                      height: 42,
                      color: kGreyColor.withValues(alpha: 0.2),
                      child: const Icon(
                        Icons.image_not_supported,
                        size: 20,
                        color: kGreyColor,
                      ),
                    ),
                  ),
                )
              else
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: kGreyColor.withValues(alpha: 0.9)?.withValues(alpha: 0.3),
                  ),
                  child: Icon(
                    Icons.tune,
                    size: 18,
                    color: kWhiteColor.withValues(alpha: 0.70),
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (showPrice) ...[
                      const SizedBox(height: 2),
                      Text(
                        doFormat(priceValue),
                        style: TextStyle(
                          fontSize: 10.5,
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
        ),
      ),
    );
  }

  /// Preserves API order: first occurrence of a group id defines group order.
  LinkedHashMap<String, List<Map<String, dynamic>>> _modifiersByGroup(
      List<dynamic> modifiers) {
    final map = LinkedHashMap<String, List<Map<String, dynamic>>>();
    for (final e in modifiers) {
      if (e is! Map) continue;
      final m = Map<String, dynamic>.from(e);
      final rawId = m['modifier_group_id'] ?? m['modifierGroupId'];
      var key = rawId?.toString().trim() ?? '';
      if (key.isEmpty) key = '__ungrouped__';
      map.putIfAbsent(key, () => <Map<String, dynamic>>[]).add(m);
    }
    return map;
  }

  static String _trimStr(dynamic v) {
    if (v == null) return '';
    return v.toString().trim();
  }

  /// Compare GUIDs case-insensitively and ignoring `{}` / optional dashes.
  static String _canonicalModifierGroupId(String raw) {
    return raw.replaceAll(RegExp(r'[{}]'), '').replaceAll('-', '').toLowerCase();
  }

  static bool _sameModifierGroupId(String a, String b) {
    final ta = a.trim();
    final tb = b.trim();
    if (ta.isEmpty || tb.isEmpty) return false;
    if (ta == tb) return true;
    return _canonicalModifierGroupId(ta) == _canonicalModifierGroupId(tb);
  }

  static String _groupNameOnModifier(Map<String, dynamic> m) {
    for (final key in [
      'modifier_group_name',
      'modifierGroupName',
      'modifier_group_Name',
      'group_name',
      'groupName',
    ]) {
      final s = _trimStr(m[key]);
      if (s.isNotEmpty) return s;
    }
    return '';
  }

  static String? _groupNameFromCatalog(String groupId) {
    for (final g in modifierGroups) {
      if (g is! Map) continue;
      final gm = Map<String, dynamic>.from(g);
      final idCandidates = <dynamic>[
        gm['modifier_group_id'],
        gm['modifierGroupId'],
        gm['id'],
        gm['modifier_groupId'],
      ];
      var match = false;
      for (final c in idCandidates) {
        if (c == null) continue;
        if (_sameModifierGroupId(c.toString(), groupId)) {
          match = true;
          break;
        }
      }
      if (!match) continue;
      for (final nk in [
        'modifier_group_name',
        'modifierGroupName',
        'name',
        'groupName',
        'title',
        'description',
      ]) {
        final s = _trimStr(gm[nk]);
        if (s.isNotEmpty) return s;
      }
    }
    return null;
  }

  static String? _groupNameFromAllModifiersList(String groupId) {
    for (final m in allModifiers) {
      if (m is! Map) continue;
      final mm = Map<String, dynamic>.from(m);
      final gid = mm['modifier_group_id'] ?? mm['modifierGroupId'];
      if (gid == null) continue;
      if (!_sameModifierGroupId(gid.toString(), groupId)) continue;
      final n = _groupNameOnModifier(mm);
      if (n.isNotEmpty) return n;
    }
    return null;
  }

  String _titleForModifierGroup(
    BuildContext context,
    String groupId,
    List<Map<String, dynamic>> mods,
  ) {
    if (groupId == '__ungrouped__') {
      return Locales.string(context, 'modifiers');
    }
    for (final m in mods) {
      final n = _groupNameOnModifier(m);
      if (n.isNotEmpty) return n;
    }
    final fromCatalog = _groupNameFromCatalog(groupId);
    if (fromCatalog != null) return fromCatalog;
    final fromAll = _groupNameFromAllModifiersList(groupId);
    if (fromAll != null) return fromAll;
    return Locales.string(context, 'group');
  }

  Widget _buildModifiersGrid(
    BuildContext context,
    List<Map<String, dynamic>> mods,
    bool isCompact,
    double maxWidth,
  ) {
    int crossAxisCount;
    if (maxWidth >= 900) {
      crossAxisCount = 5;
    } else if (maxWidth >= 700) {
      crossAxisCount = 4;
    } else if (maxWidth >= 500) {
      crossAxisCount = 3;
    } else if (maxWidth >= 320) {
      crossAxisCount = 2;
    } else {
      crossAxisCount = 1;
    }
    final aspectRatio = isCompact ? 1.6 : 1.4;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: aspectRatio,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: mods.length,
      itemBuilder: (context, index) {
        return _buildModifierCard(context, mods[index]);
      },
    );
  }

  Widget _buildModifierGroupSection(
    BuildContext context, {
    required String title,
    required List<Map<String, dynamic>> mods,
    required bool isCompact,
    required bool showGroupChrome,
  }) {
    final cs = Theme.of(context).colorScheme;

    final grid = LayoutBuilder(
      builder: (context, constraints) {
        return _buildModifiersGrid(
          context,
          mods,
          isCompact,
          constraints.maxWidth,
        );
      },
    );

    if (!showGroupChrome) {
      return grid;
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: appSurfaceRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cs.primaryContainer.withValues(alpha: 0.22),
            cs.surfaceContainerHighest.withValues(alpha: 0.55),
          ],
        ),
        border: Border.all(
          color: cs.outline.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.folder_special_outlined,
                  size: 18,
                  color: cs.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: cs.onSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            grid,
          ],
        ),
      ),
    );
  }

  List<Widget> _buildModifierGroupsContent(
    BuildContext context,
    List<dynamic> modifiers, {
    required bool isCompact,
  }) {
    final normalized = <Map<String, dynamic>>[];
    for (final e in modifiers) {
      if (e is Map) {
        normalized.add(Map<String, dynamic>.from(e));
      }
    }
    if (normalized.isEmpty) return [];

    final byGroup = _modifiersByGroup(normalized);
    final entries = byGroup.entries.toList();
    final showGroupChrome = entries.length > 1;

    final widgets = <Widget>[];
    for (var i = 0; i < entries.length; i++) {
      final e = entries[i];
      final title = _titleForModifierGroup(context, e.key, e.value);
      widgets.add(
        Padding(
          padding: EdgeInsets.only(bottom: i < entries.length - 1 ? 12 : 0),
          child: _buildModifierGroupSection(
            context,
            title: title,
            mods: e.value,
            isCompact: isCompact,
            showGroupChrome: showGroupChrome,
          ),
        ),
      );
    }
    return widgets;
  }

  List _getProductMatrices(Map<String, dynamic> item) {
    final embedded = item["matrixes"] ?? item["matrices"];
    if (embedded is List && embedded.isNotEmpty) {
      return embedded;
    }
    String? normalizeId(dynamic value) {
      if (value == null) return null;
      final text = value.toString().trim();
      if (text.isEmpty) return null;
      const zeroGuid = "00000000-0000-0000-0000-000000000000";
      if (text == zeroGuid) return null;
      return text;
    }

    final productMatrixId = normalizeId(item["r_item_matrix_id"]) ??
        normalizeId(item["rItemMatrixId"]) ??
        normalizeId(item["item_matrix_id"]) ??
        normalizeId(item["itemMatrixId"]) ??
        normalizeId(item["matrix_id"]) ??
        normalizeId(item["matrixId"]);

    if (productMatrixId != null) {
      return matrixes.where((matrix) {
        final matrixId = normalizeId(matrix["r_item_matrix_id"]) ??
            normalizeId(matrix["rItemMatrixId"]) ??
            normalizeId(matrix["item_matrix_id"]) ??
            normalizeId(matrix["itemMatrixId"]) ??
            normalizeId(matrix["matrix_id"]) ??
            normalizeId(matrix["matrixId"]);
        return matrixId == productMatrixId;
      }).toList();
    }

    final itemId = normalizeId(item["item_id"]) ??
        normalizeId(item["itemId"]) ??
        normalizeId(item["id"]);
    if (itemId == null) return [];
    return matrixes.where((matrix) {
      final matrixItemId =
          normalizeId(matrix["item_id"]) ?? normalizeId(matrix["itemId"]);
      return matrixItemId == itemId;
    }).toList();
  }

  Widget _buildProductDetailsPanel(BuildContext context,
      Map<String, dynamic> item,
      {required bool isCompact}) {
    final itemId = (item["item_id"] ?? item["itemId"] ?? item["id"])?.toString();
    if (itemId != null && !modifiersCacheByItemId.containsKey(itemId)) {
      loadModifiersForItem(itemId).then((_) {
        if (mounted) setState(() {});
      });
    }
    final embeddedModifiers = item["modifiers"] ?? item["Modifiers"];
    final embeddedList =
        (embeddedModifiers is List) ? List<dynamic>.from(embeddedModifiers) : <dynamic>[];
    final cached = getModifiersForItem(itemId);
    final modifiers = cached.isNotEmpty ? cached : embeddedList;
    final matrices = _useMatrixEnabled ? _getProductMatrices(item) : [];
    final name = item["name"]?.toString() ?? "";
    final barcode = item["barcode"]?.toString() ?? "";
    final price = item["price"];
    final priceText = price is num ? price.toStringAsFixed(2) : "";
    final hasModifiersFlag =
        (item["hasModifiers"] == true) || (item["has_modifiers"] == true);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name.isNotEmpty
                      ? name
                      : Locales.string(context, "product_details"),
                  style: TextStyle(
                    fontSize: isCompact ? 16 : 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: Locales.string(context, "edit"),
                onPressed: () {
                  Navigator.push(
                    context,
                    CupertinoPageRoute(
                      builder: (_) => AddProduct(
                        product: Product.fromJson(item),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          if (barcode.isNotEmpty)
            Text(
              barcode,
              style: TextStyle(
                color: kGreyColor.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
          if (priceText.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                "$priceText USD",
                style: TextStyle(
                  color: kPrimaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          const SizedBox(height: 14),
          if (modifiers.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      Locales.string(context, "modifiers"),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    IconButton(
                      tooltip: Locales.string(context, "add_modifier"),
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      onPressed: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (_) => AddModifierPage(
                              initialProduct: item,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ..._buildModifierGroupsContent(
                  context,
                  modifiers,
                  isCompact: isCompact,
                ),
              ],
            ),
          if (modifiers.isEmpty && hasModifiersFlag) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Text(
                  Locales.string(context, "loading"),
                  style: TextStyle(
                    fontSize: 12,
                    color: kGreyColor.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          if (_useMatrixEnabled && matrices.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kGreyColor.withValues(alpha: 0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Locales.string(context, "matrixes"),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final maxListHeight = constraints.maxHeight.isFinite
                          ? constraints.maxHeight - 32
                          : 220.0;
                      return ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: maxListHeight.clamp(120.0, 260.0),
                        ),
                        child: ListView.separated(
                          itemCount: matrices.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 12),
                          itemBuilder: (context, index) {
                            final matrix = matrices[index];
                            final matrixName =
                                matrix["matrix_atributes_name"] ??
                                    matrix["matrixAttributesName"] ??
                                    matrix["matrix_attributes_name"] ??
                                    "";
                            final matrixSku = matrix["matrix_sku"] ??
                                matrix["matrixSku"] ??
                                "";
                            final matrixBarcode =
                                matrix["matrix_barcode"] ??
                                    matrix["matrixBarcode"] ??
                                    "";
                            return Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    matrixName.toString(),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                if (matrixSku.toString().isNotEmpty)
                                  Padding(
                                    padding: EdgeInsets.only(left: 8),
                                    child: Text(
                                      matrixSku.toString(),
                                      style: TextStyle(
                                        fontSize: textSmallStyle.fontSize,
                                        color: kGreyColor.withValues(alpha: 0.6),
                                      ),
                                    ),
                                  ),
                                if (matrixBarcode.toString().isNotEmpty)
                                  Padding(
                                    padding: EdgeInsets.only(left: 8),
                                    child: Text(
                                      matrixBarcode.toString(),
                                      style: TextStyle(
                                        fontSize: textSmallStyle.fontSize,
                                        color: kGreyColor.withValues(alpha: 0.6),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
          ],
        ),
      ),
    );
  }

  // void scrollListener() async {
  //   if (isLoadingMore) return;
  //   if (scrollController.position.pixels ==
  //       scrollController.position.maxScrollExtent) {
  //     offset += 30;
  //     setState(() {
  //       isLoadingMore = true;
  //     });
  //     await fetchItems();
  //     setState(() {
  //       isLoadingMore = false;
  //     });
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final showSidePanel = screenWidth >= 900;

    return Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AddProduct()))
                .then((_) {
              // Add flow merges the new row into global [items] from the API response (addProductProvider).
              if (!mounted) return;
              fetchItems();
            });
          },
          child: Icon(
            Icons.add,
            color: kWhiteColor,
          ),
        ),
        body: Column(
          children: [
            // Search Bar Only
            Padding(
              padding: EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoTextField(
                      onChanged: (String v) {
                        final q = v.toLowerCase();
                        if (v.isEmpty) {
                          posItems = List<dynamic>.from(items);
                        } else {
                          posItems = items
                              .where((item) =>
                                  item["name"]
                                      .toString()
                                      .toLowerCase()
                                      .contains(q) ||
                                  item["barcode"]
                                      .toString()
                                      .toLowerCase()
                                      .contains(q))
                              .toList();
                        }
                        setState(() {});
                      },
                      padding: paddingBy10,
                      prefix: const Padding(
                        padding: EdgeInsets.only(left: 8.0),
                        child: Icon(
                          Icons.search,
                          color: kGreyColor,
                        ),
                      ),
                      decoration: BoxDecoration(
                          borderRadius: roundedRadiusBy30,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? kGreyColor.withValues(alpha: 0.8)
                              : kWhiteColor,
                          border: Border.all(
                            color: kGreyColor.withValues(alpha: 0.3),
                          )),
                      placeholderStyle: const TextStyle(
                        fontSize: 14,
                        color: kGreyColor,
                      ),
                      placeholder: Locales.string(context, 'Name OR Barcode'),
                      controller: txtSearch,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: _showTable
                        ? Locales.string(context, 'View as cards')
                        : Locales.string(context, 'View as table'),
                    child: InkWell(
                      borderRadius: appSurfaceRadius,
                      onTap: () {
                        setState(() {
                          _showTable = !_showTable;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.all(kPaddingSmall),
                        decoration: BoxDecoration(
                          color: kPrimaryColor,
                          borderRadius: appSurfaceRadius,
                        ),
                        child: Icon(
                          _showTable
                              ? Icons.view_agenda_rounded
                              : Icons.table_chart_rounded,
                          color: kWhiteColor,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                        width: getWidth(context),
                        child: posItems.isNotEmpty
                            ? (_showTable
                                ? ReusableDataGrid(
                                    columnNames: const [
                                      'name',
                                      'upc_sku',
                                      'barcode',
                                      'price',
                                      'price_with_tax',
                                      'cost',
                                      'tax',
                                      'min_price',
                                      'max_price',
                                      'requires_quantity',
                                      'use_modifiers',
                                      'use_matrix',
                                    ],
                                    dataSource: ProductManagementDataSource(
                                        products: posItems),
                                    verticalScrollController:
                                        _dataGridScrollController,
                                    controller: _dataGridController,
                                    allowFiltering: true,
                                    allowSort: true,
                                    centerTitle: false,
                                    columnWidthMode:
                                        ColumnWidthMode.lastColumnFill,
                                    selectionMode: SelectionMode.single,
                                    onCellTap: (details) {
                                      if (details.rowColumnIndex.rowIndex <=
                                          0) {
                                        return;
                                      }
                                      final rowIndex =
                                          details.rowColumnIndex.rowIndex - 1;
                                      if (rowIndex >= 0 &&
                                          rowIndex < posItems.length) {
                                        final itemMap = posItems[rowIndex]
                                            as Map<String, dynamic>;
                                        _onProductSelected(itemMap);
                                      }
                                    },
                                  )
                                : ListView.builder(
                                    controller: scrollController,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: kPaddingSmall, vertical: 20),
                                    shrinkWrap: true,
                                    itemCount: posItems.length,
                                    itemBuilder: (context, index) {
                                      if (index < posItems.length) {
                                        return ProductCard(
                                          item: posItems[index],
                                          index: (index + 1).toString(),
                                          isManagement: true,
                                          onTapOverride: () {
                                            _onProductSelected(
                                                posItems[index]);
                                          },
                                        );
                                      } else {
                                        return const Center(
                                            child: CupertinoActivityIndicator(
                                          color: kPrimaryColor,
                                          radius: 15,
                                        ));
                                      }
                                    },
                                  ))
                            : const Center(
                                child: CupertinoActivityIndicator(
                                  radius: 15,
                                  color: kPrimaryColor,
                                ),
                              )),
                  ),
                  if (showSidePanel)
                    Container(
                      width: 360,
                      margin: EdgeInsets.only(right: 12, bottom: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: kGreyColor.withValues(alpha: 0.15)),
                        boxShadow: [
                          BoxShadow(
                            color: kBlackColor.withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: _selectedProduct == null
                          ? Center(
                              child: Text(
                                Locales.string(context,
                                    "select_product_to_view_details"),
                                style: TextStyle(
                                  color: kGreyColor.withValues(alpha: 0.6),
                                  fontSize: 12,
                                ),
                              ),
                            )
                          : _buildProductDetailsPanel(
                              context,
                              _selectedProduct!,
                              isCompact: false,
                            ),
                    ),
                ],
              ),
            ),
          ],
        ));
  }
}
