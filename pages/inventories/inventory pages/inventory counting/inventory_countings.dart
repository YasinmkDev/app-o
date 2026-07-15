import 'package:expandable/expandable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../../constants.dart';
import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import '../../../../services/inventory counting services/i_c_api_services.dart';
import '../../../../widgets/custom_button.dart';
import 'add_inventory_counting.dart';
import 'counting.dart';
import 'counting_info.dart';

class InventoryCountings extends StatefulWidget {
  const InventoryCountings({Key? key}) : super(key: key);

  @override
  State<InventoryCountings> createState() => _InventoryCountingsState();
}

class _InventoryCountingsState extends State<InventoryCountings> {
  final ScrollController scrollController = ScrollController();
  final TextEditingController txtSearch = TextEditingController();

  bool isLoadingMore = false;
  bool isLoading = true;
  bool isInitial = true;
  int offset = 0;

  List<dynamic> inventoryCountings = [];
  List<dynamic> allInventoryCountings = [];

  @override
  void initState() {
    super.initState();
    fetchInventoryCountings();
    scrollController.addListener(scrollListener);
  }

  @override
  void dispose() {
    scrollController.dispose();
    txtSearch.dispose();
    super.dispose();
  }

  Future<void> fetchInventoryCountings() async {
    try {
      final newItemsRaw = await getInventoryCountings(offset);
      var newItems = newItemsRaw is List ? newItemsRaw : <dynamic>[];

      newItems = sortAnything(newItems, 'inventoryDate', descending: true);

      inventoryCountings.addAll(newItems);
      allInventoryCountings.addAll(newItems);
    } catch (error) {
      if (!mounted) return;
      showError(error.toString(), context);
    } finally {
      if (!mounted) return;
      if (isInitial) isInitial = false;
      setState(() => isLoading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      isLoading = true;
      isInitial = true;
      offset = 0;
      inventoryCountings.clear();
      allInventoryCountings.clear();
    });
    await fetchInventoryCountings();
  }

  void scrollListener() async {
    if (isLoadingMore) return;
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent) {
      offset += 30;
      setState(() => isLoadingMore = true);
      await fetchInventoryCountings();
      if (!mounted) return;
      setState(() => isLoadingMore = false);
    }
  }

  void _onSearchChanged(String v) {
    final q = v.trim();
    if (q.isEmpty) {
      setState(() {
        inventoryCountings.clear();
        inventoryCountings.addAll(allInventoryCountings);
      });
      return;
    }
    final filtered = allInventoryCountings.where((item) {
      final no = (item['inventoryNo'] ?? '').toString().toLowerCase();
      final desc = (item['description'] ?? '').toString().toLowerCase();
      return no.contains(q.toLowerCase()) || desc.contains(q.toLowerCase());
    }).toList();
    setState(() => inventoryCountings = filtered);
  }

  @override
  Widget build(BuildContext context) {
    final showAdd = getLocalAdministrationByName(showAddInventoryCountingButtonKey)?['administrationValue'] == 'true';
    final showEdit = getLocalAdministrationByName(showCountingEditButtonKey)?['administrationValue'] == 'true';
    final showView = getLocalAdministrationByName(showCountingViewButtonKey)?['administrationValue'] == 'true';
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: showAdd
          ? FloatingActionButton(
              backgroundColor: cs.primary,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddInventoryCounting()),
                ).then((_) async {
                  setState(() {
                    isLoading = true;
                    offset = 0;
                    inventoryCountings.clear();
                    allInventoryCountings.clear();
                  });
                  await fetchInventoryCountings();
                });
              },
              child: const Icon(Icons.add, color: kWhiteColor),
            )
          : const SizedBox.shrink(),
      body: Column(
        children: [
          _HeaderBar(
            title: Locales.string(context, 'inventory_countings'),
            searchField: _SearchField(
              controller: txtSearch,
              hint: Locales.string(context, 'order_no'),
              onChanged: _onSearchChanged,
              onClear: () {
                txtSearch.clear();
                _onSearchChanged('');
              },
            ),
          ),
          if (isLoading)
            const Expanded(
              child: Center(
                child: CupertinoActivityIndicator(radius: 16, color: kPrimaryColor),
              ),
            )
          else if (inventoryCountings.isEmpty)
            Expanded(
              child: _EmptyState(
                title: Locales.string(context, 'empty'),
                subtitle: Locales.string(context, 'no_countings_yet'),
                onRefresh: _refresh,
              ),
            )
          else
            Expanded(
              child: RefreshIndicator(
                color: cs.primary,
                onRefresh: _refresh,
                child: ListView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingMedium),
                  itemCount: isLoadingMore ? inventoryCountings.length + 1 : inventoryCountings.length,
                  itemBuilder: (context, index) {
                    if (index >= inventoryCountings.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.0),
                        child: Center(
                          child: CupertinoActivityIndicator(radius: 14, color: kPrimaryColor),
                        ),
                      );
                    }
                    final it = inventoryCountings[index] as Map;
                    return _CountingCard(
                      data: it,
                      onOpen: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CountingPage(
                              inventoryCounting: it,
                              isEditing: false,
                            ),
                          ),
                        );
                      },
                      onEdit: showEdit
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CountingPage(
                                    inventoryCounting: it,
                                    isEditing: true,
                                  ),
                                ),
                              );
                            }
                          : null,
                      onView: showView
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CountingInfoPage(inventoryCounting: Map<String, dynamic>.from(it)),
                                ),
                              );
                            }
                          : null,
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.title,
    required this.searchField,
  });

  final String title;
  final Widget searchField;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final Gradient grad = LinearGradient(
      colors: [cs.primary, cs.primary.withValues(alpha: 0.85)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    final isNarrow = MediaQuery.sizeOf(context).width < 380;

    return Container(
      padding: EdgeInsets.only(
        top: 40,
        left: isNarrow ? 10 : 12,
        right: isNarrow ? 10 : 12,
        bottom: 14,
      ),
      decoration: BoxDecoration(
        gradient: grad,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CupertinoNavigationBarBackButton(color: cs.onPrimary),
              Expanded(
                child: Center(
                  child: Text(
                    title,
                    style: textLargeStyle.copyWith(color: cs.onPrimary, fontSize: 18),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              SizedBox(width: isNarrow ? 40 : 48),
            ],
          ),
          const SizedBox(height: 12),
          searchField,
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(24),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (_, value, __) {
          return TextField(
            controller: controller,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: kGreyColor, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: kGreyColor),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear, color: kGreyColor),
                      onPressed: onClear,
                    ),
          filled: true,
          fillColor: cs.surface,
          contentPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 12),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.75)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide(color: cs.onSurface.withValues(alpha: 0.6)),
          ),
            ),
          );
        },
      ),
    );
  }
}

class _CountingCard extends StatelessWidget {
  const _CountingCard({
    required this.data,
    required this.onOpen,
    this.onEdit,
    this.onView,
  });

  final Map data;
  final VoidCallback onOpen;
  final VoidCallback? onEdit;
  final VoidCallback? onView;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final String inventoryNo = (data['inventoryNo'] ?? '').toString();
    final String description = (data['description'] ?? '').toString();
    final String date = (data['inventoryDate'] ?? '').toString();
    final String name = (signedBranch?['name'] ?? '').toString();
    final String inventoryName = (selectedInventory?['name'] ?? '').toString();
    final String userName = (signedUser?.username ?? '').toString();

    return Card(
      elevation: 6,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpandablePanel(
        theme: ExpandableThemeData(
          iconColor: cs.onSurface.withValues(alpha: 0.54),
          tapHeaderToExpand: true,
          hasIcon: true,
        ),
        header: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.primary, width: 4),
                ),
                child: Center(
                  child: Text(
                    inventoryNo,
                    textAlign: TextAlign.center,
                    style: textNormalBlackStyle.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      description.isEmpty ? '—' : description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        _InfoChip(icon: Icons.event, label: date),
                        _InfoChip(icon: Icons.person, label: userName),
                        _InfoChip(icon: Icons.store_mall_directory, label: name),
                        _InfoChip(icon: Icons.inventory_2, label: inventoryName),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        collapsed: const SizedBox.shrink(),
        expanded: Padding(
          padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Row(
            children: [
              _ActionBtn(
                icon: Icons.open_in_new,
                label: Locales.string(context, 'open'),
                onTap: onOpen,
              ),
              const SizedBox(width: 10),
              if (onEdit != null) _ActionBtn(icon: Icons.edit, label: Locales.string(context, 'edit'), onTap: onEdit!),
              if (onEdit != null) const SizedBox(width: 10),
              if (onView != null) _ActionBtn(icon: Icons.visibility, label: Locales.string(context, 'view'), onTap: onView!),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final Color fg = cs.onSurface;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Text(label.isEmpty ? '—' : label, style: TextStyle(fontSize: 12, color: fg)),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: CustomButton(
        padding: 10,
        onTap: onTap,
        widget: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: kWhiteColor, size: 18),
            const SizedBox(width: 6),
            Text(label, style: textNormalWhiteStyle),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.subtitle,
    required this.onRefresh,
  });
  final String title;
  final String subtitle;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: cs.onSurface.withValues(alpha: 0.26)),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: cs.onSurface)),
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.54))),
          const SizedBox(height: 16),
          SizedBox(
            width: 140,
            child: OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
              label: LocaleText('refresh'),
            ),
          ),
        ],
      ),
    );
  }
}
