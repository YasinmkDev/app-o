// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'package:resturantpos/constants.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/data/position_data_source.dart';
import 'package:resturantpos/pages/restaurant/ui/table_order_side_bottom_sheet.dart';
import 'package:resturantpos/pages/restaurant/ui/table_order_side_panel.dart';
import 'package:resturantpos/widgets/components/data_grid_component.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../repositories/last_update_repository.dart';
import '../../repositories/tables_repository.dart';
import '../../services/api_services.dart';
import '../../services/background services/background_refresh_service.dart';
import '../../services/dio_services/dio_client.dart';

// Split out logic & UI pieces:
import 'ui/table_dialogs.dart';
import 'ui/table_widgets.dart';

class RestaurantTablesPage extends StatefulWidget {
  const RestaurantTablesPage({Key? key}) : super(key: key);

  @override
  State<RestaurantTablesPage> createState() => _RestaurantTablesPageState();
}

class _RestaurantTablesPageState extends State<RestaurantTablesPage> {
  // Data/state
  List tablePositions = [];
  List allPositions = [];
  List positionZones = [];
  Map? selectedZone;

  // UI state
  final txtSearchTableNumber = TextEditingController();
  final txtSearchTableZone = TextEditingController();
  bool isSummary = false;
  bool detailedTables = false;
  int buttonIndex = 0;

  // Controllers
  final scrollController = ScrollController();
  final dataGridController = ScrollController();
  final sfController = DataGridController();

  // Filters
  late ReservationStatus selectedDropDownItem;

  // Refresh
  Timer? positionRefreshTimer;
  final TablesRepository tablesRepository = TablesRepository();
  DateTime? firstPositionEntryDate;
  bool _isDisposed = false;
  bool _tablesRefreshInFlight = false;

  bool showOrderSidePanel = false;

  var selectedTablePosition;

  // Zoom controls
  final TransformationController _transformationController =
      TransformationController();
  static const double _minScale = 0.5;
  static const double _maxScale = 4.0;
  static const double _zoomStep = 0.3;
  static const String _zoomStorageKey = 'restaurant_tables_zoom_state';
  double _offsetX = 0.0;
  double _offsetY = 0.0;
  bool _hasLoadedZoom = false;
  bool _isLoadingTables = true;

  /// Last open order per position entry (for summary grid). Filled via API.
  final Map<String, Map<String, dynamic>?> _summaryOrderByEntryId = {};
  bool _summaryOrdersLoading = false;

  String? _posIdOf(dynamic m) {
    if (m is! Map) return null;
    final v = m["positionId"] ?? m["position_id"];
    final s = v?.toString();
    if (s == null || s.isEmpty) return null;
    return s;
  }

  dynamic _zoneIdOf(dynamic m) {
    if (m is! Map) return null;
    return m["positionZoneId"] ?? m["position_zone_id"];
  }

  String _zoneLabel(Map zone, BuildContext context) {
    final name = (zone["positionZoneName"] ?? "").toString();
    if (zone["isSystem"] == true) {
      return Locales.string(context, name);
    }
    return name;
  }

  @override
  void initState() {
    super.initState();
    // While user is on tables screen, give tables refresh priority.
    // This prevents conflicts with background refresh (items/users/employees/categories).
    DataRefreshScheduler.instance.pause();
    // Safely set selectedZone only if zones is not empty
    if (zones.isNotEmpty && signedStation?["default_zone_id"] != null) {
      selectedZone = zones.firstWhere(
        (e) => e["positionZoneId"] == (signedStation?["default_zone_id"]),
        orElse: () => null,
      );
    } else {
      selectedZone = null;
    }
    selectedDropDownItem = ReservationStatus.All;
    _isLoadingTables = true;
    _initialize();
  }

  @override
  void reassemble() {
    super.reassemble();
    // Dev-only (runs on hot reload/restart, never in release builds): the State
    // object survives a hot reload with its fields intact, so if the type of
    // `selectedDropDownItem` changed during development the preserved value can
    // fail the ReservationStatus type check in build(). Reassigning it here
    // (setter only, no read of the stale value) lets a hot reload self-heal
    // instead of throwing.
    selectedDropDownItem = ReservationStatus.All;
  }

  Future<void> _initialize() async {
    try {
      // Initialize last entry date (can run in parallel)
      _initLastEntryDate();

      // Load current table entries and the position types (with their card
      // images) in parallel, then wait for both before building the grid.
      await Future.wait([
        _loadCurrentTableEntries(),
        _ensurePositionTypesLoaded(),
      ]);

      // Now that entries are loaded, initialize zones and tables
      _initZonesAndTables();

      // DISABLED: auto-cancelling "orphaned" dine-in orders. The heuristic
      // (cancel any open order whose position_entry_id isn't in the current
      // getCurrentTableEntries set) produces false positives: a table's entry
      // id can rotate across re-check-ins / the multi-tab "New Order" flow while
      // the order is still live, so this would silently cancel a real,
      // just-created order — making its items "vanish" when the table is
      // reopened. Lingering stale orders are a far smaller problem than losing
      // an active order, so this cleanup stays off until it can key off the
      // position (free vs occupied) instead of a single rotating entry id.
      // if (currentTableEntries.isNotEmpty) {
      //   _cancelOrphanedDineInOrders();
      // }

      // Start auto refresh
      _maybeStartAutoRefresh();
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingTables = false;
        });
      }
    }
  }

  Future<void> _initLastEntryDate() async {
    firstPositionEntryDate = await LastUpdateRepository()
        .getLastPositionEntryDate()
        .catchError((_) => null);
    print(firstPositionEntryDate);
    print("is the initial position entry date");
  }

  /// Re-fetch position entries from the server then rebuild the table grid.
  /// Call this after any action that changes table state (check-in, add order,
  /// checkout) so the UI reflects the latest reservation_status immediately.
  ///
  /// Debounced: multiple rapid calls (e.g. several onStateChanged callbacks
  /// fired in the same frame) collapse into a single server fetch.
  Timer? _refreshDebounce;
  Future<void> _refreshFromServer() async {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(const Duration(milliseconds: 300), () async {
      await _loadCurrentTableEntries();
      if (mounted) _reloadAllTables();
    });
  }

  Future<void> _loadCurrentTableEntries() async {
    try {
      currentTableEntries =
          await TablesRepository().getAllCurrentTableEntries(branchId);
      print("Loaded ${currentTableEntries.length} current table entries");
    } catch (e) {
      print("Error loading current table entries: $e");
      currentTableEntries = [];
    }
  }

  /// Loads the full position-type catalogue (with the base64 card images) once.
  ///
  /// The positions returned by `/position/GetByDynamicFilter` carry a nested
  /// `positionType` that can be missing or stripped of its heavy `image_data` /
  /// `image_data_busy` fields, which makes every table fall back to the
  /// placeholder icon. The dedicated `/position/GetAllTypes` endpoint always
  /// returns the images, so we fetch it here and backfill below.
  Future<void> _ensurePositionTypesLoaded() async {
    if (positionTypes.isNotEmpty) return;
    try {
      positionTypes = await tablesRepository.getAllPositionTypes();
      print("Loaded ${positionTypes.length} position types");
    } catch (e) {
      print("Error loading position types: $e");
    }
  }

  /// Backfills each position's `positionType` (with images) from the
  /// [positionTypes] catalogue, keyed by position type id. Skips positions that
  /// already carry image data so a complete server payload is left untouched.
  void _enrichPositionsWithTypes(List list) {
    if (positionTypes.isEmpty) return;

    bool hasImages(dynamic t) =>
        t is Map &&
        (((t['image_data'] ?? '').toString().isNotEmpty) ||
            ((t['image_data_busy'] ?? '').toString().isNotEmpty));

    final byId = <String, Map>{};
    for (final t in positionTypes) {
      if (t is! Map) continue;
      final id = (t['position_type_id'] ?? t['id'])?.toString();
      if (id != null && id.isNotEmpty) byId[id] = t;
    }
    if (byId.isEmpty) return;

    for (final p in list) {
      if (p is! Map) continue;
      if (hasImages(p['positionType'])) continue;
      final embedded = p['positionType'];
      final typeId = (p['positionTypeId'] ??
              p['position_type_id'] ??
              (embedded is Map ? embedded['position_type_id'] : null))
          ?.toString();
      if (typeId == null || typeId.isEmpty) continue;
      final t = byId[typeId];
      if (t != null) p['positionType'] = t;
    }
  }

  void _initZonesAndTables() {
    // Clear existing zones to prevent duplicates
    positionZones.clear();

    // Check if zones are loaded
    if (zones.isEmpty) {
      print("Warning: zones list is empty");
      // Still add "All" and "Summary" options
      positionZones = [
        {"positionZoneName": "all", "isSystem": true},
        {"positionZoneName": "summary", "isSystem": true},
      ];
      buttonIndex = 0; // Default to "All"
      if (mounted) setState(() {});
      return;
    }

    // Sort zones by name
    List sortedZones = [...zones];
    sortedZones = sortAnything(sortedZones, "positionZoneName");

    // Drop zones with blank names so the filter bar shows no empty chips.
    final namedZones = sortedZones.where((z) {
      final n =
          (z is Map ? z["positionZoneName"] : null)?.toString().trim() ?? "";
      return n.isNotEmpty;
    }).toList();

    // Build positionZones with "All" first, then "Summary", then named zones.
    positionZones = [
      {"positionZoneName": "all", "isSystem": true},
      {"positionZoneName": "summary", "isSystem": true},
      ...namedZones,
    ];

    // Set buttonIndex based on selectedZone
    if (selectedZone != null && selectedZone!["positionZoneId"] != null) {
      // Find the index of the selected zone in positionZones
      // Index 0 = "All", Index 1 = "Summary", Index 2+ = zones
      final zoneIndex = positionZones.indexWhere(
        (zone) => zone["positionZoneId"] == selectedZone!["positionZoneId"],
      );
      if (zoneIndex != -1) {
        buttonIndex = zoneIndex;
      } else {
        buttonIndex = 0; // Default to "All" if zone not found
      }
    } else {
      buttonIndex = 0; // Default to "All" if no zone selected
    }

    _reloadAllTables();
  }

  void _reloadAllTables() {
    // Clear existing lists to prevent duplicates
    allPositions.clear();
    tablePositions.clear();

    // Check if positions are loaded
    if (positions.isEmpty) {
      print("Warning: positions list is empty");
      if (mounted) setState(() {});
      return;
    }

    // Work with a local snapshot: only active and on-layout positions, sorted A–Z
    final List localPositions =
        positions.where((e) => isPositionActiveAndOnLayout(e)).toList();
    final List sortedLocal = sortPositionsByNumberOrName(localPositions);

    // Ensure every card has its positionType images (backfill from the
    // position-type catalogue when the list payload omitted them).
    _enrichPositionsWithTypes(sortedLocal);

    // Map currentTableEntries to local positions only (page-scoped)
    _mapCurrentTableEntriesToPositions(sortedLocal);

    allPositions = List.from(sortedLocal);

    // Apply zone filter if one is selected
    if (selectedZone != null && selectedZone!["positionZoneId"] != null) {
      tablePositions = allPositions
          .where((e) => selectedZone!["positionZoneId"] == _zoneIdOf(e))
          .toList();
    } else {
      tablePositions = List.from(sortedLocal);
    }

    if (mounted) {
      setState(() {});
      if (isSummary) {
        _loadSummaryOrders();
      }
      // Load saved zoom on initial load (only for layout view)
      if (!isSummary &&
          selectedZone != null &&
          tablePositions.isNotEmpty &&
          !_hasLoadedZoom) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && tablePositions.isNotEmpty && !_hasLoadedZoom) {
            Future.delayed(const Duration(milliseconds: 300), () {
              if (mounted && !_hasLoadedZoom) {
                _loadSavedZoom();
                _hasLoadedZoom = true;
              }
            });
          }
        });
      }
    }
  }

  void _mapCurrentTableEntriesToPositions(List positionsList) {
    print(
        "Mapping ${currentTableEntries.length} entries to ${positionsList.length} positions");

    if (currentTableEntries.isEmpty) {
      // The server returned no active entries. Clear only stale entries
      // (arrival_time from a previous day) to prevent old sessions from
      // persisting forever. Keep today's entries intact so a just-checked-in
      // table stays occupied even before the server reflects the new session.
      final today = DateTime.now();
      for (var position in positionsList) {
        final entry = position["positionEntry"];
        if (entry == null) continue;
        final arrivalRaw = entry["arrival_time"]?.toString();
        if (arrivalRaw == null) {
          position.remove("positionEntry"); // no date → treat as stale
          continue;
        }
        try {
          // toLocal(): the server may return arrival_time in UTC. Comparing a
          // UTC day against a local-time "today" wrongly drops just-created
          // entries around the day boundary, blanking an occupied table.
          final arrivalDate = DateTime.parse(arrivalRaw).toLocal();
          final isToday = arrivalDate.year == today.year &&
              arrivalDate.month == today.month &&
              arrivalDate.day == today.day;
          if (!isToday) position.remove("positionEntry");
        } catch (_) {
          position.remove("positionEntry"); // unparseable → treat as stale
        }
      }
      return;
    }

    // First, collect all position IDs from currentTableEntries that are valid for today
    final validPositionIds = <String>{};
    int mappedCount = 0;

    // Map entries to positions by position_id / positionId
    for (var entry in currentTableEntries) {
      final positionIdStr = _posIdOf(entry);
      if (positionIdStr == null) {
        print("Entry has null position id, skipping");
        continue;
      }

      // Check if arrival_time is today
      final arrivalTime = entry["arrival_time"];
      bool isValidToday = false;

      if (arrivalTime != null) {
        try {
          // toLocal(): the server may return arrival_time in UTC; compare it in
          // local time so a just-checked-in table isn't treated as "not today"
          // (and dropped) around the day boundary.
          final arrivalDate = DateTime.parse(arrivalTime).toLocal();
          final today = DateTime.now();
          // Only set positionEntry if arrival_time is today
          isValidToday = arrivalDate.year == today.year &&
              arrivalDate.month == today.month &&
              arrivalDate.day == today.day;

          if (!isValidToday) {
            print(
                "Entry for position $positionIdStr has arrival_time not today: $arrivalTime (today: ${today.toString().substring(0, 10)})");
          }
        } catch (e) {
          print("Error parsing arrival_time for position $positionIdStr: $e");
          isValidToday = false;
        }
      } else {
        print("Entry for position $positionIdStr has null arrival_time");
      }

      if (isValidToday) {
        validPositionIds.add(positionIdStr);

        // Try to find position by comparing as strings
        final position = positionsList.firstWhere(
          (p) {
            return _posIdOf(p) == positionIdStr;
          },
          orElse: () => null,
        );

        if (position != null) {
          position["positionEntry"] = entry;
          mappedCount++;
          print(
              "Mapped entry to position ${position["number"]} (id: $positionIdStr)");
        } else {
          print(
              "Position not found for entry with position_id: $positionIdStr");
        }
      }
    }

    print("Successfully mapped $mappedCount entries to positions");

    // Now remove positionEntry from positions that are not in the valid list
    for (var position in positionsList) {
      final positionId = _posIdOf(position);
      if (positionId != null && !validPositionIds.contains(positionId)) {
        if (position.containsKey("positionEntry")) {
          position.remove("positionEntry");
        }
      }
    }
  }

  /// Cancel any open dine-in orders whose position_entry_id is no longer active.
  ///
  /// Only orders with a real (non-null, non-zero) entry ID that is absent from
  /// [currentTableEntries] are cancelled — orders with a null/zeroed entry ID
  /// are left alone since we can't safely determine whether they're stale.
  ///
  /// Currently unreferenced — the call site in _initialize() is disabled because
  /// this canceled live orders (see note there). Kept for a future, position-
  /// aware reimplementation.
  // ignore: unused_element
  Future<void> _cancelOrphanedDineInOrders() async {
    try {
      // Collect active entry IDs (normalised to lower-case for comparison).
      final activeEntryIds = <String>{};
      for (final entry in currentTableEntries) {
        final id = (entry["position_entry_id"] ?? entry["positionEntryId"])
            ?.toString()
            .toLowerCase();
        if (id != null && id.isNotEmpty && id != nullId.toLowerCase()) {
          activeEntryIds.add(id);
        }
      }

      // Fetch all open dine-in orders for this branch (offset 0, no pagination
      // needed — there should never be thousands of simultaneously open tables).
      final openDineInOrders = await getSaleOrdersByDynamic(
        "0", // status = Opened
        0,
        orderTypeId: 0, // DineIn
      ).catchError((_) => <dynamic>[]);

      for (final order in openDineInOrders) {
        final entryId = (order["position_entry_id"] ?? order["positionEntryId"])
            ?.toString()
            .toLowerCase();

        // Skip if no entry ID or the all-zeros placeholder — can't be sure it's stale.
        if (entryId == null ||
            entryId.isEmpty ||
            entryId == nullId.toLowerCase()) {
          continue;
        }

        // Skip if the entry is still active.
        if (activeEntryIds.contains(entryId)) continue;

        // Orphaned — cancel on the server (fire-and-forget, one at a time).
        final orderId = order["order_id"];
        if (orderId == null) continue;
        debugPrint(
            'Auto-cancelling orphaned dine-in order $orderId (entry $entryId)');
        await cancelOrder(orderId).catchError((e) {
          debugPrint('Auto-cancel order $orderId failed: $e');
        });
      }
    } catch (e) {
      debugPrint('_cancelOrphanedDineInOrders error: $e');
    }
  }

  void _maybeStartAutoRefresh() async {
    final adValue = getLocalAdministrationByName(tableRefreshIntervalKey);
    if (positions.isEmpty ||
        adValue == null ||
        adValue["administrationValue"] == null) return;

    final fetchInterval =
        Duration(seconds: int.parse(adValue["administrationValue"]));
    positionRefreshTimer?.cancel();
    positionRefreshTimer = Timer.periodic(fetchInterval, (_) async {
      if (_isDisposed) {
        print("Widget disposed, stopping timer");
        positionRefreshTimer?.cancel();
        return;
      }

      // Prevent reentrancy: if previous tick is still running, skip this one
      if (_tablesRefreshInFlight) {
        print("Tables refresh already in flight, skipping this tick");
        return;
      }

      _tablesRefreshInFlight = true;
      try {
        print("refreshing tables");
        final DateTime? lastUpdated = await LastUpdateRepository()
            .getLastPositionEntryDate()
            .catchError((_) => null);
        print(lastUpdated);
        if (lastUpdated == null || firstPositionEntryDate == null) return;

        if (!lastUpdated.isAfter(firstPositionEntryDate!)) return;

        firstPositionEntryDate = lastUpdated;
        final zoneId = selectedZone?["positionZoneId"] ?? nullId;
        final bgOptions = DioClient().bgOptions();
        final entries = await tablesRepository
            .getCurrentTableEntries(
                branchId, zoneId, lastUpdated.toIso8601String(),
                options: bgOptions)
            .catchError((_) => null);

        if (entries == null) return;

        for (final entry in entries) {
          final position = positions.firstWhere(
            (e) => _posIdOf(e) == _posIdOf(entry),
            orElse: () => null,
          );
          if (position == null) continue;

          void _applyTo(List list) {
            final idx = list.indexWhere((p) => _posIdOf(p) == _posIdOf(entry));
            if (idx != -1) list[idx]["positionEntry"] = entry;
          }

          _applyTo(tablePositions);
          _applyTo(allPositions);
        }
        if (mounted && !_isDisposed) {
          setState(() {});
          if (isSummary) _loadSummaryOrders();
        }
      } finally {
        _tablesRefreshInFlight = false;
      }
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    positionRefreshTimer?.cancel();
    positionRefreshTimer = null;
    _refreshDebounce?.cancel();
    print("Timer cancelled and disposed");
    // Restore background refresh when leaving tables screen.
    DataRefreshScheduler.instance.resume();
    scrollController.dispose();
    dataGridController.dispose();
    sfController.dispose();
    txtSearchTableNumber.dispose();
    txtSearchTableZone.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  // Calculate offset to normalize positions (make minX and minY = 0)
  void _calculateOffset() {
    if (tablePositions.isEmpty) {
      _offsetX = 0.0;
      _offsetY = 0.0;
      return;
    }

    double minX = double.infinity;
    double minY = double.infinity;

    for (var table in tablePositions) {
      final x = double.tryParse(table["locationX"]?.toString() ?? "0") ?? 0.0;
      final y = double.tryParse(table["locationY"]?.toString() ?? "0") ?? 0.0;

      minX = minX < x ? minX : x;
      minY = minY < y ? minY : y;
    }

    // If minX or minY is negative, we need to offset to make them 0
    _offsetX = minX < 0 ? -minX : 0.0;
    _offsetY = minY < 0 ? -minY : 0.0;
  }

  // Calculate the bounding box of all tables (after offset)
  Map<String, double> _calculateTableBounds() {
    if (tablePositions.isEmpty) {
      return {
        'minX': 0.0,
        'minY': 0.0,
        'maxX': 1000.0,
        'maxY': 1000.0,
      };
    }

    // Recalculate offset
    _calculateOffset();

    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    // Table item size (approximate)
    const double tableWidth = 150.0;
    const double tableHeight = 150.0;

    for (var table in tablePositions) {
      final x = double.tryParse(table["locationX"]?.toString() ?? "0") ?? 0.0;
      final y = double.tryParse(table["locationY"]?.toString() ?? "0") ?? 0.0;

      // Apply offset to normalize positions
      final normalizedX = x + _offsetX;
      final normalizedY = y + _offsetY;

      minX = minX < normalizedX ? minX : normalizedX;
      minY = minY < normalizedY ? minY : normalizedY;
      maxX =
          maxX > (normalizedX + tableWidth) ? maxX : (normalizedX + tableWidth);
      maxY = maxY > (normalizedY + tableHeight)
          ? maxY
          : (normalizedY + tableHeight);
    }

    // Add padding around the bounding box
    const double padding = 100.0;
    return {
      'minX': minX - padding,
      'minY': minY - padding,
      'maxX': maxX + padding,
      'maxY': maxY + padding,
    };
  }

  // Build table container with dynamic size based on table positions
  Widget _buildTableContainer(double screenWidth, double screenHeight) {
    if (tablePositions.isEmpty) {
      return SizedBox(
        width: screenWidth * 1.5,
        height: screenHeight * 1.5,
      );
    }

    final bounds = _calculateTableBounds();
    final contentWidth = bounds['maxX']! - bounds['minX']!;
    final contentHeight = bounds['maxY']! - bounds['minY']!;

    // Ensure minimum size but allow larger if needed
    final containerWidth = contentWidth < screenWidth * 1.5
        ? screenWidth * 1.5
        : (contentWidth + 200);
    final containerHeight = contentHeight < screenHeight * 1.5
        ? screenHeight * 1.5
        : (contentHeight + 200);

    // Recalculate offset before building
    _calculateOffset();

    return SizedBox(
      width: containerWidth,
      height: containerHeight,
      child: Stack(
        children: tablePositions.map((table) {
          final x =
              double.tryParse(table["locationX"]?.toString() ?? "0") ?? 0.0;
          final y =
              double.tryParse(table["locationY"]?.toString() ?? "0") ?? 0.0;
          // Apply offset to normalize positions (make all positive)
          final normalizedX = x + _offsetX;
          final normalizedY = y + _offsetY;
          return Positioned(
            left: normalizedX,
            top: normalizedY,
            child: SizedBox(
              width: 150,
              height: 150,
              child: TableCard(
                table: table,
                detailed: detailedTables,
                onTap: () => showNomanDialog(
                  context: context,
                  tablePosition: table,
                  tablePositions: tablePositions,
                  allPositions: allPositions,
                  onStateChanged: () {
                    _refreshFromServer();
                  },
                  onShowProductsPressed: () {
                    handleShowPanelPressed(table);
                  },
                ),
                onLongPress: () => openAddOrderDirect(
                  context: context,
                  tablePosition: table,
                  tablePositions: tablePositions,
                  allPositions: allPositions,
                  onStateChanged: () {
                    _refreshFromServer();
                  },
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Zoom functions
  void _zoomIn() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final newScale = (currentScale + _zoomStep).clamp(_minScale, _maxScale);
    _setZoom(newScale);
  }

  void _zoomOut() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final newScale = (currentScale - _zoomStep).clamp(_minScale, _maxScale);
    _setZoom(newScale);
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  void _fitToView() {
    if (tablePositions.isEmpty) {
      _resetZoom();
      return;
    }

    final bounds = _calculateTableBounds();
    final contentWidth = bounds['maxX']! - bounds['minX']!;
    final contentHeight = bounds['maxY']! - bounds['minY']!;

    // Handle edge case where all tables are at same position or invalid bounds
    if (contentWidth <= 0 ||
        contentHeight <= 0 ||
        !contentWidth.isFinite ||
        !contentHeight.isFinite ||
        contentWidth.isInfinite ||
        contentHeight.isInfinite) {
      _resetZoom();
      return;
    }

    final contentCenterX = bounds['minX']! + contentWidth / 2;
    final contentCenterY = bounds['minY']! + contentHeight / 2;

    // Get viewport dimensions
    final viewportWidth = getWidth(context);
    final viewportHeight = getHeight(context);

    // Calculate scale to fit content in viewport with padding
    const padding = 50.0;
    final scaleX = (viewportWidth - padding * 2) / contentWidth;
    final scaleY = (viewportHeight - padding * 2) / contentHeight;
    final scale =
        (scaleX < scaleY ? scaleX : scaleY).clamp(_minScale, _maxScale * 0.9);

    // Calculate translation to center content
    final translationX = viewportWidth / 2 - contentCenterX * scale;
    final translationY = viewportHeight / 2 - contentCenterY * scale;

    // Create transformation matrix
    final matrix = Matrix4.identity()
      ..translate(translationX, translationY)
      ..scale(scale);

    _transformationController.value = matrix;
  }

  void _setZoom(double scale) {
    final currentMatrix = _transformationController.value;

    // Get viewport center in screen coordinates
    final viewportCenter = Offset(
      getWidth(context) / 2,
      getHeight(context) / 2,
    );

    // Convert viewport center to scene coordinates using inverse matrix
    final invertedMatrix = Matrix4.inverted(currentMatrix);
    final scenePoint = _transformPoint(invertedMatrix, viewportCenter);

    // Calculate new translation to keep the focal point in place
    final newTranslation = Offset(
      viewportCenter.dx - scenePoint.dx * scale,
      viewportCenter.dy - scenePoint.dy * scale,
    );

    // Create new transformation matrix
    final newMatrix = Matrix4.identity()
      ..translate(newTranslation.dx, newTranslation.dy)
      ..scale(scale);

    _transformationController.value = newMatrix;
  }

  // Helper method to transform a point using a Matrix4
  Offset _transformPoint(Matrix4 matrix, Offset point) {
    final x = point.dx;
    final y = point.dy;

    // Matrix4 transform: result = matrix * [x, y, 0, 1]
    final resultX = matrix[0] * x + matrix[4] * y + matrix[12];
    final resultY = matrix[1] * x + matrix[5] * y + matrix[13];

    return Offset(resultX, resultY);
  }

  // Load saved zoom state from local storage
  Future<void> _loadSavedZoom() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final zoomDataStr = prefs.getString(_zoomStorageKey);

      if (zoomDataStr != null) {
        print('=== Loading Saved Zoom ===');
        final zoomData = jsonDecode(zoomDataStr) as Map<String, dynamic>;
        final scale = (zoomData['scale'] as num).toDouble();
        final translationX = (zoomData['translationX'] as num).toDouble();
        final translationY = (zoomData['translationY'] as num).toDouble();

        // Clamp scale to valid range
        final clampedScale = scale.clamp(_minScale, _maxScale);

        // Ensure tables are ready before applying saved zoom
        if (tablePositions.isNotEmpty) {
          // Create the saved transformation matrix
          final savedMatrix = Matrix4.identity()
            ..translate(translationX, translationY)
            ..scale(clampedScale);

          // Apply directly (no animation)
          _transformationController.value = savedMatrix;
          print(
              'Loaded saved zoom: scale=$clampedScale, translation=($translationX, $translationY)');
        } else {
          // If tables not ready, wait and try again
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && tablePositions.isNotEmpty) {
              final savedMatrix = Matrix4.identity()
                ..translate(translationX, translationY)
                ..scale(clampedScale);
              _transformationController.value = savedMatrix;
              print(
                  'Loaded saved zoom (delayed): scale=$clampedScale, translation=($translationX, $translationY)');
            }
          });
        }
      } else {
        // No saved zoom, fit to view instead
        print('=== No saved zoom found, fitting to view ===');
        if (tablePositions.isNotEmpty) {
          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted) {
              _fitToView();
            }
          });
        }
      }
    } catch (e) {
      print('Error loading zoom: $e');
      // On error, fit to view
      if (tablePositions.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) {
            _fitToView();
          }
        });
      }
    }
  }

  /// Loads last open order per busy table for the summary grid (customer, totals, payments, etc.).
  Future<void> _loadSummaryOrders() async {
    if (!isSummary || !mounted) return;
    final busy = tablePositions.where((p) {
      if (p is! Map) return false;
      return p['positionEntry'] != null;
    }).toList();
    if (busy.isEmpty) {
      if (mounted) {
        setState(() {
          _summaryOrdersLoading = false;
          _summaryOrderByEntryId.clear();
        });
      }
      return;
    }

    setState(() => _summaryOrdersLoading = true);

    const batchSize = 6;
    final next = <String, Map<String, dynamic>?>{};

    for (var i = 0; i < busy.length; i += batchSize) {
      final batch = busy.skip(i).take(batchSize);
      await Future.wait(batch.map((p) async {
        if (p is! Map) return;
        final entry = p['positionEntry'];
        if (entry is! Map) return;
        final id = entry['position_entry_id']?.toString();
        if (id == null || id.isEmpty || id == nullId) return;
        try {
          final order = await getLastOrderOfPosition(
            id,
            0,
            context,
            showPaymentOrder: true,
          );
          next[id] = order == null ? null : Map<String, dynamic>.from(order);
        } catch (_) {
          next[id] = null;
        }
      }));
      if (!mounted) return;
    }

    if (!mounted) return;
    setState(() {
      _summaryOrderByEntryId
        ..clear()
        ..addAll(next);
      _summaryOrdersLoading = false;
    });
  }

  void _onZoneTap(int index) {
    if (allPositions.isEmpty) {
      print("Warning: allPositions is empty, cannot filter");
      return;
    }

    buttonIndex = index;
    if (index == 0) {
      // All
      isSummary = false;
      selectedZone = null;
      tablePositions = List.from(allPositions);
    } else if (index == 1) {
      // Summary
      isSummary = true;
      selectedZone = null;
      tablePositions = List.from(allPositions);
    } else {
      // Zone item
      isSummary = false;
      selectedZone = positionZones[index];
      if (selectedZone != null && selectedZone!["positionZoneId"] != null) {
        tablePositions = allPositions
            .where((e) => selectedZone!["positionZoneId"] == _zoneIdOf(e))
            .toList();
      } else {
        // Fallback to all positions if zone is invalid
        tablePositions = List.from(allPositions);
      }
    }

    // Apply status filter if one is selected
    if (selectedDropDownItem != ReservationStatus.All) {
      tablePositions = tablePositions
          .where((e) =>
              (e["positionEntry"]?["reservation_status"]) ==
              selectedDropDownItem.value)
          .toList();
    }

    if (mounted) {
      setState(() {});
      if (isSummary) {
        _loadSummaryOrders();
      }
      // Don't change zoom when switching zones - keep current zoom state
    }
  }

  void _filterByStatus(ReservationStatus value) {
    if (allPositions.isEmpty) {
      print("Warning: allPositions is empty, cannot filter");
      return;
    }

    selectedDropDownItem = value;

    // Start with base list filtered by zone
    List baseList;
    if (selectedZone == null || selectedZone!["positionZoneId"] == null) {
      baseList = List.from(allPositions);
    } else {
      baseList = allPositions
          .where((e) => selectedZone!["positionZoneId"] == _zoneIdOf(e))
          .toList();
    }

    // Then apply status filter
    if (value == ReservationStatus.All) {
      tablePositions = baseList;
    } else {
      tablePositions = baseList
          .where(
              (e) => (e["positionEntry"]?["reservation_status"]) == value.value)
          .toList();
    }

    if (mounted) {
      setState(() {});
      if (isSummary) _loadSummaryOrders();
    }
  }

  /// Filters [tablePositions] by the search term, respecting the current zone
  /// and status selection. Extracted from the inline header field so the header
  /// markup can live in the shared [TablesHeader] widget.
  void _onSearchChanged(String v) {
    if (allPositions.isEmpty) {
      print("Warning: allPositions is empty, cannot search");
      if (mounted) setState(() {});
      return;
    }

    // Base list = positions of the selected zone (or all zones).
    List baseList;
    if (selectedZone == null || selectedZone!["positionZoneId"] == null) {
      baseList = List.from(allPositions);
    } else {
      baseList = allPositions
          .where((e) => selectedZone!["positionZoneId"] == _zoneIdOf(e))
          .toList();
    }

    // Apply the status filter.
    if (selectedDropDownItem != ReservationStatus.All) {
      baseList = baseList
          .where((e) =>
              (e["positionEntry"]?["reservation_status"]) ==
              selectedDropDownItem.value)
          .toList();
    }

    // Apply the search term (empty term keeps the zone+status base list).
    final term = v.trim().toLowerCase();
    if (term.isEmpty) {
      tablePositions = baseList;
    } else {
      tablePositions = baseList
          .where((p) =>
              (p["number"] ?? '').toString().toLowerCase().contains(term))
          .toList();
    }

    if (mounted) setState(() {});
  }

  Widget _buildSummaryDataGrid(BuildContext context) {
    final hasBusy = tablePositions.any((p) {
      if (p is! Map) return false;
      return p['positionEntry'] != null;
    });

    if (_summaryOrdersLoading && hasBusy) {
      final cs = Theme.of(context).colorScheme;
      final tt = Theme.of(context).textTheme;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: cs.primary),
            const SizedBox(height: 12),
            LocaleText(
              'summary_loading_orders',
              textAlign: TextAlign.center,
              style: tt.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ) ??
                  TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
            ),
          ],
        ),
      );
    }

    final summaryDataSource = PositionDataSource(
      positions: tablePositions,
      lastOrderByEntryId: _summaryOrderByEntryId,
    );

    return ReusableDataGrid(
      fillHeight: true,
      gridPadding: EdgeInsets.zero,
      columnNames: TableSummaryGridColumns.keys,
      dataSource: summaryDataSource,
      allowSort: false,
      rowHeight: 56,
      headerRowHeight: 42,
      columnWidthMode: ColumnWidthMode.fill,
      onCellTap: (DataGridCellTapDetails details) {
        if (details.rowColumnIndex.rowIndex < 1) return;
        final rowIndex = details.rowColumnIndex.rowIndex - 1;
        final position = summaryDataSource.getPositionAtIndex(rowIndex);
        if (position != null) {
          showNomanDialog(
            context: context,
            tablePosition: position,
            tablePositions: tablePositions,
            allPositions: allPositions,
            onStateChanged: () {
              if (mounted) setState(() {});
            },
            onShowProductsPressed: () {
              handleShowPanelPressed(position);
            },
          );
        }
      },
      onCellLongPress: (DataGridCellLongPressDetails details) {
        if (details.rowColumnIndex.rowIndex < 1) return;
        final rowIndex = details.rowColumnIndex.rowIndex - 1;
        final position = summaryDataSource.getPositionAtIndex(rowIndex);
        if (position != null) {
          openAddOrderDirect(
            context: context,
            tablePosition: position,
            tablePositions: tablePositions,
            allPositions: allPositions,
            onStateChanged: () {
              if (mounted) setState(() {});
            },
          );
        }
      },
      onCellDoubleTap: (DataGridCellDoubleTapDetails details) {
        if (details.rowColumnIndex.rowIndex < 1) return;
        final rowIndex = details.rowColumnIndex.rowIndex - 1;
        final position = summaryDataSource.getPositionAtIndex(rowIndex);
        if (position != null) {
          openAddOrderDirect(
            context: context,
            tablePosition: position,
            tablePositions: tablePositions,
            allPositions: allPositions,
            onStateChanged: () {
              if (mounted) setState(() {});
            },
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SizedBox(
          height: getHeight(context),
          width: getWidth(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sizedBox20,
              // Shared header (see TablesHeader in ui/table_widgets.dart)
              TablesHeader(
                title: "Tables",
                searchController: txtSearchTableNumber,
                onSearchChanged: _onSearchChanged,
                statusValue: selectedDropDownItem,
                onStatusChanged: _filterByStatus,
                zones: positionZones,
                selectedZoneIndex: buttonIndex,
                onZoneTap: _onZoneTap,
                zoneLabelBuilder: (z) => _zoneLabel(z, context),
                detailViewEnabled: detailedTables,
                onToggleDetailView: isSummary
                    ? null
                    : () => setState(() => detailedTables = !detailedTables),
                freeCount: isSummary
                    ? null
                    : tablePositions
                        .where((t) => t["positionEntry"] == null)
                        .length,
                busyCount: isSummary
                    ? null
                    : tablePositions
                        .where((t) => t["positionEntry"] != null)
                        .length,
                zoneFlex: isMobileView ? 2 : 4,
              ),
              sizedBoxHeight(5),

              // Canvas with background zone image + tables
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (!isSummary)
                            ClipRRect(
                              borderRadius: roundedRadiusBy15,
                              child: (selectedZone != null &&
                                      selectedZone!["imageData"] != null)
                                  ? Image.memory(
                                      base64Decode(selectedZone!["imageData"]),
                                      fit: BoxFit.cover,
                                      width: getWidth(context),
                                      height: getHeight(context),
                                    )
                                  : Container(),
                            ),
                          SizedBox.expand(
                            child: _isLoadingTables
                                ? Center(
                                    child: Builder(
                                      builder: (ctx) {
                                        final cs = Theme.of(ctx).colorScheme;
                                        final tt = Theme.of(ctx).textTheme;
                                        return Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            CircularProgressIndicator(
                                                color: cs.primary),
                                            const SizedBox(height: 12),
                                            LocaleText(
                                              "loading",
                                              textAlign: TextAlign.center,
                                              style: tt.bodyMedium?.copyWith(
                                                    color: cs.onSurfaceVariant,
                                                    fontWeight: FontWeight.w500,
                                                  ) ??
                                                  TextStyle(
                                                    color: cs.onSurfaceVariant,
                                                    fontSize: 14,
                                                  ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  )
                                : tablePositions.isEmpty
                                    ? Center(
                                        child: Builder(
                                          builder: (ctx) {
                                            final cs =
                                                Theme.of(ctx).colorScheme;
                                            final tt = Theme.of(ctx).textTheme;
                                            return Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 24),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(24),
                                                    decoration: BoxDecoration(
                                                      color: cs.onSurface
                                                          .withValues(
                                                              alpha: 0.06),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      Icons
                                                          .table_restaurant_outlined,
                                                      size: 56,
                                                      color: cs.onSurfaceVariant
                                                          .withValues(
                                                              alpha: 0.7),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 20),
                                                  LocaleText(
                                                    "no_position_found",
                                                    textAlign: TextAlign.center,
                                                    style: tt.bodyLarge?.copyWith(
                                                          color: cs.onSurface,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ) ??
                                                        TextStyle(
                                                          color: cs.onSurface,
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      )
                                    : isSummary
                                        ? _buildSummaryDataGrid(context)
                                        : OrientationBuilder(
                                            builder: (context, orientation) {
                                              final isLandscape = orientation ==
                                                  Orientation.landscape;

                                              // Grid/Free layout
                                              if (getWidth(context) < 600) {
                                                final cross =
                                                    getWidth(context) < 600
                                                        ? 3
                                                        : 4;
                                                return GridView.builder(
                                                  padding: EdgeInsets.zero,

                                                  itemCount:
                                                      tablePositions.length,
                                                  gridDelegate:
                                                      SliverGridDelegateWithFixedCrossAxisCount(
                                                    crossAxisCount: cross,
                                                  ),
                                                  itemBuilder: (_, i) =>
                                                      TableCard(
                                                          table:
                                                              tablePositions[i],
                                                          detailed:
                                                              detailedTables,
                                                          onTap: () {
                                                            showNomanDialog(
                                                              context: context,
                                                              tablePosition:
                                                                  tablePositions[
                                                                      i],
                                                              tablePositions:
                                                                  tablePositions,
                                                              allPositions:
                                                                  allPositions,
                                                              onStateChanged:
                                                                  () {
                                                                if (mounted)
                                                                  setState(
                                                                      () {});
                                                              },
                                                              onShowProductsPressed:
                                                                  () {
                                                                handleShowPanelPressed(
                                                                    tablePositions[
                                                                        i]);
                                                              },
                                                            );
                                                          },
                                                          onLongPress: () {
                                                            openAddOrderDirect(
                                                              context: context,
                                                              tablePosition:
                                                                  tablePositions[
                                                                      i],
                                                              tablePositions:
                                                                  tablePositions,
                                                              allPositions:
                                                                  allPositions,
                                                              onStateChanged:
                                                                  () {
                                                                if (mounted)
                                                                  setState(
                                                                      () {});
                                                              },
                                                            );
                                                          }),
                                                );
                                              }

                                              // Desktop: All or Zone — either grid or positioned (layout)
                                              final showLayout = !isSummary &&
                                                  selectedZone != null;
                                              if (!showLayout) {
                                                return GridView.builder(
                                                  controller: scrollController,
                                                  padding: EdgeInsets.zero,

                                                  itemCount:
                                                      tablePositions.length,
                                                  gridDelegate:
                                                      SliverGridDelegateWithMaxCrossAxisExtent(
                                                    maxCrossAxisExtent: 250,
                                                    crossAxisSpacing: 5,
                                                    mainAxisSpacing: 5,
                                                  ),
                                                  itemBuilder: (_, i) =>
                                                      TableCard(
                                                          table:
                                                              tablePositions[i],
                                                          detailed:
                                                              detailedTables,
                                                          onTap: () {
                                                            showNomanDialog(
                                                              context: context,
                                                              tablePosition:
                                                                  tablePositions[
                                                                      i],
                                                              tablePositions:
                                                                  tablePositions,
                                                              allPositions:
                                                                  allPositions,
                                                              onStateChanged:
                                                                  () {
                                                                if (mounted)
                                                                  setState(
                                                                      () {});
                                                              },
                                                              onShowProductsPressed:
                                                                  () {
                                                                handleShowPanelPressed(
                                                                    tablePositions[
                                                                        i]);
                                                              },
                                                            );
                                                          },
                                                          onLongPress: () {
                                                            openAddOrderDirect(
                                                              context: context,
                                                              tablePosition:
                                                                  tablePositions[
                                                                      i],
                                                              tablePositions:
                                                                  tablePositions,
                                                              allPositions:
                                                                  allPositions,
                                                              onStateChanged:
                                                                  () {
                                                                if (mounted)
                                                                  setState(
                                                                      () {});
                                                              },
                                                            );
                                                          }),
                                                );
                                              }

                                              // Free-position canvas (zone layout) with zoom
                                              return Stack(
                                                children: [
                                                  ClipRect(
                                                    child: InteractiveViewer(
                                                      transformationController:
                                                          _transformationController,
                                                      minScale: _minScale,
                                                      maxScale: _maxScale,
                                                      panEnabled: true,
                                                      scaleEnabled: true,
                                                      constrained: false,
                                                      boundaryMargin:
                                                          const EdgeInsets.all(
                                                              400),
                                                      clipBehavior: Clip.hardEdge,
                                                      child: _buildTableContainer(
                                                        isLandscape
                                                            ? getWidth(context)
                                                            : getHeight(context),
                                                        isLandscape
                                                            ? getHeight(context)
                                                            : getWidth(context),
                                                      ),
                                                    ),
                                                  ),
                                                  // Zoom Controls
                                                  Positioned(
                                                    bottom:
                                                        getWidth(context) < 600
                                                            ? 80
                                                            : 100,
                                                    right:
                                                        getWidth(context) < 600
                                                            ? 16
                                                            : 24,
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        // Zoom In Button
                                                        Tooltip(
                                                          message:
                                                              Locales.string(
                                                                  context,
                                                                  'zoom_in'),
                                                          child: Material(
                                                            color:
                                                                kPrimaryColor,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12),
                                                            elevation: 4,
                                                            child: InkWell(
                                                              onTap: _zoomIn,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12),
                                                              child: Container(
                                                                width: getWidth(
                                                                            context) <
                                                                        600
                                                                    ? 44
                                                                    : 48,
                                                                height:
                                                                    getWidth(context) <
                                                                            600
                                                                        ? 44
                                                                        : 48,
                                                                decoration:
                                                                    BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              12),
                                                                ),
                                                                child: Icon(
                                                                  Icons.zoom_in,
                                                                  color:
                                                                      kWhiteColor,
                                                                  size: getWidth(
                                                                              context) <
                                                                          600
                                                                      ? 20
                                                                      : 24,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 8),
                                                        // Zoom Out Button
                                                        Tooltip(
                                                          message:
                                                              Locales.string(
                                                                  context,
                                                                  'zoom_out'),
                                                          child: Material(
                                                            color:
                                                                kPrimaryColor,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12),
                                                            elevation: 4,
                                                            child: InkWell(
                                                              onTap: _zoomOut,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12),
                                                              child: Container(
                                                                width: getWidth(
                                                                            context) <
                                                                        600
                                                                    ? 44
                                                                    : 48,
                                                                height:
                                                                    getWidth(context) <
                                                                            600
                                                                        ? 44
                                                                        : 48,
                                                                decoration:
                                                                    BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              12),
                                                                ),
                                                                child: Icon(
                                                                  Icons
                                                                      .zoom_out,
                                                                  color:
                                                                      kWhiteColor,
                                                                  size: getWidth(
                                                                              context) <
                                                                          600
                                                                      ? 20
                                                                      : 24,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 8),
                                                        // Fit to View Button
                                                        Tooltip(
                                                          message:
                                                              Locales.string(
                                                            context,
                                                            'fit_to_view',
                                                          ),
                                                          child: Material(
                                                            color: kBlueColor,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12),
                                                            elevation: 4,
                                                            child: InkWell(
                                                              onTap: _fitToView,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12),
                                                              child: Container(
                                                                width: getWidth(
                                                                            context) <
                                                                        600
                                                                    ? 44
                                                                    : 48,
                                                                height:
                                                                    getWidth(context) <
                                                                            600
                                                                        ? 44
                                                                        : 48,
                                                                decoration:
                                                                    BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              12),
                                                                ),
                                                                child: Icon(
                                                                  Icons
                                                                      .fit_screen,
                                                                  color:
                                                                      kWhiteColor,
                                                                  size: getWidth(
                                                                              context) <
                                                                          600
                                                                      ? 18
                                                                      : 22,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 8),
                                                        // Reset Zoom Button
                                                        Tooltip(
                                                          message:
                                                              Locales.string(
                                                                  context,
                                                                  'reset_zoom'),
                                                          child: Material(
                                                            color: kGreyColor
                                                                .withValues(
                                                                    alpha: 0.7),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12),
                                                            elevation: 4,
                                                            child: InkWell(
                                                              onTap: _resetZoom,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12),
                                                              child: Container(
                                                                width: getWidth(
                                                                            context) <
                                                                        600
                                                                    ? 44
                                                                    : 48,
                                                                height:
                                                                    getWidth(context) <
                                                                            600
                                                                        ? 44
                                                                        : 48,
                                                                decoration:
                                                                    BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              12),
                                                                ),
                                                                child: Icon(
                                                                  Icons.refresh,
                                                                  color:
                                                                      kWhiteColor,
                                                                  size: getWidth(
                                                                              context) <
                                                                          600
                                                                      ? 18
                                                                      : 22,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                          ),
                        ],
                      ),
                    ),
                    !isSummary && showOrderSidePanel
                        ? Expanded(
                            child: TableOrderSidePanel(
                            position: selectedTablePosition,
                            onClose: () {
                              setState(() {
                                showOrderSidePanel = false;
                              });
                            },
                          ))
                        : SizedBox.shrink()
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void handleShowPanelPressed(table) {
    if (getWidth(context) < 600) {
      showTableOrderBottomSheet(context: context, position: table);
    } else {
      // On desktop/tablet show a right-side sliding drawer instead of
      // embedding the panel inline. This creates a ride-slider style drawer.
      showRightOrderPanel(context, table);
    }
  }

  void showRightOrderPanel(BuildContext context, Map table) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'OrderPanel',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (ctx, anim1, anim2) {
        return Align(
          alignment: Alignment.centerRight,
          child: SafeArea(
            child: SizedBox(
              width: MediaQuery.of(ctx).size.width * 0.33,
              height: MediaQuery.of(ctx).size.height,
              child: Material(
                color: Theme.of(ctx).colorScheme.surface,
                child: TableOrderSidePanel(
                  position: table,
                  onClose: () => Navigator.of(ctx).pop(),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, anim1, anim2, child) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(CurvedAnimation(parent: anim1, curve: Curves.easeInOut)),
          child: child,
        );
      },
    );
  }
}
