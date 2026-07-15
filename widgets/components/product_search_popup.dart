import 'dart:async';
import 'package:resturantpos/constants.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants.dart';
import 'package:flutter_locales/flutter_locales.dart';
import '../../models/item.dart';
import '../../utils.dart';
import '../../controllers/order/orderline_ui_providers.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import 'order components/drag_payloads.dart';
import 'order components/drag_drop_widgets.dart';

/// Professional Material Design product search popup
/// Shows products in a scrollable list with search, drag-and-drop support
class ProductSearchPopup extends ConsumerStatefulWidget {
  final List<dynamic> products;
  final String initialQuery;
  final Function(Product) onProductSelected;
  final Function(Map<String, dynamic>) onShowProductInfo;
  final AppType? appType;
  final bool isDragDropEnabled;

  const ProductSearchPopup({
    super.key,
    required this.products,
    this.initialQuery = '',
    required this.onProductSelected,
    required this.onShowProductInfo,
    this.appType,
    this.isDragDropEnabled = true,
  });

  @override
  ConsumerState<ProductSearchPopup> createState() => _ProductSearchPopupState();

  /// Show the popup dialog
  static Future<void> show(
    BuildContext context, {
    required List<dynamic> products,
    String initialQuery = '',
    required Function(Product) onProductSelected,
    required Function(Map<String, dynamic>) onShowProductInfo,
    AppType? appType,
    bool isDragDropEnabled = true,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    if (isMobile) {
      return showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: kTransparentColor,
        barrierColor: kBlackColor.withValues(alpha: 0.5),
        isDismissible: true,
        enableDrag: false, // Prevent closing when dragging products
        builder: (context) => ProductSearchPopup(
          products: products,
          initialQuery: initialQuery,
          onProductSelected: onProductSelected,
          onShowProductInfo: onShowProductInfo,
          appType: appType,
          isDragDropEnabled: isDragDropEnabled,
        ),
      );
    } else {
      return showDialog(
        context: context,
        barrierDismissible: true,
        barrierColor: kBlackColor.withValues(alpha: 0.5),
        builder: (context) => Dialog(
          backgroundColor: kTransparentColor,
          insetPadding: EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 600,
              maxHeight: 700,
            ),
            child: ProductSearchPopup(
              products: products,
              initialQuery: initialQuery,
              onProductSelected: onProductSelected,
              onShowProductInfo: onShowProductInfo,
              appType: appType,
              isDragDropEnabled: isDragDropEnabled,
            ),
          ),
        ),
      );
    }
  }
}

class _ProductSearchPopupState extends ConsumerState<ProductSearchPopup> {
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;
  Timer? _debounceTimer;
  List<dynamic> _filteredProducts = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _searchFocusNode = FocusNode();
    _filteredProducts = widget.products;

    // Auto-focus search field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
      if (_searchController.text.isNotEmpty) {
        _performSearch(_searchController.text);
      }
    });

    // Listen to search text changes
    _searchController.addListener(() {
      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 300), () {
        _performSearch(_searchController.text);
      });
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() {
        _filteredProducts = widget.products;
      });
      return;
    }

    String fieldHaystack(dynamic v) =>
        v == null ? '' : v.toString().trim().toLowerCase();

    final filtered = widget.products.where((item) {
      final name = fieldHaystack(item["name"]);
      final barcode = fieldHaystack(item["barcode"]);
      final upcSku = fieldHaystack(item["upc_sku"]);
      final plu = fieldHaystack(item["plu"]);
      return name.contains(q) ||
          barcode.contains(q) ||
          upcSku.contains(q) ||
          plu.contains(q);
    }).toList();

    setState(() {
      _filteredProducts = filtered;
    });
  }

  void _handleProductTap(Map<String, dynamic> item) {
    HapticFeedback.lightImpact();
    widget.onProductSelected(Product.fromJson(item));
    Navigator.of(context).pop();
  }

  void _handleInfoTap(Map<String, dynamic> item) {
    widget.onShowProductInfo(item);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? kGreyColor.withValues(alpha: 0.9) : kWhiteColor;

    final container = Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: isMobile
            ? const BorderRadius.vertical(top: Radius.circular(20))
            : BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header with search bar
          _buildHeader(isMobile, isDark),
          
          // Product list
          Expanded(
            child: _filteredProducts.isEmpty
                ? _buildEmptyState()
                : _buildProductList(isDark, cardColor),
          ),
        ],
      ),
    );

    // Return container directly - barrier will handle rejecting drops on dialog area
    return container;
  }

  Widget _buildHeader(bool isMobile, bool isDark) {
    return Container(
      padding: EdgeInsets.all(kPaddingMedium),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Back button (mobile) or close button (desktop)
          IconButton(
            icon: Icon(isMobile ? Icons.arrow_back : Icons.close),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: isMobile ? 'Back' : 'Close',
          ),
          const SizedBox(width: 8),
          
          // Search field
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              autofocus: true,
              maxLines: 1,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintMaxLines: 1,
                hintText: Locales.string(context, 'search_product'),
                hintStyle: TextStyle(
                  overflow: TextOverflow.ellipsis,
                  color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                ),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _searchFocusNode.requestFocus();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: kGreyColor.withValues(alpha: 0.4) ?? kGreyColor),
                ),
                filled: true,
                fillColor: isDark ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.1),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList(bool isDark, Color? cardColor) {
    return ListView.separated(
      controller: _scrollController,
      padding: EdgeInsets.all(kPaddingMedium),
      itemCount: _filteredProducts.length,
      separatorBuilder: (context, index) => const SizedBox(height: 0),
      itemBuilder: (context, index) {
        final item = _filteredProducts[index];
        return _ProductSearchCard(
          item: item,
          isDark: isDark,
          isDragDropEnabled: widget.isDragDropEnabled,
          onTap: () => _handleProductTap(item),
          onInfoTap: () => _handleInfoTap(item),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
              color: kGreyColor.withValues(alpha: 0.4) ?? kGreyColor,
          ),
          const SizedBox(height: 16),
          Text(
            'No products found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: kGreyColor.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching with a different term',
            style: TextStyle(
              fontSize: 14,
              color: kGreyColor.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// Product card for search popup with image, name, price, and info icon
class _ProductSearchCard extends ConsumerWidget {
  final Map<String, dynamic> item;
  final bool isDark;
  final bool isDragDropEnabled;
  final VoidCallback onTap;
  final VoidCallback onInfoTap;

  const _ProductSearchCard({
    required this.item,
    required this.isDark,
    required this.isDragDropEnabled,
    required this.onTap,
    required this.onInfoTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = (item["name"] ?? "").toString();
    final displayPrice = getDisplayPriceForItem(Map<String, dynamic>.from(item));
    final priceStr = Utils.formatPrice(displayPrice) + "\$";
    final sku = (item["upc_sku"] ?? item["plu"] ?? "").toString().trim();

    final String? b64 = (item["item_image"] ?? item["photo"])?.toString();
    final bool hasImg = b64 != null && b64.isNotEmpty;
    Uint8List? imgBytes;
    if (hasImg) {
      try {
        final cleaned = b64.contains(',') ? b64.split(',').last : b64;
        imgBytes = base64Decode(cleaned);
      } catch (_) {}
    }

    Widget card = Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
          child: Row(
            children: [
              // Product image
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: kGreyColor.withValues(alpha: 0.2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: imgBytes != null
                      ? Image.memory(
                          imgBytes,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildPlaceholderIcon(),
                        )
                      : _buildPlaceholderIcon(),
                ),
              ),
              const SizedBox(width: 16),
              
              // Product name, price, and barcode (if not null)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      priceStr,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: kPrimaryColor,
                      ),
                    ),
                    if (item["barcode"] != null &&
                        item["barcode"].toString().trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item["barcode"].toString().trim(),
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? kGreyColor.withValues(alpha: 0.4) : kGreyColor.withValues(alpha: 0.6),
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              
              // SKU + info icon (right side)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (sku.isNotEmpty)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 130),
                      child: Text(
                        sku,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? kGreyColor.withValues(alpha: 0.4) : kGreyColor.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  if (sku.isNotEmpty) const SizedBox(width: 4),
                  IconButton(
                    icon: Icon(
                      Icons.info_outline,
                      color: kPrimaryColor,
                    ),
                    onPressed: onInfoTap,
                    tooltip: 'Product info',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    final animationsEnabled = getLocalAdministrationByName(
            enableAnimationsKey)?["administrationValue"] ==
        "true";

    // Wrap in Draggable if drag-and-drop is enabled
    if (isDragDropEnabled) {
      final payload = DragPayloadProduct(
        productId: extractProductId(item),
        product: item,
      );

      return Draggable<DragPayload>(
        data: payload,
        onDragStarted: () {
          // Use separate provider for search dialog drags
          ref.read(isDraggingFromSearchProvider.notifier).state = true;
          if (animationsEnabled) {
            HapticFeedback.lightImpact();
          }
        },
        onDragEnd: (details) {
          // Only reset if not dropped on barrier (barrier will handle reset when accepted)
          if (!details.wasAccepted) {
            // Drag was cancelled or dropped outside, reset state but keep dialog open
            ref.read(isDraggingFromSearchProvider.notifier).state = false;
          }
          // Don't close dialog automatically - let user close it manually
        },
        feedback: DragFeedbackContainer(
          child: Container(
            width: 200,
            height: 100,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (imgBytes != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      imgBytes,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        childWhenDragging: DragGhost(child: card),
        child: card,
      );
    }

    return card;
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      color: kGreyColor.withValues(alpha: 0.2),
      child: const Icon(
        Icons.inventory_2,
        size: 40,
        color: kGreyColor,
      ),
    );
  }
}
