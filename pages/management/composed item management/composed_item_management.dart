import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/models/composed_item.dart';
import 'package:resturantpos/repositories/composed_item/composed_item_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/global/global_vars.dart';

import 'add_or_edit_composed_item.dart';

class ComposedItemManagementPage extends ConsumerStatefulWidget {
  const ComposedItemManagementPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ComposedItemManagementPage> createState() =>
      _ComposedItemManagementPageState();
}

class _ComposedItemManagementPageState
    extends ConsumerState<ComposedItemManagementPage> {
  bool _isLoading = false;
  final ComposedItemRepository _repository = ComposedItemRepository();
  List<ComposedItem> _composedItems = [];

  @override
  void initState() {
    super.initState();
    _loadComposedItems();
  }

  Future<void> _loadComposedItems() async {
    setState(() => _isLoading = true);
    try {
      final branchIdValue = signedBranch?['branchId'] ?? branchId;
      if (branchIdValue == null || branchIdValue.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('please_select_a_branch'),
              backgroundColor: kRedColor,
            ),
          );
        }
        return;
      }

      final result = await _repository.getAllByBranch(
        branchId: branchIdValue.toString(),
      );
      setState(() {
        _composedItems = (result as List<dynamic>)
            .map((item) => ComposedItem.fromMap(
                Map<String, dynamic>.from(item as Map)))
            .toList();
      });
    } catch (e) {
      await LogService()
          .log('ERROR', 'Load composed items', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_loading_composed_items'),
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

  Future<void> _deleteComposedItem(ComposedItem composedItem) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('delete_composed_item'),
        content: Text(
            '${Locales.string(context, 'are_you_sure_you_want_to_delete_this_composed_item')}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const LocaleText('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: kRedColor),
            child: const LocaleText('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final menuProductItemId = composedItem.menuProductItemId;
      if (menuProductItemId == null || menuProductItemId.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('invalid_composed_item_id'),
              backgroundColor: kRedColor,
            ),
          );
        }
        return;
      }
      final result = await _repository.delete(menuProductItemId.toString());
      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('composed_item_deleted_successfully'),
              backgroundColor: kGreenColor,
            ),
          );
          _loadComposedItems();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(
                  result['message'] ?? 'failed_to_delete_composed_item'),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Delete composed item', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_deleting_composed_item'),
            backgroundColor: kRedColor,
          ),
        );
      }
    }
  }

  // Group composed items by parent item
  Map<String, List<ComposedItem>> _groupByParentItem() {
    final grouped = <String, List<ComposedItem>>{};
    for (var item in _composedItems) {
      final parentItemId = item.parentItemId?.toString() ?? 'unknown';
      if (!grouped.containsKey(parentItemId)) {
        grouped[parentItemId] = [];
      }
      grouped[parentItemId]!.add(item);
    }
    return grouped;
  }

  // Get parent item name from items list
  String _getParentItemName(String? parentItemId) {
    if (parentItemId == null || parentItemId.isEmpty) {
      return Locales.string(context, 'unknown');
    }
    try {
      final parentItem = items.firstWhere(
        (item) =>
            item['item_id'] == parentItemId || item['itemId'] == parentItemId,
        orElse: () => <String, dynamic>{},
      );
      return parentItem['name'] ?? parentItem['item_name'] ?? parentItemId;
    } catch (e) {
      return parentItemId;
    }
  }

  // Get product name from items list
  String _getProductName(String? productId) {
    if (productId == null || productId.isEmpty) {
      return Locales.string(context, 'unknown');
    }
    try {
      final product = items.firstWhere(
        (item) => item['item_id'] == productId || item['itemId'] == productId,
        orElse: () => <String, dynamic>{},
      );
      return product['name'] ?? product['item_name'] ?? productId;
    } catch (e) {
      return productId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final groupedItems = _groupByParentItem();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Custom App Bar
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: kTransparentColor,
            leading: Container(
              margin: EdgeInsets.all(kPaddingSmall),
              decoration: BoxDecoration(
                color: isDark
                    ? kGreyColor.withValues(alpha: 0.8).withValues(alpha: 0.8)
                    : kWhiteColor.withValues(alpha: 0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: isDark ? kWhiteColor : kTextColor,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Container(
                margin: EdgeInsets.all(kPaddingSmall),
                decoration: BoxDecoration(
                  color: isDark
                      ? kGreyColor.withValues(alpha: 0.8).withValues(alpha: 0.8)
                      : kWhiteColor.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: kBlackColor.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.refresh,
                    color: isDark ? kWhiteColor : kTextColor,
                  ),
                  onPressed: _loadComposedItems,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.surfaceContainerHighest,
                      theme.colorScheme.surface,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Decorative circles
                    Positioned(
                      top: -50,
                      right: -50,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kPrimaryColor.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -30,
                      left: -30,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kPrimaryColor.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    // Content
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(kPaddingMedium),
                            decoration: BoxDecoration(
                              color: kPrimaryColor.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.layers_outlined,
                              size: 48,
                              color: kPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          LocaleText(
                            'composed_item_management',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Content
          SliverToBoxAdapter(
            child: _isLoading
                ? const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(child: CupertinoActivityIndicator()),
                  )
                : _composedItems.isEmpty
                    ? Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.layers_outlined,
                                size: 64,
                                color: kGreyColor.withValues(alpha: 0.4),
                              ),
                              const SizedBox(height: 16),
                              const LocaleText(
                                'no_composed_items_found',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: kGreyColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadComposedItems,
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.all(kPaddingMedium),
                          itemCount: groupedItems.length,
                          itemBuilder: (context, index) {
                            final parentItemId =
                                groupedItems.keys.elementAt(index);
                            final itemsInGroup = groupedItems[parentItemId]!;
                            final parentItemName =
                                _getParentItemName(parentItemId);

                            return _ParentItemGroup(
                              parentItemName: parentItemName,
                              parentItemId: parentItemId,
                              items: itemsInGroup,
                              onEdit: (item) async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddOrEditComposedItemPage(
                                        composedItem: item),
                                  ),
                                );
                                if (result == true) {
                                  _loadComposedItems();
                                }
                              },
                              onDelete: _deleteComposedItem,
                              getProductName: _getProductName,
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddOrEditComposedItemPage(),
            ),
          );
          if (result == true) {
            _loadComposedItems();
          }
        },
        icon: const Icon(Icons.add),
        label: const LocaleText('create_composed_item'),
        backgroundColor: kPrimaryColor,
      ),
    );
  }
}

class _ParentItemGroup extends StatelessWidget {
  final String parentItemName;
  final String parentItemId;
  final List<ComposedItem> items;
  final Function(ComposedItem) onEdit;
  final Function(ComposedItem) onDelete;
  final String Function(String?) getProductName;

  const _ParentItemGroup({
    required this.parentItemName,
    required this.parentItemId,
    required this.items,
    required this.onEdit,
    required this.onDelete,
    required this.getProductName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: appSurfaceRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Parent Item Header
          Container(
            padding: EdgeInsets.all(kPaddingMedium),
            decoration: BoxDecoration(
              color: kPrimaryColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.inventory_2, color: kPrimaryColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    parentItemName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? theme.textTheme.titleLarge?.color
                          : kTextColor,
                    ),
                  ),
                ),
                Text(
                  '${items.length} ${Locales.string(context, 'items')}',
                  style: TextStyle(
                    fontSize: 14,
                    color: kGreyColor.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          // Composed Items List
          ...items.map((item) => _ComposedItemCard(
                item: item,
                onEdit: () => onEdit(item),
                onDelete: () => onDelete(item),
                getProductName: getProductName,
              )),
        ],
      ),
    );
  }
}

class _ComposedItemCard extends StatelessWidget {
  final ComposedItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String Function(String?) getProductName;

  const _ComposedItemCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.getProductName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final productName = getProductName(item.productId);
    final quantity = item.quantity ?? 0;
    final isMust = item.isMust ?? false;

    return Card(
      elevation: 1,
      margin: EdgeInsets.all(kPaddingSmall),
      shape: RoundedRectangleBorder(
        borderRadius: appSurfaceRadius,
      ),
      child: InkWell(
        onTap: onEdit,
        borderRadius: appSurfaceRadius,
        child: Padding(
          padding: EdgeInsets.all(kPaddingMedium),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kPrimaryColor.withValues(alpha: 0.1),
                  borderRadius: appSurfaceRadius,
                ),
                child: Icon(
                  Icons.shopping_bag_outlined,
                  color: kPrimaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? theme.textTheme.titleLarge?.color
                            : kTextColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${Locales.string(context, 'quantity')}: $quantity',
                          style: TextStyle(
                            fontSize: 14,
                            color: kGreyColor.withValues(alpha: 0.6),
                          ),
                        ),
                        if (item.matrixCodeName != null && item.matrixCodeName!.isNotEmpty) ...[
                          const SizedBox(width: 12),
                          Text(
                            '${Locales.string(context, 'matrix')}: ${item.matrixCodeName}',
                            style: TextStyle(
                              fontSize: 12,
                              color: kGreyColor.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (isMust)
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
                  decoration: BoxDecoration(
                    color: kOrangeColor.withValues(alpha: 0.2),
                    borderRadius: appSurfaceRadius,
                    border: Border.all(color: kOrangeColor, width: 1),
                  ),
                  child: Text(
                    Locales.string(context, 'required'),
                    style: TextStyle(
                      fontSize: textSmallStyle.fontSize,
                      fontWeight: FontWeight.bold,
                      color: kOrangeColor,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert,
                  color:
                      isDark ? theme.textTheme.titleLarge?.color : kTextColor,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(Icons.edit, size: 20),
                        const SizedBox(width: 8),
                        LocaleText('edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(Icons.delete, size: 20, color: kRedColor),
                        const SizedBox(width: 8),
                        LocaleText('delete',
                            style: const TextStyle(color: kRedColor)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
