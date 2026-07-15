// BranchesPage â€” responsive, lighter glass, clear selection

import 'dart:async';
import 'package:resturantpos/constants.dart';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/services/chose_api_integration.dart';

import '../../constants.dart';
import '../../controllers/branches_provider.dart';
import '../../controllers/stations_providers.dart';
import '../../controllers/inventories_provider.dart';
import '../../controllers/selected variables/selected_variables_provider.dart';
import '../../global/global_data.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../repositories/cashtrays/cached_cash_repository.dart';
import '../../services/api_services.dart';
import '../../services/dio_services/server_exceptions.dart';
import '../../services/hive_services.dart';
import '../../services/log_service.dart';
import '../../widgets/custom_button.dart';
import '../splash_screen.dart';
import 'package:provider/provider.dart' as myProvider;

class BranchesPage extends ConsumerStatefulWidget {
  const BranchesPage(
      {Key? key, required this.onSelect, required this.isSelecting})
      : super(key: key);
  final Function onSelect;
  final bool isSelecting;

  @override
  ConsumerState<BranchesPage> createState() => _BranchesPageState();
}

class _BranchesPageState extends ConsumerState<BranchesPage> {
  /// One-step-at-a-time wizard: which step panel is visible (1=Branch, 2=Inventory, 3=Station).
  int _wizardStep = 1;

  // to avoid re-entrancy on fast taps
  bool _branchTapBusy = false;
  bool _stationTapBusy = false;
  bool _inventoryTapBusy = false;
  bool _refreshBusy = false;

  // cash trays cache
  final List _cashTrays = [];
  bool _traysLoading = false;
  Completer<void>? _traysCompleter;

  Future<void> _ensureCashTraysLoaded() async {
    if (_cashTrays.isNotEmpty) return;
    if (_traysLoading) return _traysCompleter?.future;
    _traysLoading = true;
    _traysCompleter = Completer<void>();
    try {
      final trays = await CachedCashTrayRepository().getAllCashTrays();
      _cashTrays
        ..clear()
        ..addAll(trays);
    } catch (e) {
      await LogService()
          .log('ERROR', 'GET cash trays exception', stackTrace: e.toString());
    } finally {
      _traysLoading = false;
      _traysCompleter?.complete();
      _traysCompleter = null;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  bool _selectionIsComplete(SelectionState selection) {
    return selection.selectedBranch != null && selectedInventory != null && selection.selectedStation != null;
  }

  /// A step is reachable only when its prerequisites are met.
  /// Step 1 always; Step 2 needs a branch; Step 3 needs a branch + inventory.
  bool _canNavigateToStep(int step, SelectionState selection) {
    if (step <= 1) return true;
    if (step == 2) return selection.selectedBranch != null;
    return selection.selectedBranch != null && selectedInventory != null;
  }

  void _goToStep(int step, SelectionState selection) {
    if (!_canNavigateToStep(step, selection)) {
      final msg = selection.selectedBranch == null
          ? 'please_select_a_branch'
          : 'please_select_inventory';
      showError(Locales.string(context, msg), context);
      return;
    }
    final newStep = step.clamp(1, 3);
    if (newStep < _wizardStep) {
      if (newStep == 1) {
        ref.read(selectionProvider.notifier).selectInventory(null);
        ref.read(selectionProvider.notifier).selectStation(null);
        ref.read(selectionProvider.notifier).selectCashTray(null);
        selectedInventory = null;
        stationId = "";
        cashTrayId = "";
      } else if (newStep == 2) {
        ref.read(selectionProvider.notifier).selectStation(null);
        ref.read(selectionProvider.notifier).selectCashTray(null);
        stationId = "";
        cashTrayId = "";
      }
    }
    setState(() => _wizardStep = newStep);
  }

  /// Label of the primary action button for the current step.
  String _primaryActionLabelKey(int step) => step == 3 ? 'ok' : 'continue';

  Widget _buildModernListSurface({required Widget child}) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: appButtonRadius,
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _buildSelectableCard({
    required String title,
    String? subtitle,
    required bool selected,
    required VoidCallback onTap,
    required IconData icon,
    bool dimmed = false,
  }) {
    final cs = Theme.of(context).colorScheme;
    final bg = selected ? kPrimaryColor.withValues(alpha: 0.10) : cs.surface;
    final border = selected ? kPrimaryColor : cs.outlineVariant.withValues(alpha: 0.55);
    return Opacity(
      opacity: dimmed ? 0.55 : 1,
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: dimmed ? null : onTap,
          borderRadius: appButtonRadius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.fromLTRB(8, 12, 12, 12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: appButtonRadius,
              // Uniform border (valid with borderRadius); the selection accent
              // is shown via the leading bar + tint + check icon instead.
              border: Border.all(
                color: border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                // Leading accent bar — only visible when selected.
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 4,
                  height: 34,
                  margin: EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: selected ? kPrimaryColor : kTransparentColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    // Toggle: filled primary when selected, muted otherwise.
                    color: selected
                        ? kPrimaryColor
                        : cs.surfaceContainerHighest.withValues(alpha: 0.7),
                    borderRadius: appButtonRadius,
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: selected ? kWhiteColor : cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textNormalBlackStyle.copyWith(
                          fontWeight: FontWeight.w800,
                          color: selected ? kPrimaryColor : cs.onSurface,
                        ),
                      ),
                      if (subtitle != null && subtitle.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textNormalStyle.copyWith(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.chevron_right,
                  size: 20,
                  color: selected ? kPrimaryColor : cs.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isStepCompleted(int step, SelectionState selection) {
    switch (step) {
      case 1:
        return selection.selectedBranch != null;
      case 2:
        return selectedInventory != null;
      case 3:
        return selection.selectedStation != null;
    }
    return false;
  }

  /// A connected 3-node stepper. Fully theme-driven (dynamic colors): the active
  /// and completed states derive from [ColorScheme.primary], so changing the app
  /// theme recolors the whole wizard automatically.
  Widget _buildWizardStepper(SelectionState selection, bool compact) {
    final cs = Theme.of(context).colorScheme;

    Widget node(int step, IconData icon) {
      final isActive = _wizardStep == step;
      final isDone = _isStepCompleted(step, selection) && !isActive;
      final reachable = _canNavigateToStep(step, selection);

      final Color circleColor;
      final Color contentColor;
      final Color ringColor;
      if (isDone) {
        circleColor = kPrimaryColor;
        contentColor = kWhiteColor;
        ringColor = kPrimaryColor;
      } else if (isActive) {
        circleColor = kPrimaryColor.withValues(alpha: 0.14);
        contentColor = kPrimaryColor;
        ringColor = kPrimaryColor;
      } else {
        circleColor = cs.surfaceContainerHighest.withValues(alpha: 0.6);
        contentColor = cs.onSurfaceVariant;
        ringColor = cs.outlineVariant;
      }

      final double dim = compact ? 34 : 40;
      return Opacity(
        opacity: reachable ? 1 : 0.5,
        child: Material(
          color: kTransparentColor,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: reachable ? () => _goToStep(step, selection) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: dim,
              height: dim,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
                border: Border.all(color: ringColor, width: isActive ? 2 : 1.5),
              ),
              child: Center(
                child: isDone
                    ? Icon(Icons.check_rounded, size: dim * 0.5, color: contentColor)
                    : Icon(icon, size: dim * 0.46, color: contentColor),
              ),
            ),
          ),
        ),
      );
    }

    Widget connector(int beforeStep) {
      final filled = _isStepCompleted(beforeStep - 1, selection);
      return Expanded(
        child: Container(
          height: 3,
          margin: EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: filled ? kPrimaryColor : cs.outlineVariant.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      );
    }

    Widget label(int step, String labelKey) {
      final isActive = _wizardStep == step;
      return Expanded(
        child: GestureDetector(
          onTap: () => _goToStep(step, selection),
          behavior: HitTestBehavior.opaque,
          child: LocaleText(
            labelKey,
            textAlign: TextAlign.center,
            style: textNormalBlackStyle.copyWith(
              fontSize: compact ? 11 : 12.5,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              color: isActive ? kPrimaryColor : cs.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            node(1, Icons.store_mall_directory_outlined),
            connector(2),
            node(2, Icons.inventory_2_outlined),
            connector(3),
            node(3, Icons.sensors),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            label(1, 'branches_section_branch'),
            label(2, 'branches_section_inventory'),
            label(3, 'branches_section_station'),
          ],
        ),
      ],
    );
  }

  /// Title + one-line hint shown above the active step's list.
  Widget _buildStepHeading(int step) {
    final cs = Theme.of(context).colorScheme;
    final titleKey = step == 1
        ? 'branches_section_branch'
        : step == 2
            ? 'branches_section_inventory'
            : 'branches_section_station';
    final hintKey = step == 1
        ? 'branches_hint_branch'
        : step == 2
            ? 'branches_hint_inventory'
            : 'branches_hint_station';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 18,
              margin: EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: kPrimaryColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            LocaleText(
              titleKey,
              style: textMediumStyle.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: EdgeInsets.only(left: 12),
          child: LocaleText(
            hintKey,
            style: textNormalStyle.copyWith(
              fontSize: 12.5,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _loadingPlaceholder(String messageKey) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(height: 16),
            LocaleText(
              messageKey,
              style: textNormalStyle.copyWith(color: kGreyColor.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _branchGridError(Object e) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showErrorMessage(_extractErrorMessage(e));
    });
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(kPaddingSmall),
            child: Text(
              _extractErrorMessage(e),
              style: const TextStyle(color: kRedColor),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        sizedBoxWidth5,
        SizedBox(
            height: 30,
            width: 70,
            child: CustomButton(
                padding: 0,
                onTap: () {
                  ref.read(branchesProvider.notifier).refreshBranches();
                },
                widget: Center(
                  child: LocaleText("retry"),
                )))
      ],
    );
  }

  Widget _buildBranchBlock({
    Key? key,
    required AsyncValue branchesAsync,
    required SelectionState selection,
    required SelectionNotifier selectionNotifier,
    required bool tallRows,
    required bool fillGrid,
  }) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: GlassPanel(
            padding: EdgeInsets.zero,
            child: branchesAsync.when(
              data: (branches) {
                final filtered = List<dynamic>.from(branches);
                if (filtered.isEmpty) {
                  return Center(
                    child: LocaleText('branches_no_matches'),
                  );
                }
                return _buildModernListSurface(
                  child: ListView.separated(
                    padding: EdgeInsets.all(6),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, idx) {
                      final selected = Map<String, dynamic>.from(
                          filtered[idx] as Map);
                      final isSelected = selection.selectedBranch != null &&
                          (selection.selectedBranch!["branchId"]?.toString() ??
                                  '') ==
                              (selected["branchId"]?.toString() ?? '');
                      final title = (selected["branchName"] ??
                              selected["name"] ??
                              '')
                          .toString()
                          .trim();
                      final subtitle =
                          (selected["cityName"] ?? selected["address"] ?? '')
                              .toString()
                              .trim();
                      return _buildSelectableCard(
                        title: title.isEmpty
                            ? Locales.string(context, "branch")
                            : title,
                        subtitle: subtitle,
                        selected: isSelected,
                        icon: Icons.store_mall_directory_outlined,
                        onTap: () async {
                          if (_branchTapBusy) return;
                          _branchTapBusy = true;
                          try {
                            await HiveService()
                                .updateSignedBranchId(selected["branchId"]);
                            branchId = selected["branchId"];
                            if (!mounted) return;
                            myProvider.Provider.of<GlobalData>(context,
                                    listen: false)
                                .setSignedBranch(selected);
                            selectionNotifier.selectBranch(selected);
                            selectionNotifier.selectStation(null);
                            selectionNotifier.selectCashTray(null);
                            selectionNotifier.selectInventory(null);
                            selectedInventory = null;
                            await _ensureCashTraysLoaded();
                            if (widget.isSelecting) {
                              widget.onSelect(selected);
                              if (!mounted) return;
                              Navigator.pop(context);
                            } else if (mounted) {
                              setState(() => _wizardStep = 2);
                            }
                          } catch (e) {
                            await LogService().log('ERROR', 'Branch tap',
                                stackTrace: e.toString());
                          } finally {
                            _branchTapBusy = false;
                          }
                        },
                      );
                    },
                  ),
                );
              },
              error: (e, _) => _branchGridError(e),
              loading: () =>
                  _loadingPlaceholder('branches_loading_branches'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _inventoryGridError(Object e) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showErrorMessage(_extractErrorMessage(e));
    });
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(0.0),
            child: Text(
              _extractErrorMessage(e),
              style: const TextStyle(color: kRedColor),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        sizedBoxWidth5,
        SizedBox(
            height: 30,
            width: 70,
            child: CustomButton(
                padding: 0,
                onTap: () {
                  ref
                      .read(filteredInventoriesProvider.notifier)
                      .refreshInventories();
                },
                widget: Center(
                  child: LocaleText("retry"),
                )))
      ],
    );
  }

  Widget _buildInventoryBlock({
    Key? key,
    required AsyncValue inventoriesAsync,
    required SelectionState selection,
    required SelectionNotifier selectionNotifier,
    required bool tallRows,
    required bool fillGrid,
  }) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: GlassPanel(
            padding: EdgeInsets.zero,
            child: inventoriesAsync.when(
              data: (allInv) {
                final forBranch = allInv
                    .where((e) =>
                        e["branchId"] ==
                        selection.selectedBranch!["branchId"])
                    .toList();
                final filtered = forBranch;
                if (filtered.isEmpty) {
                  return Center(
                    child: LocaleText(
                      forBranch.isEmpty
                          ? "no_inventories_for_branch"
                          : "branches_no_matches",
                    ),
                  );
                }
                final selectedInvId =
                    (selection.selectedInventory?["inventoryListId"] ??
                            selection.selectedInventory?["inventory_list_id"])
                        ?.toString();
                return _buildModernListSurface(
                  child: ListView.separated(
                    padding: EdgeInsets.all(6),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, idx) {
                      final inv =
                          Map<String, dynamic>.from(filtered[idx] as Map);
                      final invId =
                          (inv["inventoryListId"] ?? inv["inventory_list_id"])
                              ?.toString();
                      final isSelected = selectedInvId != null &&
                          selectedInvId.isNotEmpty &&
                          selectedInvId == invId;
                      final title = (inv["name"] ?? '')
                          .toString()
                          .trim();
                      final subtitle = (inv["inventoryCode"] ??
                              inv["code"] ??
                              inv["inventory_type"] ??
                              '')
                          .toString()
                          .trim();
                      return _buildSelectableCard(
                        title: title.isEmpty
                            ? Locales.string(context, "inventory")
                            : title,
                        subtitle: subtitle,
                        selected: isSelected,
                        icon: Icons.inventory_2_outlined,
                        dimmed: selection.selectedBranch == null,
                        onTap: () async {
                          if (selection.selectedBranch == null) return;
                          if (_inventoryTapBusy) return;
                          _inventoryTapBusy = true;
                          try {
                            await HiveService().updateInventoryListId(
                                inv["inventoryListId"]);
                            if (!mounted) return;
                            selectedInventory = inv;
                            selectionNotifier.selectInventory(inv);
                            if (mounted) {
                              setState(() => _wizardStep = 3);
                            }
                          } catch (e) {
                            await LogService().log('ERROR', 'Select inventory',
                                stackTrace: e.toString());
                          } finally {
                            _inventoryTapBusy = false;
                          }
                        },
                      );
                    },
                  ),
                );
              },
              error: (e, _) => _inventoryGridError(e),
              loading: () =>
                  _loadingPlaceholder('branches_loading_inventories'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stationGridError(Object e) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showErrorMessage(_extractErrorMessage(e));
    });
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(kPaddingSmall),
            child: Text(
              _extractErrorMessage(e),
              style: const TextStyle(color: kRedColor),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        sizedBoxWidth5,
        SizedBox(
            height: 30,
            width: 70,
            child: CustomButton(
                padding: 0,
                onTap: () {
                  ref.read(stationsProvider.notifier).refresh();
                },
                widget: Center(
                  child: LocaleText("retry"),
                )))
      ],
    );
  }

  Widget _buildStationBlock({
    Key? key,
    required AsyncValue stationsAsync,
    required SelectionState selection,
    required SelectionNotifier selectionNotifier,
    required bool tallRows,
    required bool fillGrid,
  }) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: GlassPanel(
            padding: EdgeInsets.zero,
            child: stationsAsync.when(
              data: (allStations) {
                final stations = allStations
                    .where((e) =>
                        e["branchId"] ==
                        selection.selectedBranch!["branchId"])
                    .toList();
                final filtered = stations;
                if (filtered.isEmpty) {
                  return Center(
                    child: LocaleText(
                      stations.isEmpty
                          ? 'branches_no_stations_branch'
                          : 'branches_no_matches',
                    ),
                  );
                }
                final selectedStationId =
                    (selection.selectedStation?["stationConfigId"] ??
                            selection.selectedStation?["station_config_id"])
                        ?.toString();
                return _buildModernListSurface(
                  child: ListView.separated(
                    padding: EdgeInsets.all(6),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, idx) {
                      final station =
                          Map<String, dynamic>.from(filtered[idx] as Map);
                      final stationIdStr =
                          (station["stationConfigId"] ??
                                  station["station_config_id"])
                              ?.toString();
                      final isSelected = selectedStationId != null &&
                          selectedStationId.isNotEmpty &&
                          selectedStationId == stationIdStr;
                      final title = (station["name"] ?? '')
                          .toString()
                          .trim();
                      final subtitle = (station["stationType"] ??
                              station["deviceName"] ??
                              station["hostName"] ??
                              '')
                          .toString()
                          .trim();
                      return _buildSelectableCard(
                        title: title.isEmpty
                            ? Locales.string(context, "station")
                            : title,
                        subtitle: subtitle,
                        selected: isSelected,
                        icon: Icons.sensors,
                        dimmed: selection.selectedBranch == null,
                        onTap: () async {
                          if (selection.selectedBranch == null) return;
                          if (_stationTapBusy) return;
                          _stationTapBusy = true;
                          try {
                            await _ensureCashTraysLoaded();
                            if (!mounted) return;
                            selectionNotifier.selectStation(station);
                            stationId = station["stationConfigId"] ?? "";
                            await HiveService().updateSignedStationId(
                                station["stationConfigId"]);
                            if (!mounted) return;
                            myProvider.Provider.of<GlobalData>(context,
                                    listen: false)
                                .setSignedStation(station);
                            final cashTray = _cashTrays.firstWhere(
                              (e) => e["cashTrayId"] == station["cashTrayId"],
                              orElse: () => null,
                            );
                            if (cashTray != null) {
                              selectionNotifier.selectCashTray(cashTray);
                              myProvider.Provider.of<GlobalData>(context,
                                      listen: false)
                                  .setSignedCashTray(cashTray);
                              await HiveService().updateSignedCashTrayId(
                                  cashTray["cashTrayId"]);
                            }
                            getCompanyById(
                                selection.selectedBranch!["companyId"]);
                            if (mounted) setState(() {});
                          } catch (e) {
                            await LogService().log('ERROR', 'Station tap',
                                stackTrace: e.toString());
                          } finally {
                            _stationTapBusy = false;
                          }
                        },
                      );
                    },
                  ),
                );
              },
              error: (e, _) => _stationGridError(e),
              loading: () => _loadingPlaceholder('branches_loading_stations'),
            ),
          ),
        ),
      ],
    );
  }

  /// Renders only the currently-active wizard step, with an animated
  /// fade/slide transition between steps.
  Widget _buildActiveStepBody({
    required bool useTallGridRows,
    required AsyncValue branchesAsync,
    required AsyncValue inventoriesAsync,
    required AsyncValue stationsAsync,
    required SelectionState selection,
    required SelectionNotifier selectionNotifier,
  }) {
    final Widget stepChild;
    switch (_wizardStep) {
      case 2:
        stepChild = _buildInventoryBlock(
          key: const ValueKey('step-inventory'),
          inventoriesAsync: inventoriesAsync,
          selection: selection,
          selectionNotifier: selectionNotifier,
          tallRows: useTallGridRows,
          fillGrid: true,
        );
        break;
      case 3:
        stepChild = _buildStationBlock(
          key: const ValueKey('step-station'),
          stationsAsync: stationsAsync,
          selection: selection,
          selectionNotifier: selectionNotifier,
          tallRows: useTallGridRows,
          fillGrid: true,
        );
        break;
      default:
        stepChild = _buildBranchBlock(
          key: const ValueKey('step-branch'),
          branchesAsync: branchesAsync,
          selection: selection,
          selectionNotifier: selectionNotifier,
          tallRows: useTallGridRows,
          fillGrid: true,
        );
    }

    // A keyed subtree is enough to reset scroll position between steps.
    // (Avoid AnimatedSwitcher here: its internal Stack gives loose constraints,
    // which collapses an Expanded ListView so only one row would render.)
    return KeyedSubtree(
      key: ValueKey('wizard-step-$_wizardStep'),
      child: stepChild,
    );
  }

  /// Compact, theme-driven chips that recap the current selection.
  /// Filled chips use [ColorScheme.primary]; empty ones stay muted.
  Widget _buildSelectionChips(SelectionState selection) {
    final branchLabel = (selection.selectedBranch?["branchName"] ??
            selection.selectedBranch?["name"])
        ?.toString();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _summaryChip(
          icon: Icons.store_mall_directory_outlined,
          label: Locales.string(context, "branch"),
          value: branchLabel,
        ),
        _summaryChip(
          icon: Icons.inventory_2_outlined,
          label: Locales.string(context, "inventory"),
          value: selection.selectedInventory?["name"]?.toString(),
        ),
        _summaryChip(
          icon: Icons.sensors,
          label: Locales.string(context, "station"),
          value: selection.selectedStation?["name"]?.toString(),
        ),
        _summaryChip(
          icon: Icons.payments_outlined,
          label: Locales.string(context, "cash_tray"),
          value: selection.selectedCashTray?["name"]?.toString(),
        ),
      ],
    );
  }

  Widget _summaryChip({
    required IconData icon,
    required String label,
    String? value,
  }) {
    final cs = Theme.of(context).colorScheme;
    final filled = value != null && value.trim().isNotEmpty;
    if (!filled) return const SizedBox.shrink();
    final display = value.trim();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 7),
      decoration: BoxDecoration(
        color: filled
            ? kPrimaryColor.withValues(alpha: 0.10)
            : cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: appButtonRadius,
        border: Border.all(
          color: filled
              ? kPrimaryColor.withValues(alpha: 0.45)
              : cs.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 15,
              color: filled ? kPrimaryColor : cs.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: textNormalStyle.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              display,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textNormalStyle.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: filled ? kPrimaryColor : cs.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onRefreshBranchesData() async {
    if (_refreshBusy) return;
    setState(() => _refreshBusy = true);
    try {
      await ref.read(branchesProvider.notifier).refreshBranches();
      if (!mounted) return;
      await ref.read(stationsProvider.notifier).refresh();
      if (!mounted) return;
      await ref.read(filteredInventoriesProvider.notifier).refreshInventories();
    } catch (_) {
      // Errors surface via provider AsyncValue
    } finally {
      if (mounted) setState(() => _refreshBusy = false);
    }
  }

  /// Primary footer button: advances the wizard or finishes on the last step.
  void _onPrimaryAction(SelectionState selection) {
    if (_wizardStep == 1) {
      if (selection.selectedBranch == null) {
        showError(Locales.string(context, "please_select_a_branch"), context);
        return;
      }
      _goToStep(2, selection);
    } else if (_wizardStep == 2) {
      if (selectedInventory == null) {
        showError(Locales.string(context, "please_select_inventory"), context);
        return;
      }
      _goToStep(3, selection);
    } else {
      _onOkTap(selection);
    }
  }

  bool _primaryActionEnabled(SelectionState selection) {
    if (_wizardStep == 1) return selection.selectedBranch != null;
    if (_wizardStep == 2) return selectedInventory != null;
    return _selectionIsComplete(selection);
  }

  void _onOkTap(SelectionState selection) {
    if (!_selectionIsComplete(selection)) {
      if (selection.selectedBranch == null) {
        showError(Locales.string(context, "please_select_a_branch"), context);
        return;
      }
      if (selectedInventory == null) {
        showError(
            Locales.string(context, "please_select_inventory"), context);
        return;
      }
      if (selection.selectedStation == null) {
        showError(
            Locales.string(context, "please_select_station"), context);
        return;
      }
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      CupertinoPageRoute(builder: (_) => const SplashScreen()),
      (route) => false,
    );
  }

  /// Unified wizard footer: selection recap + Back / Refresh / Continue(Finish).
  /// Used both pinned (phone) and inline (tablet/desktop). All accents are
  /// derived from the active [ColorScheme] so the theme drives the colors.
  Widget _buildWizardFooter(
    SelectionState selection,
    double horizontalPad,
    double btnHeight, {
    required bool pinned,
  }) {
    final cs = Theme.of(context).colorScheme;
    final canPrimary = _primaryActionEnabled(selection);
    final isLast = _wizardStep == 3;

    final controls = Row(
      children: [
        if (_wizardStep > 1) ...[
          SizedBox(
            height: btnHeight,
            child: OutlinedButton.icon(
              onPressed: () => _goToStep(_wizardStep - 1, selection),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: LocaleText("back"),
              style: OutlinedButton.styleFrom(
                foregroundColor: kPrimaryColor,
                side: BorderSide(color: kPrimaryColor.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(borderRadius: appButtonRadius),
                padding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        SizedBox(
          height: btnHeight,
          width: btnHeight,
          child: Material(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: appButtonRadius,
            child: InkWell(
              borderRadius: appButtonRadius,
              onTap: _refreshBusy ? null : _onRefreshBranchesData,
              child: Center(
                child: _refreshBusy
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kPrimaryColor,
                        ),
                      )
                    : Icon(Icons.refresh_rounded, color: kPrimaryColor, size: 22),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Opacity(
            opacity: canPrimary ? 1 : 0.6,
            child: SizedBox(
              height: btnHeight,
              child: CustomButton(
                padding: 5,
                width: double.infinity,
                color: canPrimary ? kPrimaryColor : kGreyColor,
                onTap: canPrimary ? () => _onPrimaryAction(selection) : () {},
                widget: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LocaleText(
                        _primaryActionLabelKey(_wizardStep),
                        style: textNormalWhiteStyle,
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        isLast
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        color: kWhiteColor,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSelectionChips(selection),
        if (isLast && !_selectionIsComplete(selection))
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              Locales.string(context, "branches_ok_disabled_hint"),
              style: textNormalStyle.copyWith(
                fontSize: 12,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 12),
        controls,
      ],
    );

    if (!pinned) {
      return GlassPanel(
        padding: EdgeInsets.symmetric(horizontal: horizontalPad, vertical: 12),
        child: body,
      );
    }

    return Material(
      elevation: 8,
      color: cs.surface,
      shadowColor: kBlackColor.withValues(alpha: 0.26),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(horizontalPad, 10, horizontalPad, 10),
          child: body,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // breakpoints
    final size = MediaQuery.of(context).size;
    final isPhone = size.width < 700;
    // The wizard is a single centred column on every screen size.
    final contentMaxW = isPhone ? double.infinity : 760.0;
    final edgePad = isPhone ? 12.0 : 16.0;
    final btnHeight = isPhone ? 46.0 : 50.0;
    final pinFooter = isPhone;

    final selection = ref.watch(selectionProvider);
    final selectionNotifier = ref.read(selectionProvider.notifier);

    final branchesAsync = ref.watch(branchesProvider);
    final hasBranch = selection.selectedBranch != null;

    final stationsAsync = hasBranch
        ? ref.watch(stationsProvider)
        : const AsyncValue<List>.data(const []);
    final inventoriesAsync = hasBranch
        ? ref.watch(filteredInventoriesProvider)
        : const AsyncValue<List>.data(const []);

    // Keep the visible step consistent with prerequisites (e.g. branch cleared).
    if (!_canNavigateToStep(_wizardStep, selection)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final fallback = selection.selectedBranch == null ? 1 : 2;
        if (_wizardStep != fallback) setState(() => _wizardStep = fallback);
      });
    }

    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme.copyWith(
          primary: kPrimaryColor,
          onPrimary: kWhiteColor,
        ),
      ),
      child: Scaffold(
      appBar: AppBar(
        title:  LocaleText(
          'branches',
          style: textLargeStyle.copyWith(color: Theme.of(context).colorScheme.onSurface),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () {
            if (widget.isSelecting) {
              if (mounted) {
                Navigator.pop(context);
              }
              return;
            }
            branchId = "";
            stationId = "";
            cashTrayId = "";
            selectedInventory = null;
            baseUrl = "";
            Navigator.pushAndRemoveUntil(
              context,
              CupertinoPageRoute(
                  builder: (_) => const ChooseApiIntegrationPage()),
              (route) => false,
            );
          },
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: contentMaxW),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                edgePad,
                edgePad,
                edgePad,
                pinFooter ? 0 : edgePad,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(edgePad / 2, 4, edgePad / 2,
                        edgePad),
                    child: _buildWizardStepper(selection, isPhone),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: edgePad),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _buildStepHeading(_wizardStep),
                    ),
                  ),
                  Expanded(
                    child: _buildActiveStepBody(
                      useTallGridRows: size.width < 1100,
                      branchesAsync: branchesAsync,
                      inventoriesAsync: inventoriesAsync,
                      stationsAsync: stationsAsync,
                      selection: selection,
                      selectionNotifier: selectionNotifier,
                    ),
                  ),
                  if (!pinFooter) ...[
                    SizedBox(height: edgePad),
                    _buildWizardFooter(selection, edgePad, btnHeight,
                        pinned: false),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: pinFooter
          ? _buildWizardFooter(selection, edgePad, btnHeight, pinned: true)
          : null,
    ),
    );
  }

  /// Extract error message from exception
  String _extractErrorMessage(Object error) {
    if (error is ServerException) {
      return error.message;
    }
    // Handle regular Exception - extract message if available
    final errorString = error.toString();
    // Remove "Exception: " prefix if present
    if (errorString.startsWith('Exception: ')) {
      return errorString.substring(11);
    }
    return errorString;
  }

  /// Show error message to user
  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: kRedColor,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Dismiss',
            textColor: kWhiteColor,
            onPressed: () {},
          ),
        ),
      );
    }
  }

}

/// lighter glass card used across the page
class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child, this.padding});
  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: appSurfaceRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: kWhiteColor.withValues(alpha: 0.06), // lighter
            borderRadius: appSurfaceRadius,
            border: Border.all(color: kWhiteColor.withValues(alpha: 0.14)),
            boxShadow: [
              BoxShadow(
                color: kBlackColor.withValues(alpha: .10),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
