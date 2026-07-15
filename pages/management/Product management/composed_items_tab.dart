import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/models/composed_item.dart';
import 'package:resturantpos/repositories/composed_item/composed_item_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/global/global_vars.dart';
import '../composed item management/add_or_edit_composed_item.dart';

class ComposedItemsTab extends ConsumerStatefulWidget {
  final String parentItemId;

  const ComposedItemsTab({
    Key? key,
    required this.parentItemId,
  }) : super(key: key);

  @override
  ConsumerState<ComposedItemsTab> createState() => _ComposedItemsTabState();
}

class _ComposedItemsTabState extends ConsumerState<ComposedItemsTab> {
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

      final result = await _repository.getAllByParentItemId(
        branchId: branchIdValue.toString(),
        parentItemId: widget.parentItemId,
      );
      setState(() {
        _composedItems = result
            .map((item) =>
                ComposedItem.fromMap(Map<String, dynamic>.from(item as Map)))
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
    return Scaffold(
      body: _isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : _composedItems.isEmpty
              ? Center(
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
                )
              : RefreshIndicator(
                  onRefresh: _loadComposedItems,
                  child: ListView.builder(
                    padding: EdgeInsets.all(kPaddingMedium),
                    itemCount: _composedItems.length,
                    itemBuilder: (context, index) {
                      final item = _composedItems[index];
                      return _ComposedItemCard(
                        item: item,
                        onEdit: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddOrEditComposedItemPage(
                                composedItem: item,
                              ),
                            ),
                          );
                          if (result == true) {
                            _loadComposedItems();
                          }
                        },
                        onDelete: () => _deleteComposedItem(item),
                        getProductName: _getProductName,
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddOrEditComposedItemPage(
                parentItemId: widget.parentItemId,
              ),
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
      margin: EdgeInsets.only(bottom: 12),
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
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${Locales.string(context, 'quantity')}: $quantity',
                          style: TextStyle(
                            fontSize: 14,
                            color: kGreyColor.withValues(alpha: 0.6),
                          ),
                        ),
                        if (item.matrixCodeName != null &&
                            item.matrixCodeName!.isNotEmpty) ...[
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
                    if (isMust) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: kPaddingSmall, vertical: 4),
                        decoration: BoxDecoration(
                          color: kPrimaryColor.withValues(alpha: 0.1),
                          borderRadius: appSurfaceRadius,
                        ),
                        child: Text(
                          Locales.string(context, 'required'),
                          style: TextStyle(
                            fontSize: 12,
                            color: kPrimaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: kPrimaryColor),
                onPressed: onEdit,
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: kRedColor),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
