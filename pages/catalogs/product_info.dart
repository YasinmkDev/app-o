import 'dart:async';
import 'package:resturantpos/constants.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:intl/intl.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../services/api_services.dart';
import '../../services/inventory counting services/i_c_api_services.dart'
    hide getAllInventoryBalances;
import '../../controllers/promotions/promotions_provider.dart';
import '../../data/order_lines_data_source.dart';
import '../../widgets/components/data_grid_component.dart';

class ProductInfoScreen extends StatefulWidget {
  ProductInfoScreen({super.key, required this.item});
  final Map item;

  @override
  _ProductInfoScreenState createState() => _ProductInfoScreenState();
}

class _ProductInfoScreenState extends State<ProductInfoScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late bool _showOrderLines;
  late bool _showMatrixPivot;
  late bool _showMatrixTab;
  dynamic itemBalance;
  String? category;
  bool isLoadingInventory = false;
  bool isLoadingMatrix = false;
  String? inventoryError;
  
  // Modifiers tab
  List<dynamic> itemModifiers = [];
  bool isLoadingModifiers = false;
  String? modifiersError;
  List<dynamic> modifierGroups = [];
  int selectedModifierGroupIndex = 0;
  
  // Order Lines tab
  List<dynamic> orderLines = [];
  bool isLoadingOrderLines = false;
  bool isLoadingMoreOrderLines = false;
  String? orderLinesError;
  int orderLinesOffset = 0;
  final int orderLinesPageSize = 50;

  @override
  void initState() {
    super.initState();
    final embedded =
        widget.item["modifiers"] ?? widget.item["Modifiers"];
    if (embedded is List && embedded.isNotEmpty) {
      itemModifiers = List<dynamic>.from(embedded);
    }
    _showOrderLines = signedUser?.isAdministrator == true;
    _showMatrixPivot =
        (getLocalAdministrationByName(useMatrixKey)?["administrationValue"]
                    ?.toString()
                    .toLowerCase() ??
                "false") ==
            "true";

    _showMatrixTab = _showMatrixPivot ;

    final tabCount = 3 + (_showOrderLines ? 1 : 0);
    _tabController = TabController(length: tabCount, vsync: this);
    _tabController.addListener(_handleTabChange);
    fetchItemInventory();
    _loadModifiersForItem();
  }

  void _loadModifiersForItem() {
    final itemId =
        widget.item["item_id"] ?? widget.item["itemId"] ?? widget.item["id"];
    if (itemId == null) return;
    loadModifiersForItem(itemId.toString()).then((list) {
      if (!mounted) return;
      // Prefer API/cache when it returns data; otherwise keep embedded [modifiers] from [item].
      if (list.isNotEmpty) {
        setState(() => itemModifiers = list);
      }
    });
  }

  int get _discountTabIndex => 2;

  int get _orderLinesTabIndex => _showOrderLines ? 3 : -1;

  void _handleTabChange() {
    if (!_tabController.indexIsChanging) {
      final idx = _tabController.index;
      final wantsOrderLineData = idx == _discountTabIndex ||
          (_showOrderLines && idx == _orderLinesTabIndex);
      if (wantsOrderLineData &&
          orderLines.isEmpty &&
          !isLoadingOrderLines) {
        fetchOrderLines(reset: true);
      }
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  Future<void> fetchItemInventory() async {
    if (isLoadingInventory) return;
    
    setState(() {
      isLoadingInventory = true;
      isLoadingMatrix = true;
      inventoryError = null;
    });

    try {
      category = await getItemCategory(widget.item["menu_category_id"]);
      itemBalance = await getAllInventoryBalancesByDynamicFilter(widget.item["item_id"]);
    } catch (error) {
      print('Error fetching inventory: $error');
      inventoryError = error.toString();
    } finally {
      if (mounted) {
        setState(() {
          isLoadingInventory = false;
          isLoadingMatrix = false;
        });
      }
    }
  }

  Future<void> fetchOrderLines({bool reset = false}) async {
    if (isLoadingOrderLines) return;
    
    setState(() {
      if (reset) {
        orderLinesOffset = 0;
        orderLines.clear();
        isLoadingOrderLines = true;
      } else {
        isLoadingMoreOrderLines = true;
      }
      orderLinesError = null;
    });

    try {
      final newLines = await getSaleOrderLinesDynamicFilterByItemId(
        widget.item["item_id"],
        orderLinesOffset,
        context,
      );

      if (reset) {
        orderLines = List.from(newLines);
        orderLinesOffset = newLines.length;
      } else {
        orderLines.addAll(newLines);
        orderLinesOffset += newLines.length;
      }

      // If we got less than page size, we've reached the end
      if (newLines.length < orderLinesPageSize) {
        orderLinesOffset = -1; // Mark as end
      }
    } catch (error) {
      print('Error fetching order lines: $error');
      orderLinesError = error.toString();
    } finally {
      if (mounted) {
        setState(() {
          isLoadingOrderLines = false;
          isLoadingMoreOrderLines = false;
        });
      }
    }
  }

  List getUniqueModifiers(List<dynamic> list) {
    Map<String, Map> uniqueModifiersMap = <String, Map>{};
    int fallbackIndex = 0;
    for (var modifier in list) {
      final gid = modifier["modifier_group_id"]?.toString();
      final key = (gid != null && gid.isNotEmpty)
          ? gid
          : "no_group_${fallbackIndex++}";
      uniqueModifiersMap[key] = modifier is Map ? modifier : <String, dynamic>{};
    }
    return uniqueModifiersMap.values.toList();
  }

  String _modifierGroupDisplayName(Map group, int index) {
    final name = group["modifier_group_name"] ?? group["name"];
    if (name != null && name.toString().trim().isNotEmpty) {
      return name.toString();
    }
    return "${Locales.string(context, "group")} ${index + 1}";
  }

  List<dynamic> _extractBalanceList() {
    final data = itemBalance;
    if (data == null) return [];
    if (data is List) return List<dynamic>.from(data);
    if (data is Map) {
      if (data["data"] is List) {
        return List<dynamic>.from(data["data"]);
      }
      if (data["balances"] is List) {
        return List<dynamic>.from(data["balances"]);
      }
      if (data["balance"] != null || data["inventory_balance_id"] != null) {
        return [data];
      }
    }
    return [];
  }

  double? _parseNumber(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  bool _matchesBalanceFilters(Map balance) {
    final itemId =
        balance["itemId"] ?? balance["item_id"] ?? balance["itemID"];
    if (itemId != null &&
        itemId.toString() != widget.item["item_id"]?.toString()) {
      return false;
    }

    final balanceBranchId = balance["branchId"] ?? balance["branch_id"];
    if (balanceBranchId != null &&
        balanceBranchId.toString() != branchId.toString()) {
      return false;
    }

    final invIdKey = balance["inventoryListId"] ??
        balance["inventory_list_id"] ??
        balance["inventoryListID"];
    final selectedInventoryId = selectedInventory?["inventoryListId"];
    if (invIdKey != null &&
        selectedInventoryId != null &&
        invIdKey.toString() != selectedInventoryId.toString()) {
      return false;
    }

    return true;
  }

  double? _getSummaryNumber(String key) {
    if (itemBalance is Map && (itemBalance as Map).containsKey(key)) {
      return _parseNumber((itemBalance as Map)[key]);
    }

    final list = _extractBalanceList();
    double total = 0.0;
    bool hasValue = false;
    for (final row in list) {
      if (row is! Map) continue;
      if (!_matchesBalanceFilters(row)) continue;
      final value = _parseNumber(row[key]);
      if (value != null) {
        total += value;
        hasValue = true;
      }
    }
    return hasValue ? total : null;
  }

  String? _getMatrixAttributeIdLocal(Map attr) {
    final value = attr["matrixAttributesId"] ??
        attr["matrix_atributes_id"] ??
        attr["matrix_attributes_id"];
    return value?.toString();
  }

  String? _getMatrixAttributeNameLocal(Map attr) {
    final value = attr["matrixAttributesName"] ??
        attr["matrix_atributes_name"] ??
        attr["matrix_attributes_name"];
    return value?.toString();
  }

  List<Map> _getAttributesFromMatrixLocal(Map matrix) {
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
            final maId = _getMatrixAttributeIdLocal(ma);
            return maId != null && maId.trim() == id.trim();
          },
          orElse: () => <String, dynamic>{},
        );
        if (attr.isNotEmpty) {
          attributes.add(attr);
        }
      } catch (_) {
        // ignore
      }
    }

    return attributes;
  }

  String _buildVariantLabel(Map matrix) {
    final attributes = _getAttributesFromMatrixLocal(matrix);
    if (attributes.isEmpty) return '';
    return attributes
        .map((attr) => (_getMatrixAttributeNameLocal(attr) ?? '').toString())
        .where((name) => name.isNotEmpty)
        .join(", ");
  }

  String? _getMatrixIdFromBalance(Map balance) {
    final value = balance["itemMatrixId"] ??
        balance["item_matrix_id"] ??
        balance["itemMatrixID"] ??
        balance["r_item_matrix_id"] ??
        balance["rItemMatrixId"];
    return value?.toString();
  }

  String? _getMatrixIdFromMatrix(Map matrix) {
    final value = matrix["r_item_matrix_id"] ??
        matrix["rItemMatrixId"] ??
        matrix["item_matrix_id"] ??
        matrix["itemMatrixId"] ??
        matrix["itemMatrixID"];
    return value?.toString();
  }

  double _getVariantQuantity(
      List<Map> filteredBalances, String matrixIdKey) {
    double total = 0.0;
    for (final bal in filteredBalances) {
      final id = _getMatrixIdFromBalance(bal);
      if (id != null && id == matrixIdKey) {
        final value = _parseNumber(bal["balance"] ?? bal["quantity"]);
        if (value != null) {
          total += value;
        }
      }
    }
    return total;
  }

  /// Fixed [height] is what kills the 1px overflow: a `Tab(child:)` otherwise
  /// falls back to the 46px default, which is shorter than icon + label.
  /// [Builder] is required so [DefaultTextStyle] / [IconTheme] come from [TabBar], not the page.
  Tab _productInfoTab(IconData iconData, String labelKey) {
    return Tab(
      height: 56,
      child: Builder(
        builder: (tabContext) {
          final base = DefaultTextStyle.of(tabContext).style;
          final labelStyle = base.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.1,
          );
          final iconColor = IconTheme.of(tabContext).color;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(iconData, size: 22, color: iconColor),
              const SizedBox(height: 5),
              Text(
                Locales.string(tabContext, labelKey),
                style: labelStyle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    final tabs = <Tab>[
      _productInfoTab(Icons.info_outline, "item_info"),
      _productInfoTab(
        _showMatrixTab ? Icons.grid_view : Icons.tune,
        _showMatrixTab ? "matrix" : "modifiers",
      ),
      _productInfoTab(Icons.local_offer_outlined, "discount"),
      if (_showOrderLines) _productInfoTab(Icons.receipt_long, "order_lines"),
    ];

    final tabViews = <Widget>[
      _buildInfoTab(isMobile),
      _showMatrixTab ? _buildMatrixesTab() : _buildModifiersTab(),
      _buildDiscountTab(isMobile),
      if (_showOrderLines) _buildOrderLinesTab(),
    ];

    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Deep purple reads fine on light surfaces but is too muted against a
    // dark navy background — use a lighter accent for the active tab there.
    final activeTabColor = isDark ? const Color(0xFFB388FF) : kPrimaryColor;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const LocaleText("item_info"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: cs.surface,
        surfaceTintColor: cs.surface,
        foregroundColor: cs.onSurface,
        iconTheme: IconThemeData(color: cs.onSurface),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: Container(
            color: cs.surface,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              dividerColor: Colors.transparent,
              labelColor: activeTabColor,
              unselectedLabelColor: cs.onSurface.withValues(alpha: 0.55),
              splashBorderRadius: BorderRadius.circular(14),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.all(4),
              indicator: BoxDecoration(
                color: activeTabColor.withValues(alpha: isDark ? 0.16 : 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: activeTabColor.withValues(alpha: isDark ? 0.35 : 0.20),
                ),
              ),
              tabs: tabs,
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: tabViews,
      ),
    );
  }

  Widget _buildInfoTab(bool isMobile) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: 20,
      ),
      child: isMobile ? _buildMobileInfoLayout() : _buildDesktopInfoLayout(),
    );
  }

  Widget _buildDesktopInfoLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image Section
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeroImage(aspectRatio: 1),
              if (_showMatrixPivot) ...[
                const SizedBox(height: 16),
                _buildMatrixPivotSection(),
              ],
            ],
          ),
        ),
        const SizedBox(width: 24),
        // Details Section
        Expanded(
          flex: 3,
          child: _buildDetailsList(),
        ),
      ],
    );
  }

  Widget _buildMobileInfoLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeroImage(aspectRatio: 4 / 3),
        if (_showMatrixPivot) ...[
          const SizedBox(height: 16),
          _buildMatrixPivotSection(),
        ],
        const SizedBox(height: 20),
        _buildDetailsList(),
      ],
    );
  }

  /// Premium image surface: rounded card with a soft shadow and a fixed
  /// aspect ratio so the image (or placeholder) never renders as an
  /// awkward fixed-height block.
  Widget _buildHeroImage({required double aspectRatio}) {
    final hasImage = widget.item["item_image"] != null &&
        widget.item["item_image"].toString().isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: kPrimaryColor.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: hasImage ? _buildItemImage() : _buildPlaceholderImage(),
        ),
      ),
    );
  }

  Widget _buildItemImage() {
    try {
      final imageBytes = base64Decode(widget.item["item_image"]);
      return Image.memory(
        imageBytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
      );
    } catch (e) {
      return _buildPlaceholderImage();
    }
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF1F5F9), Color(0xFFE2E8F0)], // Slate 100 → 200
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: kWhiteColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: kPrimaryColor.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: 46,
              color: kPrimaryColor.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 14),
          LocaleText(
            'no_image',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: kGreyColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsList() {
    final showWithTax = getLocalAdministrationByName(showPriceWithTaxKey)
                ?["administrationValue"]
                ?.toString()
                .toLowerCase() ==
        "true";
    final priceLabel = showWithTax ? 'price_with_tax' : 'price';
    final priceValue =
        getDisplayPriceForItem(Map<String, dynamic>.from(widget.item))
            .toStringAsFixed(2);

    // Numeric detail rows — only the ones that actually have a value.
    final List<Widget> detailRows = [];
    if (widget.item["cost"] != null) {
      detailRows.add(_kvRow('cost', (widget.item["cost"] ?? 0.0).toString()));
    }
    if (widget.item["tax"] != null) {
      detailRows.add(_kvRow('tax', (widget.item["tax"] ?? 0.0).toString()));
    }
    if (widget.item["minimumPrice"] != null) {
      detailRows.add(
          _kvRow('min_price', (widget.item["minimumPrice"] ?? 0.0).toString()));
    }
    if (widget.item["maximumPrice"] != null) {
      detailRows.add(
          _kvRow('max_price', (widget.item["maximumPrice"] ?? 0.0).toString()));
    }
    if ((getLocalAdministrationByName(showInventoryBalanceKey)
                ?["administrationValue"] ==
            "true") &&
        _getSummaryNumber("quantity") != null) {
      detailRows
          .add(_kvRow('quantity', _getSummaryNumber("quantity")!.toString()));
    }
    if (_getSummaryNumber("balance") != null) {
      detailRows.add(_kvRow(
          'balance', _getSummaryNumber("balance")!.toStringAsFixed(2)));
    }

    // Boolean configuration flags rendered as Yes/No badges.
    final List<Widget> configRows = [];
    if (widget.item["requires_quantity"] != null) {
      configRows.add(_kvRow('requires_quantity', '',
          trailing: _boolBadge(widget.item["requires_quantity"] == true)));
    }
    if (widget.item["use_modifiers"] != null) {
      configRows.add(_kvRow('use_modifiers', '',
          trailing: _boolBadge(widget.item["use_modifiers"] == true)));
    }
    if (widget.item["use_matrix"] != null) {
      configRows.add(_kvRow('use_matrix', '',
          trailing: _boolBadge(widget.item["use_matrix"] == true)));
    }

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: kTextColor.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(kPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.item["name"] ?? "",
            style: TextStyle(
              color: kTextColor,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.2,
              fontFamily: appFontFamily,
            ),
          ),
          _buildHeaderChips(),
          const SizedBox(height: 20),
          _buildPriceBlock(priceLabel, priceValue),
          if (detailRows.isNotEmpty) ...[
            const SizedBox(height: 24),
            _sectionTitle('details'),
            const SizedBox(height: 10),
            _detailPanel(detailRows),
          ],
          if (configRows.isNotEmpty) ...[
            const SizedBox(height: 20),
            _sectionTitle('configuration'),
            const SizedBox(height: 10),
            _detailPanel(configRows),
          ],
          if (widget.item["ingredients"] != null &&
              widget.item["ingredients"].isNotEmpty) ...[
            const SizedBox(height: 24),
            _sectionTitle('ingredients'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: (widget.item["ingredients"] as List).map((e) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                        color: kPrimaryColor.withValues(alpha: 0.18)),
                  ),
                  child: Text(
                    e.toString(),
                    style: TextStyle(
                      color: kPrimaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: appFontFamily,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (inventoryError != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kRedColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kRedColor.withValues(alpha: 0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: kRedColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Error loading inventory: $inventoryError',
                      style: const TextStyle(
                          color: kRedColor, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Pills under the title: SKU, barcode and category at a glance.
  Widget _buildHeaderChips() {
    final chips = <Widget>[];
    final sku = widget.item["upc_sku"]?.toString();
    if (sku != null && sku.trim().isNotEmpty) {
      chips.add(_infoChip(Icons.qr_code_2_rounded, sku));
    }
    final barcode = widget.item["barcode"]?.toString();
    if (barcode != null && barcode.trim().isNotEmpty) {
      chips.add(_infoChip(Icons.view_week_rounded, barcode));
    }
    if (category != null &&
        category!.trim().isNotEmpty &&
        category != "...") {
      chips.add(_infoChip(Icons.category_outlined, category!));
    }
    if (chips.isEmpty) return const SizedBox(height: 4);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Wrap(spacing: 8, runSpacing: 8, children: chips),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: kPrimaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kPrimaryColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: kPrimaryColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: kTextColor,
              fontFamily: appFontFamily,
            ),
          ),
        ],
      ),
    );
  }

  /// The hero price — the single most important value on the screen.
  Widget _buildPriceBlock(String labelKey, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: kPrimaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: kPrimaryColor.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: kWhiteColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.sell_outlined,
                color: kWhiteColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocaleText(
                  labelKey,
                  style: TextStyle(
                    color: kWhiteColor.withValues(alpha: 0.85),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    fontFamily: appFontFamily,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      color: kWhiteColor,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      fontFamily: appFontFamily,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String localeKey) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            gradient: kPrimaryGradient,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        LocaleText(
          localeKey,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: kTextColor,
            letterSpacing: 0.3,
            fontFamily: appFontFamily,
          ),
        ),
      ],
    );
  }

  /// Wraps a set of [_kvRow]s in a subtle panel with hairline separators.
  Widget _detailPanel(List<Widget> rows) {
    final cs = Theme.of(context).colorScheme;
    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      children.add(rows[i]);
      if (i != rows.length - 1) {
        children.add(Divider(
            height: 1, thickness: 1, color: cs.outline.withValues(alpha: 0.15)));
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outline.withValues(alpha: 0.25)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: children),
    );
  }

  Widget _kvRow(String label, String value,
      {bool isLocale = true, Widget? trailing}) {
    final labelStyle = TextStyle(
      color: kGreyColor,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      fontFamily: appFontFamily,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: isLocale
                ? LocaleText(label, style: labelStyle)
                : Text(label, style: labelStyle),
          ),
          const SizedBox(width: 12),
          trailing ??
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: kTextColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    fontFamily: appFontFamily,
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _boolBadge(bool value) {
    final color = value ? kGreenColor : kGreyColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            value
                ? Icons.check_circle_rounded
                : Icons.remove_circle_outline_rounded,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            value ? 'Yes' : 'No',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
              fontFamily: appFontFamily,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatrixPivotSection() {
    final balances = _extractBalanceList();
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Locales.string(context, "matrix"),
              style: textNormalStyle.copyWith(
                color: kTextColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: isMobile ? 260 : 300,
              child: isLoadingMatrix
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : ProductMatrixPivot(
                      balances: balances,
                      itemId: widget.item["item_id"]?.toString() ?? "",
                      branchId: branchId,
                      inventoryListId:
                          selectedInventory?["inventoryListId"]?.toString(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatrixesTab() {
    final balancesRaw = _extractBalanceList();
    if (isLoadingMatrix) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final List<Map> filteredBalances = balancesRaw
        .where((b) => b is Map && _matchesBalanceFilters(b))
        .map<Map>((b) => b as Map)
        .toList();

    final itemId = widget.item["item_id"]?.toString();
    final List<Map> itemMatrices = matrixes
        .where((matrix) {
          final matrixItemId =
              matrix["item_id"] ?? matrix["itemId"] ?? matrix["itemID"];
          return matrixItemId != null &&
              matrixItemId.toString() == itemId.toString();
        })
        .map<Map>((m) => m as Map)
        .toList();

    if (itemMatrices.isEmpty) {
      return Center(
        child: Text(
          Locales.string(context, "no_data"),
          style: textNormalStyle,
        ),
      );
    }

    final List<Map<String, dynamic>> variants = [];
    for (final matrix in itemMatrices) {
      final matrixId = _getMatrixIdFromMatrix(matrix);
      if (matrixId == null || matrixId.isEmpty) continue;
      final label = _buildVariantLabel(matrix);
      final quantity = _getVariantQuantity(filteredBalances, matrixId);
      variants.add({
        "label": label.isNotEmpty ? label : matrixId,
        "quantity": quantity,
      });
    }

    if (variants.isEmpty) {
      return Center(
        child: Text(
          Locales.string(context, "no_data"),
          style: textNormalStyle,
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(12.0),
      itemCount: variants.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final variant = variants[index];
        return ListTile(
          title: Text(
            variant["label"] as String,
            style: textNormalStyle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: Text(
            doFormat((variant["quantity"] as num).toDouble()),
            style: textNormalStyle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: kPrimaryColor,
            ),
          ),
        );
      },
    );
  }

  Widget _buildModifiersTab() {
    final List<dynamic> modifiers = itemModifiers;
    final List groups = getUniqueModifiers(modifiers);

    return RefreshIndicator(
      onRefresh: () async {
        final id = (widget.item["item_id"] ??
                widget.item["itemId"] ??
                widget.item["id"])
            ?.toString();
        final list = await loadModifiersForItem(id);
        if (!mounted) return;
        setState(() {
          if (list.isNotEmpty) {
            itemModifiers = list;
          } else {
            final emb =
                widget.item["modifiers"] ?? widget.item["Modifiers"];
            if (emb is List && emb.isNotEmpty) {
              itemModifiers = List<dynamic>.from(emb);
            }
          }
        });
      },
      child: ListView(
        padding: EdgeInsets.all(kPaddingMedium),
        children: [
          if (modifiers.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(Icons.tune, size: 56, color: kGreyColor.withValues(alpha: 0.4)),
                    const SizedBox(height: 12),
                    LocaleText(
                      'no_modifiers',
                      style: TextStyle(fontSize: 16, color: kGreyColor.withValues(alpha: 0.6)),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            if (groups.isNotEmpty) _buildModifierGroupChips(groups),
            if (groups.isNotEmpty) const SizedBox(height: 16),
            ..._buildFilteredModifierCards(modifiers, groups, selectedModifierGroupIndex),
          ],
        ],
      ),
    );
  }

  /// Builds Google-style ChoiceChips for modifier groups to filter modifiers.
  Widget _buildModifierGroupChips(List groups) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: LocaleText(
                'all',
                style: textSmallStyle.copyWith(
                  color: selectedModifierGroupIndex == 0
                      ? kWhiteColor
                      : kTextColor,
                ),
              ),
              selectedColor: kPrimaryColor,
              selected: selectedModifierGroupIndex == 0,
              onSelected: (_) => setState(() => selectedModifierGroupIndex = 0),
            ),
          ),
          for (int i = 0; i < groups.length; i++)
            Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: ChoiceChip(
                label: Text(
                  _modifierGroupDisplayName(groups[i] is Map ? groups[i] as Map : {}, i),
                  style: textSmallStyle.copyWith(
                    color: selectedModifierGroupIndex == i + 1
                        ? kWhiteColor
                        : kTextColor,
                  ),
                ),
                selectedColor: kPrimaryColor,
                selected: selectedModifierGroupIndex == i + 1,
                onSelected: (_) => setState(() => selectedModifierGroupIndex = i + 1),
              ),
            ),
        ],
      ),
    );
  }

  /// Builds the list of modifier cards based on the selected group.
  List<Widget> _buildFilteredModifierCards(
    List<dynamic> modifiers,
    List groups,
    int selectedIndex,
  ) {
    List<dynamic> filtered = modifiers;
    if (selectedIndex > 0 && groups.isNotEmpty) {
      final group = groups[selectedIndex - 1] is Map
          ? groups[selectedIndex - 1] as Map
          : <String, dynamic>{};
      final groupId = group["modifier_group_id"];
      filtered = modifiers
          .where((m) => (m is Map && m["modifier_group_id"] == groupId))
          .toList();
    }

    return filtered.map((modifier) {
      return Card(
        margin: EdgeInsets.only(bottom: 12),
        elevation: 2,
        child: ListTile(
          contentPadding: EdgeInsets.all(kPaddingMedium),
          leading: modifier["image"] != null &&
                  modifier["image"].toString().isNotEmpty
              ? ClipRRect(
                  borderRadius: appSurfaceRadius,
                  child: Image.memory(
                    base64Decode(modifier["image"]),
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.image_not_supported, size: 40),
                  ),
                )
              : const Icon(Icons.tune, size: 40),
          title: Text(
            modifier["name"] ?? "",
            style: textNormalStyle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (modifier["modifier_group_name"] != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    LocaleText(
                      'group',
                      style: TextStyle(
                        fontSize: 12,
                        color: kGreyColor.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Text(': '),
                    Expanded(
                      child: Text(
                        modifier["modifier_group_name"].toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: kGreyColor.withValues(alpha: 0.6),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              if (getDisplayPriceForItem(Map<String, dynamic>.from(modifier)) > 0) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    LocaleText(
                      getLocalAdministrationByName(showPriceWithTaxKey)?["administrationValue"]?.toString().toLowerCase() == "true"
                          ? 'price_with_tax'
                          : 'price',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: kPrimaryColor,
                      ),
                    ),
                    const Text(': '),
                    Text(
                      doFormat(getDisplayPriceForItem(Map<String, dynamic>.from(modifier))),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: kPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    }).toList();
  }

  String _adminSetting(String key) {
    return getLocalAdministrationByName(key)?["administrationValue"]
            ?.toString() ??
        '';
  }

  String _formatItemMoney(num value) {
    final amount = doFormat(value.toDouble());
    final currency = getLocalAdministrationByName(currentCurrencyKey);
    final symbol = (currency?['administrationValue'] ?? currency?['value'] ?? '')
        .toString()
        .trim();
    if (symbol.isEmpty) return amount;
    return '$amount $symbol';
  }

  String _discountMethodLabel(BuildContext context) {
    final raw = _adminSetting(defaultManualDiscountMethodKey).toLowerCase();
    if (raw == 'true' || raw == 'percentage' || raw == 'percent') {
      return Locales.string(context, 'discount_method_percentage');
    }
    return Locales.string(context, 'discount_method_fixed');
  }

  String _formatPromoDateRange(Map<String, dynamic> promo) {
    String fmt(dynamic value) {
      if (value == null) return '—';
      final s = value.toString();
      if (s.isEmpty) return '—';
      try {
        final d = DateTime.parse(s).toLocal();
        return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      } catch (_) {
        return '—';
      }
    }

    final from = promo['fromDateTime'];
    final to = promo['toDate'] ?? promo['toDateTime'];
    return '${fmt(from)}  →  ${fmt(to)}';
  }

  String? _promotionLineDiscountLabel(Map<String, dynamic> line) {
    const keys = [
      'discount',
      'discountPercent',
      'discountPercentage',
      'discountAmount',
      'specialPrice',
      'promotionalPrice',
    ];
    for (final key in keys) {
      final value = line[key];
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isEmpty || text == '0' || text == '0.0') continue;
      return '$key: $text';
    }
    return null;
  }

  Map<String, num> _computeDiscountStats() {
    num totalDiscount = 0;
    var linesWithDiscount = 0;
    for (final raw in orderLines) {
      if (raw is! Map) continue;
      final line = Map<String, dynamic>.from(raw);
      final discount =
          num.tryParse((line['discount'] ?? 0).toString()) ?? 0;
      if (discount > 0) {
        linesWithDiscount++;
        totalDiscount += discount;
      }
    }
    final average =
        linesWithDiscount > 0 ? totalDiscount / linesWithDiscount : 0;
    return {
      'total': totalDiscount,
      'count': linesWithDiscount,
      'avg': average,
    };
  }

  Widget _discountCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: kTextColor.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(kPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildDiscountTab(bool isMobile) {
    final itemId = (widget.item['item_id'] ??
            widget.item['itemId'] ??
            widget.item['id'])
        ?.toString();
    final nf = NumberFormat('#,##0.##', 'en');
    final listPrice = getDisplayPriceForItem(
      Map<String, dynamic>.from(widget.item),
    );
    final showWithTax = _adminSetting(showPriceWithTaxKey).toLowerCase() ==
        'true';
    final priceWithTax = num.tryParse(
          (widget.item['pricewithTax'] ??
                  widget.item['priceWithTax'] ??
                  widget.item['price_with_tax'] ??
                  0)
              .toString(),
        ) ??
        0;
    final minPrice = num.tryParse(
          (widget.item['minimumPrice'] ?? widget.item['min_price'] ?? '')
              .toString(),
        );
    final maxPrice = num.tryParse(
          (widget.item['maximumPrice'] ?? widget.item['max_price'] ?? '')
              .toString(),
        );
    final maxDiscountPct = _adminSetting(maxDiscountPercentageKey);
    final orderDiscountEnabled =
        _adminSetting(enableOrderDiscountKey).toLowerCase() == 'true';
    final itemPromotions = itemId == null
        ? const <Map<String, dynamic>>[]
        : activePromotionsForItemId(itemId);
    final promoLines = itemId == null
        ? const <Map<String, dynamic>>[]
        : promotionLinesForItemId(itemId);
    final stats = _computeDiscountStats();

    final pricingRows = <Widget>[
      _kvRow('price', _formatItemMoney(listPrice), isLocale: true),
      if (showWithTax && priceWithTax > 0)
        _kvRow('price_with_tax', _formatItemMoney(priceWithTax)),
      if (minPrice != null)
        _kvRow('min_price', _formatItemMoney(minPrice)),
      if (maxPrice != null)
        _kvRow('max_price', _formatItemMoney(maxPrice)),
    ];

    final policyRows = <Widget>[
      _kvRow(
        'max_discount_percentage',
        maxDiscountPct.isEmpty ? '0' : '$maxDiscountPct%',
      ),
      _kvRow(
        'default_manual_discount_method',
        _discountMethodLabel(context),
        isLocale: false,
      ),
      _kvRow(
        'enable_order_discount',
        '',
        trailing: _boolBadge(orderDiscountEnabled),
      ),
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _discountCard(
            children: [
              _sectionTitle('price'),
              const SizedBox(height: 12),
              _detailPanel(pricingRows),
            ],
          ),
          const SizedBox(height: 16),
          _discountCard(
            children: [
              _sectionTitle('pos_discount_settings'),
              const SizedBox(height: 12),
              _detailPanel(policyRows),
            ],
          ),
          const SizedBox(height: 16),
          _discountCard(
            children: [
              _sectionTitle('promotions'),
              const SizedBox(height: 12),
              if (itemPromotions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 20,
                        color: kGreyColor.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LocaleText(
                          'no_promotions_for_this_item',
                          style: TextStyle(
                            color: kGreyColor,
                            fontSize: 14,
                            fontFamily: appFontFamily,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: itemPromotions.map((promo) {
                    final promoId =
                        (promo['promotionId'] ?? '').toString();
                    final lineForPromo = promoLines.firstWhere(
                      (line) =>
                          (line['promotionId'] ?? '').toString() == promoId,
                      orElse: () => <String, dynamic>{},
                    );
                    final lineDiscount = lineForPromo.isNotEmpty
                        ? _promotionLineDiscountLabel(lineForPromo)
                        : null;

                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: kPrimaryColor.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (promo['name'] ?? 'Promotion').toString(),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: kTextColor,
                              fontFamily: appFontFamily,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _formatPromoDateRange(promo),
                            style: TextStyle(
                              fontSize: 12,
                              color: kGreyColor,
                              fontFamily: appFontFamily,
                            ),
                          ),
                          if ((promo['description'] ?? '')
                              .toString()
                              .trim()
                              .isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              promo['description'].toString(),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: kTextColor.withValues(alpha: 0.85),
                                fontFamily: appFontFamily,
                              ),
                            ),
                          ],
                          if (lineDiscount != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              lineDiscount,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: kPrimaryColor,
                                fontFamily: appFontFamily,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
          if (_showOrderLines) ...[
            const SizedBox(height: 16),
            _discountCard(
              children: [
                _sectionTitle('discount_sales_summary'),
                const SizedBox(height: 12),
                if (isLoadingOrderLines && orderLines.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (orderLinesError != null && orderLines.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      orderLinesError!,
                      style: TextStyle(color: kRedColor, fontSize: 13),
                    ),
                  )
                else
                  _detailPanel([
                    _kvRow(
                      'lines_with_discount',
                      nf.format(stats['count'] ?? 0),
                    ),
                    _kvRow(
                      'total_discount_given',
                      _formatItemMoney(stats['total'] ?? 0),
                      isLocale: true,
                    ),
                    _kvRow(
                      'average_discount',
                      _formatItemMoney(stats['avg'] ?? 0),
                      isLocale: true,
                    ),
                  ]),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderLinesTab() {
    final isCompact = MediaQuery.sizeOf(context).width < 900;
    if (isLoadingOrderLines && orderLines.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (orderLinesError != null && orderLines.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Card(
            color: kRedColor,
            child: Padding(
              padding: EdgeInsets.all(kPaddingMedium),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 48, color: kRedColor),
                  const SizedBox(height: 16),
                  LocaleText(
                    'error_loading_order_lines',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: kRedColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    orderLinesError!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kRedColor),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => fetchOrderLines(reset: true),
                    icon: const Icon(Icons.refresh),
                    label: const LocaleText('retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (orderLines.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: kGreyColor.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            const LocaleText(
              'no_order_lines',
              style: TextStyle(
                fontSize: 18,
                color: kGreyColor,
              ),
            ),
          ],
        ),
      );
    }

    final dataSource = OrderLinesDataSource(
      orderLines: orderLines,
      context: context,
    );

    String s(dynamic v) => v == null ? '' : v.toString();
    String n(dynamic v) {
      if (v == null) return '0';
      if (v is num) return v.toString();
      final parsed = num.tryParse(v.toString());
      return parsed?.toString() ?? v.toString();
    }

    if (isCompact) {
      final theme = Theme.of(context);
      final cs = theme.colorScheme;
      final nf = NumberFormat('#,##0.##', 'en');

      Widget kv(String k, String v) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                k,
                style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ) ??
                    TextStyle(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                v,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ) ??
                    TextStyle(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(12, 12, 12, 16),
              itemCount: orderLines.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final line = orderLines[i] is Map
                    ? Map<String, dynamic>.from(orderLines[i] as Map)
                    : <String, dynamic>{};
                final name = s(line['product_name']).trim();
                final barcode = s(line['barcode']).trim();
                final qty = num.tryParse(n(line['quantity'])) ?? 0;
                final price = num.tryParse(n(line['price'])) ?? 0;
                final total = num.tryParse(n(line['total'])) ?? 0;
                final tax = num.tryParse(n(line['tax'])) ?? 0;
                final cost = num.tryParse(n(line['cost'])) ?? 0;
                final pwt = num.tryParse(n(line['pricewithTax'])) ?? 0;
                final discount = num.tryParse(n(line['discount'])) ?? 0;
                final ingredients = OrderLinesDataSource.getIngredientsText(line);

                return Card(
                  elevation: 0,
                  color: cs.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.45)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          name.isEmpty ? '-' : name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ) ??
                              const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        if (barcode.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            barcode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ) ??
                                TextStyle(color: cs.onSurfaceVariant),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            SizedBox(
                              width: 150,
                              child: kv('Qty', nf.format(qty)),
                            ),
                            SizedBox(
                              width: 150,
                              child: kv('Price', nf.format(price)),
                            ),
                            SizedBox(
                              width: 150,
                              child: kv('Total', nf.format(total)),
                            ),
                            SizedBox(
                              width: 150,
                              child: kv('Tax', nf.format(tax)),
                            ),
                            SizedBox(
                              width: 150,
                              child: kv('Cost', nf.format(cost)),
                            ),
                            SizedBox(
                              width: 150,
                              child: kv('Price w/ tax', nf.format(pwt)),
                            ),
                            SizedBox(
                              width: 150,
                              child: kv('Discount', nf.format(discount)),
                            ),
                          ],
                        ),
                        if (ingredients.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.45)),
                            ),
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ingredients',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                      ) ??
                                      TextStyle(
                                        color: cs.onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ingredients,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurface,
                                      ) ??
                                      TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (isLoadingMoreOrderLines)
            Padding(
              padding: EdgeInsets.all(kPaddingMedium),
              child: CircularProgressIndicator(),
            ),
          if (orderLinesOffset > 0 && !isLoadingMoreOrderLines)
            Padding(
              padding: EdgeInsets.all(kPaddingMedium),
              child: ElevatedButton.icon(
                onPressed: () => fetchOrderLines(),
                icon: const Icon(Icons.arrow_downward),
                label: const LocaleText('load_more'),
              ),
            ),
        ],
      );
    }

    return Column(
      children: [
        Expanded(
          child: ReusableDataGrid(
            dataSource: dataSource,
            columnNames: const [
              'product name',
              'barcode',
              'quantity',
              'cost',
              'price',
              'Price with tax',
              'discount',
              'ingredients',
              'total',
              'tax',
            ],
            onCellTap: (rowIndex) {
              // Handle cell tap if needed
            },
          ),
        ),
        if (isLoadingMoreOrderLines)
          Padding(
            padding: EdgeInsets.all(kPaddingMedium),
            child: CircularProgressIndicator(),
          ),
        if (orderLinesOffset > 0 && !isLoadingMoreOrderLines)
          Padding(
            padding: EdgeInsets.all(kPaddingMedium),
            child: ElevatedButton.icon(
              onPressed: () => fetchOrderLines(),
              icon: const Icon(Icons.arrow_downward),
              label: const LocaleText('load_more'),
            ),
          ),
      ],
    );
  }
}

class ProductMatrixPivot extends StatefulWidget {
  const ProductMatrixPivot({
    Key? key,
    required this.balances,
    required this.itemId,
    required this.branchId,
    required this.inventoryListId,
  }) : super(key: key);

  final List balances;
  final String itemId;
  final String? branchId;
  final String? inventoryListId;

  @override
  State<ProductMatrixPivot> createState() => _ProductMatrixPivotState();
}

class _ProductMatrixPivotState extends State<ProductMatrixPivot> {
  late PivotData _pivotData;
  bool _isLoading = false;
  final NumberFormat _numberFormat = NumberFormat('#,##0.00', 'es');

  @override
  void initState() {
    super.initState();
    _buildPivotData();
  }

  @override
  void didUpdateWidget(ProductMatrixPivot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.balances != widget.balances ||
        oldWidget.itemId != widget.itemId ||
        oldWidget.branchId != widget.branchId ||
        oldWidget.inventoryListId != widget.inventoryListId) {
      _buildPivotData();
    }
  }

  String? _getMatrixAttributeId(Map attr) {
    final value = attr["matrixAttributesId"] ??
        attr["matrix_atributes_id"] ??
        attr["matrix_attributes_id"];
    return value?.toString();
  }

  String? _getMatrixAttributeType(Map attr) {
    final value = attr["matrixAttributesType"] ??
        attr["matrix_atributes_type"] ??
        attr["matrix_attributes_type"];
    return value?.toString();
  }

  String? _getMatrixAttributeName(Map attr) {
    final value = attr["matrixAttributesName"] ??
        attr["matrix_atributes_name"] ??
        attr["matrix_attributes_name"];
    return value?.toString();
  }

  String? _getItemMatrixId(Map balance) {
    final value = balance["itemMatrixId"] ??
        balance["item_matrix_id"] ??
        balance["itemMatrixID"] ??
        balance["r_item_matrix_id"] ??
        balance["rItemMatrixId"];
    return value?.toString();
  }

  String? _getMatrixIdFromMatrix(Map matrix) {
    final value = matrix["r_item_matrix_id"] ??
        matrix["rItemMatrixId"] ??
        matrix["item_matrix_id"] ??
        matrix["itemMatrixId"] ??
        matrix["itemMatrixID"];
    return value?.toString();
  }

  double _getBalanceValue(Map balance) {
    final value = balance["balance"];
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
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
            final maId = _getMatrixAttributeId(ma);
            return maId != null && maId.trim() == id.trim();
          },
          orElse: () => <String, dynamic>{},
        );
        if (attr.isNotEmpty) {
          attributes.add(attr);
        }
      } catch (e) {
        // Skip if attribute not found
      }
    }

    return attributes;
  }

  String _buildRowKey(List<Map> attributes) {
    attributes.sort((a, b) {
      final typeA = (_getMatrixAttributeType(a) ?? "").toString();
      final typeB = (_getMatrixAttributeType(b) ?? "").toString();
      return typeA.compareTo(typeB);
    });

    return attributes.map((attr) {
      return (_getMatrixAttributeName(attr) ?? "").toString();
    }).join(",");
  }

  String? _getColorAttributeNameFromMatrix(Map matrix) {
    final attributes = _getAttributesFromMatrix(matrix);
    for (var attr in attributes) {
      final type = _getMatrixAttributeType(attr);
      if (type != null && type.toLowerCase() == "color") {
        return _getMatrixAttributeName(attr);
      }
    }
    return null;
  }

  bool _matchesFilters(Map balance) {
    final itemId =
        balance["itemId"] ?? balance["item_id"] ?? balance["itemID"];
    if (itemId != null && itemId.toString() != widget.itemId.toString()) {
      return false;
    }

    final balanceBranchId = balance["branchId"] ?? balance["branch_id"];
    if (balanceBranchId != null &&
        widget.branchId != null &&
        balanceBranchId.toString() != widget.branchId.toString()) {
      return false;
    }

    final invIdKey = balance["inventoryListId"] ??
        balance["inventory_list_id"] ??
        balance["inventoryListID"];
    if (widget.inventoryListId != null) {
      if (invIdKey != null &&
          invIdKey.toString() != widget.inventoryListId.toString()) {
        return false;
      }
    }

    return true;
  }

  void _buildPivotData() {
    setState(() {
      _isLoading = true;
    });

    try {
      final List filteredBalances = widget.balances
          .where((balance) => balance is Map && _matchesFilters(balance))
          .toList();

      final List itemMatrices = matrixes.where((matrix) {
        final matrixItemId =
            matrix["item_id"] ?? matrix["itemId"] ?? matrix["itemID"];
        return matrixItemId != null &&
            matrixItemId.toString() == widget.itemId.toString();
      }).toList();

      if (itemMatrices.isEmpty) {
        _pivotData = PivotData(
          columnHeaders: [],
          rows: [],
          columnTotals: {},
          grandTotal: 0.0,
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final Set<String> colorValues = {};
      final Map<String, Map> uniqueMatrices = {};
      final Map<String, List<Map>> balancesByMatrix = {};

      for (var matrix in itemMatrices) {
        final itemMatrixId = _getMatrixIdFromMatrix(matrix);
        if (itemMatrixId == null || itemMatrixId.isEmpty) continue;

        final colorName = _getColorAttributeNameFromMatrix(matrix);
        if (colorName != null && colorName.isNotEmpty) {
          colorValues.add(colorName);
        }

        uniqueMatrices[itemMatrixId] = matrix;
        balancesByMatrix[itemMatrixId] = [];
      }

      for (var balance in filteredBalances) {
        final itemMatrixId = _getItemMatrixId(balance);
        if (itemMatrixId == null || itemMatrixId.isEmpty) continue;
        if (!balancesByMatrix.containsKey(itemMatrixId)) continue;
        balancesByMatrix[itemMatrixId]!.add(balance);
      }

      final columnHeaders = colorValues.toList()..sort();

      if (columnHeaders.isEmpty) {
        _pivotData = PivotData(
          columnHeaders: [],
          rows: [],
          columnTotals: {},
          grandTotal: 0.0,
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final List<PivotRow> rows = [];
      final Map<String, double> columnTotals = {};

      for (var colorHeader in columnHeaders) {
        columnTotals[colorHeader] = 0.0;
      }

      for (var entry in uniqueMatrices.entries) {
        final itemMatrixId = entry.key;
        final matrix = entry.value;

        final attributes = _getAttributesFromMatrix(matrix);
        if (attributes.isEmpty) continue;

        final rowKey = _buildRowKey(attributes);
        final Map<String, double> columnBalances = {};

        final colorAttributeName = _getColorAttributeNameFromMatrix(matrix);
        if (colorAttributeName == null) continue;

        double matrixBalance = 0.0;
        final balances = balancesByMatrix[itemMatrixId] ?? [];
        for (var bal in balances) {
          matrixBalance += _getBalanceValue(bal);
        }

        for (var colorHeader in columnHeaders) {
          if (colorAttributeName == colorHeader) {
            columnBalances[colorHeader] = matrixBalance;
            if (matrixBalance != 0.0) {
              columnTotals[colorHeader] =
                  (columnTotals[colorHeader] ?? 0.0) + matrixBalance;
            }
          } else {
            columnBalances[colorHeader] = 0.0;
          }
        }

        double rowTotal = 0.0;
        for (var balance in columnBalances.values) {
          if (balance != 0.0) {
            rowTotal += balance;
          }
        }

        rows.add(PivotRow(
          rowKey: rowKey,
          columnBalances: columnBalances,
          rowTotal: rowTotal,
        ));
      }

      rows.sort((a, b) => a.rowKey.compareTo(b.rowKey));

      double grandTotal = 0.0;
      for (var total in columnTotals.values) {
        grandTotal += total;
      }

      _pivotData = PivotData(
        columnHeaders: columnHeaders,
        rows: rows,
        columnTotals: columnTotals,
        grandTotal: grandTotal,
      );
    } catch (e) {
      _pivotData = PivotData(
        columnHeaders: [],
        rows: [],
        columnTotals: {},
        grandTotal: 0.0,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: kPrimaryColor,
        ),
      );
    }

    if (_pivotData.columnHeaders.isEmpty || _pivotData.rows.isEmpty) {
      return Center(
        child: Text(
          Locales.string(context, "No data"),
          style: textNormalStyle,
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(kBlackColor),
          dataRowColor: MaterialStateProperty.resolveWith((states) {
            return null;
          }),
          columns: _buildColumns(),
          rows: _buildRows(),
        ),
      ),
    );
  }

  List<DataColumn> _buildColumns() {
    final List<DataColumn> columns = [];

    columns.add(
      DataColumn(
        label: Text(
          '',
          style: textNormalWhiteStyle.copyWith(fontSize: 14),
        ),
      ),
    );

    for (var colorHeader in _pivotData.columnHeaders) {
      columns.add(
        DataColumn(
          label: Text(
            colorHeader,
            style: textNormalWhiteStyle.copyWith(fontSize: 14),
          ),
          numeric: true,
        ),
      );
    }

    columns.add(
      DataColumn(
        label: Text(
          Locales.string(context, 'grand_total'),
          style: textNormalWhiteStyle.copyWith(fontSize: 14),
        ),
        numeric: true,
      ),
    );

    return columns;
  }

  List<DataRow> _buildRows() {
    final List<DataRow> rows = [];

    for (int index = 0; index < _pivotData.rows.length; index++) {
      final row = _pivotData.rows[index];
      final List<DataCell> cells = [
        DataCell(
          Text(
            row.rowKey,
            style: textNormalStyle.copyWith(fontSize: 12),
          ),
        ),
      ];

      for (var colorHeader in _pivotData.columnHeaders) {
        final balance = row.columnBalances[colorHeader] ?? 0.0;
        cells.add(
          DataCell(
            Text(
              balance != 0.0 ? _numberFormat.format(balance) : "0",
              style: textNormalStyle.copyWith(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        );
      }

      cells.add(
        DataCell(
          Text(
            row.rowTotal != 0.0 ? _numberFormat.format(row.rowTotal) : "0",
            style: textNormalStyle.copyWith(fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
      );

      rows.add(DataRow(cells: cells));
    }

    final totalLabel = Locales.string(context, 'grand_total');
    final List<DataCell> totalCells = [
      DataCell(
        Text(
          totalLabel,
          style: textNormalWhiteStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ];

    for (var colorHeader in _pivotData.columnHeaders) {
      final total = _pivotData.columnTotals[colorHeader] ?? 0.0;
      totalCells.add(
        DataCell(
          Text(
            total != 0.0 ? _numberFormat.format(total) : "0",
            style: textNormalWhiteStyle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    totalCells.add(
      DataCell(
        Text(
          _pivotData.grandTotal != 0.0
              ? _numberFormat.format(_pivotData.grandTotal)
              : "0",
          style: textNormalWhiteStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );

    rows.add(DataRow(
      color: MaterialStateProperty.resolveWith((states) {
        return kGreyColor.withValues(alpha: 0.8);
      }),
      cells: totalCells,
    ));

    return rows;
  }
}

class PivotRow {
  final String rowKey;
  final Map<String, double> columnBalances;
  final double rowTotal;

  PivotRow({
    required this.rowKey,
    required this.columnBalances,
    required this.rowTotal,
  });
}

class PivotData {
  final List<String> columnHeaders;
  final List<PivotRow> rows;
  final Map<String, double> columnTotals;
  final double grandTotal;

  PivotData({
    required this.columnHeaders,
    required this.rows,
    required this.columnTotals,
    required this.grandTotal,
  });
}
