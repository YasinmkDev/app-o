import 'dart:async';
import 'package:resturantpos/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/controllers/roles/roles_provider.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/management/administration%20management/modify%20parameter%20tabs/cash_tray_settings.dart';
import 'package:resturantpos/pages/management/administration%20management/modify%20parameter%20tabs/general_settings.dart';
import 'package:resturantpos/pages/management/administration%20management/modify%20parameter%20tabs/inventory_counting_settings.dart';
import 'package:resturantpos/pages/management/administration%20management/modify%20parameter%20tabs/order_settings.dart';
import 'package:resturantpos/pages/management/administration%20management/modify%20parameter%20tabs/payment_settings.dart';

import '../../../constants.dart';
import '../../../data/administration_metadata.dart';
import '../../../global/global_functions.dart';
import '../../../widgets/custom_button.dart';
import 'modify components/custom_measure_setting_card.dart';
import 'modify components/custom_switch_elevated_card.dart';
import 'modify parameter tabs/entry_screen_settings.dart';
import '../../../widgets/components/order components/category_location_selector.dart';
import 'modify parameter tabs/restaurant_settings_tab.dart';

final selectedRoleProvider = StateProvider<Map?>((ref) => null);
final searchQueryProvider = StateProvider<String>((ref) => '');

class ModifyParameters extends ConsumerStatefulWidget {
  const ModifyParameters({Key? key}) : super(key: key);

  @override
  ConsumerState<ModifyParameters> createState() => _ModifyParametersState();
}

class _ModifyParametersState extends ConsumerState<ModifyParameters>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;
  Timer? _searchDebounceTimer;

  Map? selectedRole;

  var roles = [
    {
      "name": "All",
      "value": nullId,
    },
    {
      "name": "Admin",
      "value": nullId,
    },
  ];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tabController = TabController(
        length: selectedAppType == AppType.Waiter ||
                selectedAppType == AppType.Restaurant
            ? 7
            : 6,
        vsync: this);
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();

    // Reset providers when entering the page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(searchQueryProvider.notifier).state = '';
      ref.read(selectedRoleProvider.notifier).state = null;
    });
  }

  // Future<void> loadAdminConfigsForRole(String? roleId) async {
  //   final globalConfigs = await getAdministrations(roleId: null);
  //   final roleConfigs = roleId != null ? await getAdministrations(roleId: roleId) : [];
  //
  //   mergedConfigs = {};
  //
  //   for (final g in globalConfigs) {
  //     mergedConfigs[g["name"]] = {...g, "source": "global"};
  //   }
  //   for (final r in roleConfigs) {
  //     mergedConfigs[r["name"]] = {...r, "source": "role"};
  //   }
  //
  //   setState(() {});
  // }
  @override
  void dispose() {
    // TODO: implement dispose
    _searchDebounceTimer?.cancel();
    _tabController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();

    super.dispose();
  }

  static const _tabPadding = EdgeInsets.symmetric(horizontal: 22, vertical: 6);

  static const double _kNarrowToolbarBreakpoint = 600;
  static const double _kToolbarLeadingWidth = 56;
  /// Shared height for AppBar search + role controls (no floating label on role).
  static const double _kToolbarControlHeight = 48;
  static EdgeInsets _kToolbarInputPadding =
      EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 12);

  bool _isNarrowToolbar(double screenWidth) =>
      screenWidth < _kNarrowToolbarBreakpoint;

  Widget _buildModifyParamsSearchField(
    BuildContext context,
    ThemeData theme,
    bool isDark, {
    double? width,
  }) {
    return SizedBox(
      key: const ValueKey('modify_params_search_container'),
      height: _kToolbarControlHeight,
      width: width,
      child: TextField(
        key: const ValueKey('modify_params_search_field'),
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: (value) {
          _searchDebounceTimer?.cancel();
          _searchDebounceTimer = Timer(const Duration(milliseconds: 300), () {
            if (mounted) {
              ref.read(searchQueryProvider.notifier).state = value;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                FocusScope.of(context).requestFocus(_searchFocusNode);
              });
            }
          });
        },
        style: TextStyle(
          fontSize: 14,
          color: theme.colorScheme.onSurface,
        ),
        decoration: InputDecoration(
          hintText: Locales.string(context, 'Search settings'),
          hintStyle: TextStyle(
            fontSize: 14,
            color: isDark
                ? theme.colorScheme.onSurface.withValues(alpha: 0.65)
                : theme.hintColor,
          ),
          prefixIcon: Icon(
            Icons.search,
            size: 20,
            color: isDark
                ? theme.colorScheme.onSurface.withValues(alpha: 0.7)
                : null,
          ),
          suffixIcon: ref.watch(searchQueryProvider).isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    size: 20,
                    color: isDark
                        ? theme.colorScheme.onSurface.withValues(alpha: 0.7)
                        : null,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    _searchDebounceTimer?.cancel();
                    ref.read(searchQueryProvider.notifier).state = '';
                    _searchFocusNode.requestFocus();
                  },
                )
              : null,
          border: OutlineInputBorder(borderRadius: appSurfaceRadius),
          contentPadding: _kToolbarInputPadding,
          isDense: true,
          filled: true,
          fillColor: isDark
              ? theme.colorScheme.surfaceContainerHigh
              : theme.colorScheme.surface,
        ),
      ),
    );
  }

  Widget _buildModifyParamsRoleField(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    TextStyle labelStyle,
    AsyncValue<List> rolesAsync,
    Map? selectedRole, {
    double? minWidth,
    double? maxWidth,
  }) {
    Widget content = rolesAsync.when(
      data: (roles) {
        final items = <DropdownMenuItem<Map?>>[
          DropdownMenuItem<Map?>(
            value: null,
            child: Text(
              Locales.string(context, 'All Roles'),
              style: labelStyle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ...roles.map<DropdownMenuItem<Map?>>(
            (item) => DropdownMenuItem<Map?>(
              value: item,
              child: Text(
                item['roleName'] ?? '',
                style: labelStyle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ];

        return DropdownButtonFormField<Map?>(
          value: selectedRole,
          items: items,
          isExpanded: true,
          style: labelStyle,
          onChanged: (value) {
            ref.read(selectedRoleProvider.notifier).state = value;
          },
          decoration: InputDecoration(
            hintText: Locales.string(context, 'Select Role'),
            hintStyle: labelStyle.copyWith(
              color: isDark
                  ? theme.colorScheme.onSurface.withValues(alpha: 0.65)
                  : theme.hintColor,
            ),
            border: OutlineInputBorder(borderRadius: appSurfaceRadius),
            contentPadding: _kToolbarInputPadding,
            isDense: true,
            filled: isDark,
            fillColor: isDark
                ? theme.colorScheme.surfaceContainerHigh
                : null,
          ),
          selectedItemBuilder: (context) => [
            Text(
              Locales.string(context, 'All Roles'),
              overflow: TextOverflow.ellipsis,
              style: labelStyle,
            ),
            ...roles.map<Widget>(
              (item) => Text(
                item['roleName'] ?? '',
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ),
          ],
        );
      },
      loading: () => const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (e, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              'Error loading roles: $e',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: labelStyle.copyWith(fontSize: textSmallStyle.fontSize),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            height: 30,
            width: 64,
            child: CustomButton(
              padding: 0,
              onTap: () {
                ref.read(rolesProvider.notifier).refreshData();
              },
              widget: const Center(
                child: LocaleText('Retry'),
              ),
            ),
          ),
        ],
      ),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth ?? 0,
        maxWidth: maxWidth ?? double.infinity,
      ),
      child: SizedBox(height: _kToolbarControlHeight, child: content),
    );
  }

  List<Tab> _buildTabs(BuildContext context, bool withRestaurant) {
    final tabs = <Tab>[
      Tab(
        child: Padding(
          padding: _tabPadding,
          child: Text(
            Locales.string(context, 'General Settings'),
            overflow: TextOverflow.visible,
            softWrap: false,
          ),
        ),
      ),
      Tab(
        child: Padding(
          padding: _tabPadding,
          child: Text(
            Locales.string(context, 'Order Settings'),
            overflow: TextOverflow.visible,
            softWrap: false,
          ),
        ),
      ),
      Tab(
        child: Padding(
          padding: _tabPadding,
          child: Text(
            Locales.string(context, 'Payment Settings'),
            overflow: TextOverflow.visible,
            softWrap: false,
          ),
        ),
      ),
      Tab(
        child: Padding(
          padding: _tabPadding,
          child: Text(
            Locales.string(context, 'Entry Screen Settings'),
            overflow: TextOverflow.visible,
            softWrap: false,
          ),
        ),
      ),
    ];
    if (withRestaurant) {
      tabs.add(
        Tab(
          child: Padding(
            padding: _tabPadding,
            child: Text(
              Locales.string(context, 'Restaurant Settings'),
              overflow: TextOverflow.visible,
              softWrap: false,
            ),
          ),
        ),
      );
    }
    tabs.addAll([
      Tab(
        child: Padding(
          padding: _tabPadding,
          child: Text(
            Locales.string(context, withRestaurant ? 'Cash tray settings' : 'Cash tray Settings'),
            overflow: TextOverflow.visible,
            softWrap: false,
          ),
        ),
      ),
      Tab(
        child: Padding(
          padding: _tabPadding,
          child: Text(
            Locales.string(context, 'in_counting'),
            overflow: TextOverflow.visible,
            softWrap: false,
          ),
        ),
      ),
    ]);
    return tabs;
  }

  @override
  Widget build(BuildContext context) {
    // Navigator.pop(context);
    final rolesAsync = ref.watch(rolesProvider);
    var selectedRole = ref.watch(selectedRoleProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final hasSearchQuery = searchQuery.isNotEmpty;

    final screenWidth = MediaQuery.of(context).size.width;
    final narrowToolbar = _isNarrowToolbar(screenWidth);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
          fontSize: 14,
          color: theme.colorScheme.onSurface,
        ) ??
        TextStyle(
          fontSize: 14,
          color: theme.colorScheme.onSurface,
        );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Theme.of(context).colorScheme.onSurface,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        centerTitle: !narrowToolbar,
        // On narrow screens the title competes with search + role for width; tabs below identify the screen.
        title: narrowToolbar
            ? const SizedBox.shrink()
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                  child: LocaleText(
                    "Modify Parameters",
                    style: textNormalStyle.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: screenWidth < 400 ? 14 : 18,
                    ),
                  ),
                ),
              ),
        // Keep the TabBar mounted at all times so AppBar layout doesn't change
        // while typing (layout changes can steal focus from the search field).
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: IgnorePointer(
            ignoring: hasSearchQuery,
            child: Opacity(
              opacity: hasSearchQuery ? 0.0 : 1.0,
              child: TabBar(
                indicator: BoxDecoration(
                  color: kPrimaryColor,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: kBlackColor.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.label,
                indicatorPadding:
                    EdgeInsets.symmetric(vertical: kPaddingSmall, horizontal: 2),
                padding: EdgeInsets.symmetric(horizontal: 4),
                labelColor: kWhiteColor,
                unselectedLabelColor: Theme.of(context).colorScheme.onSurface,
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: kWhiteColor,
                ),
                unselectedLabelStyle: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: _buildTabs(
                  context,
                  selectedAppType == AppType.Waiter ||
                      selectedAppType == AppType.Restaurant,
                ),
              ),
            ),
          ),
        ),
        actions: [
          if (narrowToolbar)
            SizedBox(
              width: (screenWidth - _kToolbarLeadingWidth - 8).clamp(120.0, screenWidth),
              height: kToolbarHeight,
              child: Padding(
                padding: EdgeInsets.only(right: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 46,
                      child: Align(
                        alignment: Alignment.center,
                        child: _buildModifyParamsSearchField(
                          context,
                          theme,
                          isDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 54,
                      child: Align(
                        alignment: Alignment.center,
                        child: _buildModifyParamsRoleField(
                          context,
                          theme,
                          isDark,
                          labelStyle,
                          rolesAsync,
                          selectedRole,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            _buildModifyParamsSearchField(
              context,
              theme,
              isDark,
              width: (180.0).clamp(120.0, screenWidth * 0.28),
            ),
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: _buildModifyParamsRoleField(
                context,
                theme,
                isDark,
                labelStyle,
                rolesAsync,
                selectedRole,
                minWidth: 140,
                maxWidth: (320.0).clamp(200.0, screenWidth * 0.36),
              ),
            ),
          ],
        ],
      ),
      body: hasSearchQuery
          ? _GlobalSearchResults()
          : TabBarView(
              controller: _tabController,
              children: (selectedAppType == AppType.Waiter ||
                      selectedAppType == AppType.Restaurant)
                  ? [
                      GeneralSettings(),
                      OrderSettings(),
                      PaymentSettings(),
                      EntryScreenSettings(),
                      RestaurantSettings(),
                      CashTraySettings(),
                      InventoryCountingSettings(),
                    ]
                  : [
                      GeneralSettings(),
                      OrderSettings(),
                      PaymentSettings(),
                      EntryScreenSettings(),
                      CashTraySettings(),
                      InventoryCountingSettings(),
                    ]),
    );
  }
}

// Global search results widget that shows all administrations across all tabs
class _GlobalSearchResults extends ConsumerStatefulWidget {
  @override
  ConsumerState<_GlobalSearchResults> createState() =>
      _GlobalSearchResultsState();
}

class _GlobalSearchResultsState extends ConsumerState<_GlobalSearchResults> {
  List<_FilteredAdmin>? _cachedResults;
  String? _lastSearchQuery;

  // Helper to check if value is boolean-like
  bool _isBoolLike(dynamic v) {
    if (v == null) return true;
    final s = v.toString().toLowerCase();
    return s == 'true' || s == 'false' || s == "True" || s == "False";
  }

  // Helper to check if value is number-like
  bool _isNumberLike(dynamic v) {
    if (v == null) return false;
    return double.tryParse(v.toString()) != null;
  }

  // Compute filtered results efficiently
  List<_FilteredAdmin> _computeFilteredResults(
      BuildContext context, String searchQuery) {
    final List<_FilteredAdmin> results = [];
    
    // Track seen administration names to prevent duplicates
    final Set<String> seenNames = {};

    // Pre-compute label texts to avoid repeated calls
    final Map<String, String> labelCache = {};

    for (final element in globalAdministrations) {
      if (element == null) continue;

      final name = element["administrationName"] ?? "";
      if (name.isEmpty) continue;
      
      // Skip if we've already seen this administration name
      if (seenNames.contains(name)) continue;
      seenNames.add(name);

      // Cache label lookup
      final labelText = labelCache.putIfAbsent(
        name,
        () => AdministrationMetadata.label(context, name),
      );

      // Fast search filter - check name first (cheaper)
      if (searchQuery.isNotEmpty) {
        final nameLower = name.toLowerCase();
        if (!nameLower.contains(searchQuery)) {
          // Only check label if name doesn't match
          final labelLower = labelText.toLowerCase();
          if (!labelLower.contains(searchQuery)) {
            continue;
          }
        }
      }

      final value = element["administrationValue"];
      Widget card;

      // Category List Location: use selector (LEFT / NON), not a switch
      if (name == categoryListLocationKey) {
        card = Material(
          color: Theme.of(context).colorScheme.surface,
          elevation: 8,
          shadowColor: kBlackColor.withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: WidgetLocationSelector(
              administration: element,
              options: const ['LEFT', 'RIGHT', 'TOP', 'BOTTOM', 'NON'],
              text: labelText,
            ),
          ),
        );
      } else if (name == defaultMeasureKey) {
        card = CustomMeasureSettingCard(
          administration: element,
          text: name,
        );
      } else if (name == showCustomerSelectionMethodeKey) {
        // Customer selection method is a fixed 0/1/2 choice -> radio selector
        card = CustomChoiceSettingCard(
          administration: element,
          text: name,
          options: customerSelectionMethodOptions,
        );
      } else if (value == null || _isBoolLike(value)) {
        card = CustomSwitchElevatedCard(
          administration: element,
          text: name,
        );
      } else if (_isNumberLike(value)) {
        card = CustomNumberSettingCard(
          administration: element,
          text: name,
        );
      } else {
        // For other types, try to show as boolean
        card = CustomSwitchElevatedCard(
          administration: element,
          text: name,
        );
      }

      final groupKey = AdministrationMetadata.groupKey(name);
      final order = AdministrationMetadata.groupOrderFor(name);

      results.add(_FilteredAdmin(
        card: card,
        groupKey: groupKey,
        order: order,
      ));
    }

    return results;
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

    // Only recompute if search query changed
    if (_cachedResults == null || _lastSearchQuery != searchQuery) {
      _cachedResults = _computeFilteredResults(context, searchQuery);
      _lastSearchQuery = searchQuery;
    }

    if (_cachedResults!.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 64, color: kGreyColor.withValues(alpha: 0.4)),
              const SizedBox(height: 16),
              Text(
                Locales.string(context, 'No results found'),
                style: TextStyle(
                  fontSize: 18,
                  color: kGreyColor.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                Locales.string(context, 'Try a different search term'),
                style: TextStyle(
                  fontSize: 14,
                  color: kGreyColor.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Group results
    final Map<String, _GroupedSettings> grouped = {};
    for (final item in _cachedResults!) {
      final entry = grouped.putIfAbsent(
        item.groupKey,
        () => _GroupedSettings(item.order),
      );
      entry.cards.add(item.card);
    }

    final sortedGroups = grouped.entries.toList()
      ..sort((a, b) => a.value.order.compareTo(b.value.order));

    if (sortedGroups.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 64, color: kGreyColor.withValues(alpha: 0.4)),
              const SizedBox(height: 16),
              Text(
                Locales.string(context, 'No results found'),
                style: TextStyle(
                  fontSize: 18,
                  color: kGreyColor.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                Locales.string(context, 'Try a different search term'),
                style: TextStyle(
                  fontSize: 14,
                  color: kGreyColor.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const double minGroupWidth = 360;
        const double horizontalPadding = 16 * 2;
        const double groupSpacing = 16;
        final double availableWidth = (constraints.maxWidth - horizontalPadding)
            .clamp(200, constraints.maxWidth);

        int groupColumns =
            ((availableWidth + groupSpacing) / (minGroupWidth + groupSpacing))
                .floor();
        groupColumns = groupColumns.clamp(1, 3);

        final double sectionWidth = groupColumns == 1
            ? availableWidth
            : (availableWidth - groupSpacing * (groupColumns - 1)) /
                groupColumns;

        Widget buildGroupSection(MapEntry<String, _GroupedSettings> entry) {
          final cards = entry.value.cards;
          final double internalAvailable = sectionWidth;
          const double minTileWidth = 320;
          const double spacing = 12;
          int internalColumns =
              (internalAvailable / minTileWidth).floor().clamp(1, 3);
          final double tileWidth = internalColumns > 1
              ? (internalAvailable - spacing * (internalColumns - 1)) /
                  internalColumns
              : internalAvailable;

          return SizedBox(
            width: sectionWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
                  child: Text(
                    AdministrationMetadata.groupLabel(context, entry.key),
                    style: TextStyle(
                      color: kTextColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final card in cards)
                      SizedBox(
                        width: tileWidth,
                        child: card,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 12),
          child: Wrap(
            spacing: groupSpacing,
            runSpacing: 16,
            children: [
              for (final entry in sortedGroups) buildGroupSection(entry),
            ],
          ),
        );
      },
    );
  }
}

class _FilteredAdmin {
  final Widget card;
  final String groupKey;
  final int order;

  _FilteredAdmin({
    required this.card,
    required this.groupKey,
    required this.order,
  });
}

class _GroupedSettings {
  _GroupedSettings(this.order);
  final int order;
  final List<Widget> cards = [];
}
