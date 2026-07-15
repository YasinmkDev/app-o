// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:resturantpos/global/global_vars.dart';
import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../repositories/tables_repository.dart';
import 'ui/table_widgets.dart';

class SelectTablePage extends StatefulWidget {
  const SelectTablePage({
    Key? key,
    required this.onSelect,
  }) : super(key: key);
  final Function onSelect;

  @override
  State<SelectTablePage> createState() => _SelectTablePageState();
}

class _SelectTablePageState extends State<SelectTablePage> {
  List tablePositions = [];
  List allPositions = [];
  List positionZones = [];
  Map? selectedZone;

  final txtSearchTableNumber = TextEditingController();
  final txtSearchTableZone = TextEditingController();
  bool isLoading = true;
  final scrollController = ScrollController();
  int buttonIndex = 0;
  
  ReservationStatus selectedDropDownItem = ReservationStatus.All;
  bool detailedTables = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    setState(() => isLoading = true);
    await _loadCurrentTableEntries();
    _initZonesAndTables();
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _loadCurrentTableEntries() async {
    try {
      currentTableEntries =
          await TablesRepository().getAllCurrentTableEntries(branchId);
    } catch (e) {
      currentTableEntries = [];
    }
  }

  void _initZonesAndTables() {
    List sortedZones = [...zones];
    sortedZones = sortAnything(sortedZones, "positionZoneName");

    positionZones = [
      {"positionZoneName": "All"},
      ...sortedZones,
    ];
    selectedZone = null;
    buttonIndex = 0;
    _reloadAllTables();
  }

  void _reloadAllTables() {
    if (positions.isEmpty) {
      allPositions = [];
      tablePositions = [];
      if (mounted) setState(() {});
      return;
    }

    final List localPositions =
        positions.where((e) => isPositionActiveAndOnLayout(e)).toList();
    final List sortedLocal = sortPositionsByNumberOrName(localPositions);

    _mapCurrentTableEntriesToPositions(sortedLocal);

    allPositions = List.from(sortedLocal);
    _applyFilters();
  }

  void _mapCurrentTableEntriesToPositions(List positionsList) {
    if (currentTableEntries.isEmpty) {
      for (var position in positionsList) {
        if (position.containsKey("positionEntry")) {
          position.remove("positionEntry");
        }
      }
      return;
    }

    final validPositionIds = <String>{};

    String? _posIdOf(dynamic m) {
      if (m is! Map) return null;
      final v = m["positionId"] ?? m["position_id"];
      final s = v?.toString();
      if (s == null || s.isEmpty) return null;
      return s;
    }

    for (var entry in currentTableEntries) {
      final positionIdStr = _posIdOf(entry);
      if (positionIdStr == null) continue;

      final arrivalTime = entry["arrival_time"];
      bool isValidToday = false;

      if (arrivalTime != null) {
        try {
          final arrivalDate = DateTime.parse(arrivalTime);
          final today = DateTime.now();
          isValidToday = arrivalDate.year == today.year &&
              arrivalDate.month == today.month &&
              arrivalDate.day == today.day;
        } catch (e) {
          isValidToday = false;
        }
      }

      if (isValidToday) {
        validPositionIds.add(positionIdStr);

        final position = positionsList.firstWhere(
          (p) => _posIdOf(p) == positionIdStr,
          orElse: () => null,
        );

        if (position != null) {
          position["positionEntry"] = entry;
        }
      }
    }

    for (var position in positionsList) {
      final positionId = _posIdOf(position);
      if (positionId != null && !validPositionIds.contains(positionId)) {
        if (position.containsKey("positionEntry")) {
          position.remove("positionEntry");
        }
      }
    }
  }

  void _onZoneTap(int index) {
    buttonIndex = index;
    if (index == 0) {
      selectedZone = null;
    } else {
      selectedZone = positionZones[index];
    }
    _applyFilters();
  }

  void _filterByStatus(ReservationStatus status) {
    setState(() {
      selectedDropDownItem = status;
    });
    _applyFilters();
  }

  void _applyFilters() {
    List filtered = List.from(allPositions);

    if (selectedZone != null && selectedZone!["positionZoneId"] != null) {
      final zid = selectedZone!["positionZoneId"]?.toString();
      filtered = filtered.where((p) {
        final pid = (p["position_zone_id"] ?? p["positionZoneId"])?.toString();
        return pid == zid;
      }).toList();
    }

    if (selectedDropDownItem != ReservationStatus.All) {
      filtered = filtered.where((p) {
        final status = p["positionEntry"]?["reservation_status"];
        return status == selectedDropDownItem.value;
      }).toList();
    }

    final q = txtSearchTableNumber.text.trim().toLowerCase();
    if (q.isNotEmpty) {
      filtered = filtered
          .where((p) => (p["number"] ?? "")
              .toString()
              .toLowerCase()
              .contains(q))
          .toList();
    }

    tablePositions = filtered;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    txtSearchTableNumber.dispose();
    txtSearchTableZone.dispose();
    scrollController.dispose();
    super.dispose();
  }

  int get _freeTables =>
      tablePositions.where((t) => t["positionEntry"] == null).length;

  int get _busyTables =>
      tablePositions.where((t) => t["positionEntry"] != null).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            sizedBoxHeight(20),
            TablesHeader(
              title: "select_table",
              searchController: txtSearchTableNumber,
              onSearchChanged: (_) => _applyFilters(),
              statusValue: selectedDropDownItem,
              onStatusChanged: _filterByStatus,
              zones: positionZones,
              selectedZoneIndex: buttonIndex,
              onZoneTap: _onZoneTap,
              zoneLabelBuilder: (z) =>
                  (z["positionZoneName"] ?? "").toString(),
              detailViewEnabled: detailedTables,
              onToggleDetailView: () =>
                  setState(() => detailedTables = !detailedTables),
              freeCount: isLoading ? null : _freeTables,
              busyCount: isLoading ? null : _busyTables,
            ),
            sizedBoxHeight(5),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : tablePositions.isEmpty
                      ? _buildEmptyState()
                      : _buildGrid(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: kGreyColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.table_restaurant_outlined,
              size: 56,
              color: kGreyColor.withValues(alpha: 0.4),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "No tables found",
            style: TextStyle(
              fontSize: 18,
              color: kGreyColor,
              fontWeight: FontWeight.w600,
              fontFamily: appFontFamily,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Try selecting a different zone or adjusting the search",
            style: TextStyle(
              fontSize: 13,
              color: kGreyColor.withValues(alpha: 0.6),
              fontFamily: appFontFamily,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 250,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: tablePositions.length,
      itemBuilder: (context, index) {
        final table = tablePositions[index];
        return TableCard(
          table: table,
          detailed: detailedTables,
          onTap: () {
            widget.onSelect(table);
            Navigator.pop(context);
          },
        );
      },
    );
  }
}

