import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../services/api_services.dart';
import 'inventory_row_snapshot.dart';
import 'inventory_themed_cards.dart';
import 'tabs/inventory_movements.dart';
import 'tabs/inventory_quantities.dart';
import 'tabs/matrix_pivot.dart';
import 'tabs/purchase_orders.dart';
import 'tabs/sale_orders.dart';

/// Full-screen detail: summary header + the same five tabs as before.
class InventoryItemDetailPage extends StatefulWidget {
  const InventoryItemDetailPage({
    super.key,
    required this.balanceRow,
    required this.filteredBalances,
    required this.selectedBranch,
    required this.selectedInventoryList,
  });

  final Map<dynamic, dynamic> balanceRow;
  final List<dynamic> filteredBalances;
  final dynamic selectedBranch;
  final dynamic selectedInventoryList;

  @override
  State<InventoryItemDetailPage> createState() =>
      _InventoryItemDetailPageState();
}

class _InventoryItemDetailPageState extends State<InventoryItemDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> itemKardexes = [];
  bool isLoadingKardex = false;
  bool _kardexDirty = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_tabController.index == 0 || _tabController.index == 1) {
        _loadKardex();
      }
    });
  }

  void _onTabChanged() {
    if (!mounted) return;
    if (_tabController.index == 0 || _tabController.index == 1) {
      if (itemKardexes.isEmpty || _kardexDirty) {
        _loadKardex();
      }
    }
  }

  Future<void> _loadKardex() async {
    if (!mounted) return;
    if (_tabController.index != 0 && _tabController.index != 1) return;
    if (!_kardexDirty && itemKardexes.isNotEmpty) return;
    if (isLoadingKardex) return;

    setState(() => isLoadingKardex = true);
    try {
      final id = widget.balanceRow['itemId'];
      final List<dynamic> kardex = await getItemInventory(id);
      if (!mounted) return;
      setState(() {
        itemKardexes = List.from(kardex);
        _kardexDirty = false;
      });
    } catch (e) {
      if (mounted) showError(e.toString(), context);
    } finally {
      if (mounted) setState(() => isLoadingKardex = false);
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  Widget _infoChip(BuildContext context, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: textSmallStyle.fontSize,
              letterSpacing: 0.4,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final snap = InventoryRowSnapshot.fromBalance(widget.balanceRow);

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Material(
        color: scheme.surfaceContainerHighest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.all(kPaddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(
                      Icons.inventory_2_rounded,
                      color: scheme.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          snap.name.isEmpty ? '—' : snap.name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                        ),
                        if (snap.barcode.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            snap.barcode,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontFamily: 'monospace',
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  inventoryQuantityPill(context, snap.quantity),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _infoChip(context, Locales.string(context, 'category'), snap.category),
                  _infoChip(context, Locales.string(context, 'status'), snap.status),
                  _infoChip(
                    context,
                    Locales.string(context, 'minimum_stock'),
                    snap.minStock,
                  ),
                  _infoChip(
                    context,
                    Locales.string(context, 'maximum_stock'),
                    snap.maxStock,
                  ),
                  if (snap.matrix.isNotEmpty)
                    _infoChip(context, Locales.string(context, 'matrix'), snap.matrix),
                ],
              ),
              if (snap.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  snap.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.85),
                        height: 1.35,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 320.ms, curve: Curves.easeOutCubic)
        .slideY(begin: 0.05, end: 0, duration: 320.ms, curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final itemId = (widget.balanceRow['itemId'] ?? '').toString();

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        elevation: 0,
        title: LocaleText(
          'inventory_details',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          const SizedBox(height: 4),
          Material(
            color: scheme.surface,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: kPrimaryColor,
              indicatorWeight: 3,
              labelColor: scheme.onSurface,
              unselectedLabelColor: scheme.onSurface.withValues(alpha: 0.5),
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              tabs: [
                Tab(child: LocaleText('inventory_movements')),
                Tab(child: LocaleText('quantities')),
                Tab(child: LocaleText('purchase_orders')),
                Tab(child: LocaleText('orders_list')),
                Tab(child: LocaleText('matrix_pivot')),
              ],
            ),
          ),
          Expanded(
            child: Material(
              color: scheme.surface,
              child: TabBarView(
                controller: _tabController,
                children: [
                  InventoryMovements(
                    itemKardexes: itemKardexes,
                    itemId: itemId,
                    isLoading: isLoadingKardex,
                  ),
                  InventoryQuantities(
                    itemKardexes: itemKardexes,
                    selectedBranch: widget.selectedBranch ?? signedBranch,
                    selectedBalance: widget.balanceRow,
                    isLoading: isLoadingKardex,
                  ),
                  PurchaseOrders(itemId: itemId),
                  SaleOrderLines(itemId: itemId),
                  MatrixPivot(
                    posBalances: widget.filteredBalances,
                    selectedBalance: widget.balanceRow,
                    selectedBranch: widget.selectedBranch,
                    selectedInventoryList: widget.selectedInventoryList,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide + fade route into [InventoryItemDetailPage].
Route<void> buildInventoryDetailRoute({
  required Map<dynamic, dynamic> balanceRow,
  required List<dynamic> filteredBalances,
  required dynamic selectedBranch,
  required dynamic selectedInventoryList,
}) {
  return PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 340),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (context, animation, secondaryAnimation) {
      return InventoryItemDetailPage(
        balanceRow: balanceRow,
        filteredBalances: filteredBalances,
        selectedBranch: selectedBranch,
        selectedInventoryList: selectedInventoryList,
      );
    },
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
