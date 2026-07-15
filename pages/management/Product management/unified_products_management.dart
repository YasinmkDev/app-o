import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/catalogs/combos.dart';
import 'package:resturantpos/pages/management/Product%20management/matrix_management.dart';
import 'package:resturantpos/pages/management/Product%20management/modifiers_page.dart';
import 'package:resturantpos/pages/management/Product%20management/product_management.dart';
import 'package:resturantpos/pages/management/category%20management/categories.dart';
import 'package:resturantpos/pages/management/composed item management/composed_item_management.dart';
import 'package:resturantpos/constants.dart';

class UnifiedProductsManagement extends StatefulWidget {
  const UnifiedProductsManagement({Key? key}) : super(key: key);

  @override
  State<UnifiedProductsManagement> createState() =>
      _UnifiedProductsManagementState();
}

class _UnifiedProductsManagementState extends State<UnifiedProductsManagement>
    with SingleTickerProviderStateMixin {
  late bool _useMatrixEnabled;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _useMatrixEnabled =
        getLocalAdministrationByName(useMatrixKey)?["administrationValue"] ==
            "true";
  }

  @override
  void dispose() => super.dispose();

  List<_ManagementNavItem> _navItems() {
    final items = <_ManagementNavItem>[
      _ManagementNavItem(
        icon: Icons.inventory_2_outlined,
        selectedIcon: Icons.inventory_2,
        localeKey: 'Products',
        page: const ProductsManagement(),
      ),
      _useMatrixEnabled
          ? _ManagementNavItem(
              icon: Icons.grid_view_outlined,
              selectedIcon: Icons.grid_view_rounded,
              localeKey: 'matrix',
              page: const MatrixManagementPage(),
            )
          : _ManagementNavItem(
              icon: Icons.tune_outlined,
              selectedIcon: Icons.tune,
              localeKey: 'Modifiers',
              page: const ModifiersPage(),
            ),
      _ManagementNavItem(
        icon: Icons.category_outlined,
        selectedIcon: Icons.category,
        localeKey: 'Categories',
        page: const CategoriesPage(isSelecting: false),
      ),
      _ManagementNavItem(
        icon: Icons.auto_awesome_outlined,
        selectedIcon: Icons.auto_awesome,
        localeKey: 'Combos',
        page: const ComboPage(),
      ),
      _ManagementNavItem(
        icon: Icons.layers_outlined,
        selectedIcon: Icons.layers_rounded,
        localeKey: 'composed_item_management',
        page: const ComposedItemManagementPage(),
      ),
    ];
    return items;
  }

  Widget _buildTopRail(BuildContext context, List<_ManagementNavItem> items) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scheme.primary,
            scheme.primary.withValues(alpha: 0.86),
          ],
        ),
        border: Border(
          bottom: BorderSide(color: kWhiteColor.withValues(alpha: 0.18)),
        ),
      ),
      padding: EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final selected = index == _selectedIndex;
            return Padding(
              padding: EdgeInsets.only(right: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _selectedIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: kPaddingSmall,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? kWhiteColor.withValues(alpha: 0.18)
                        : kWhiteColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: kWhiteColor.withValues(
                        alpha: selected ? 0.45 : 0.2,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        selected ? item.selectedIcon : item.icon,
                        size: 18,
                        color: kWhiteColor,
                      ),
                      const SizedBox(width: 6),
                      LocaleText(
                        item.localeKey,
                        style: const TextStyle(
                          color: kWhiteColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSideRail(BuildContext context, List<_ManagementNavItem> items) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 96,
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          right: BorderSide(
            color: scheme.outline.withValues(alpha: 0.18),
          ),
        ),
      ),
      child: NavigationRail(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        backgroundColor: kTransparentColor, // container holds the surface color
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        selectedIconTheme: IconThemeData(color: scheme.primary, size: 24),
        unselectedIconTheme: IconThemeData(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
          size: 22,
        ),
        selectedLabelTextStyle: TextStyle(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
          fontSize: textSmallStyle.fontSize,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.9),
          fontWeight: FontWeight.w500,
          fontSize: 10.5,
        ),
        labelType: NavigationRailLabelType.all,
        groupAlignment: -0.9,
        destinations: items
            .map(
              (item) => NavigationRailDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: LocaleText(item.localeKey),
              ),
            )
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _navItems();
    if (_selectedIndex >= items.length) {
      _selectedIndex = 0;
    }
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const LocaleText("Products Management"),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios, color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
      body: isMobile
          ? Column(
              children: [
                _buildTopRail(context, items),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: items.map((e) => e.page).toList(),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                _buildSideRail(context, items),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: KeyedSubtree(
                      key: ValueKey(_selectedIndex),
                      child: items[_selectedIndex].page,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ManagementNavItem {
  const _ManagementNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.localeKey,
    required this.page,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String localeKey;
  final Widget page;
}
