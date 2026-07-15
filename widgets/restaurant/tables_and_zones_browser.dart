import 'dart:math';
import 'package:flutter/material.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/constants.dart';

class TableZoneStrip extends StatefulWidget {
  final List<dynamic> zones; // accepts dynamic; cast internally
  final List<dynamic> positions; // accepts dynamic; cast internally
  final String? initialZoneId; // optional
  final void Function(Map<String, dynamic> position) onTableTap;
  final void Function(Map<String, dynamic> position)? onTableLongPress;
  final void Function(Map<String, dynamic> zone)? onZoneChanged;

  /// Height factor relative to full screen height (defaults to 0.12 = 12%)
  final double heightFactor;

  const TableZoneStrip({
    Key? key,
    required this.zones,
    required this.positions,
    this.initialZoneId,
    required this.onTableTap,
    this.onTableLongPress,
    this.onZoneChanged,
    this.heightFactor = 0.12,
  }) : super(key: key);

  @override
  State<TableZoneStrip> createState() => _TableZoneStripState();
}

class _TableZoneStripState extends State<TableZoneStrip> {
  static const _allZoneId = '__ALL__';

  late final List<Map<String, dynamic>> _zones;
  late final List<Map<String, dynamic>> _positions;

  late String _selectedZoneId;

  final ScrollController _tablesScroll = ScrollController();

  Color _statusColor(bool available, double opacity) {
    return (available ? kGreenColor : kGreyColor).withValues(alpha: opacity);
  }
  @override
  void initState() {
    super.initState();

    // Safe casts and normalize zone keys (API may return position_zone_id / positionZoneId)
    _zones = [
      {'positionZoneId': _allZoneId, 'positionZoneName': 'All'},
      ...widget.zones.map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        return {
          'positionZoneId': m['positionZoneId'] ?? m['position_zone_id'],
          'positionZoneName': m['positionZoneName'] ?? m['position_zone_name'] ?? 'Zone',
        };
      }).toList(),
    ];
    _positions = widget.positions
        .where((e) => isPositionActiveAndOnLayout(e))
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    _mapCurrentEntriesOntoPositions();
    _sortPositions();

    // Pick initial zone if provided, else All
    final initialStr = widget.initialZoneId?.toString();
    final found = _zones.firstWhere(
      (z) => (z['positionZoneId'] ?? z['position_zone_id'])?.toString() == initialStr,
      orElse: () => const {'positionZoneId': _allZoneId},
    );
    _selectedZoneId = (found['positionZoneId'] ?? _allZoneId).toString();
  }

  void _mapCurrentEntriesOntoPositions() {
    if (currentTableEntries.isEmpty) {
      for (final pos in _positions) {
        pos.remove('positionEntry');
      }
      return;
    }

    final today = DateTime.now();
    final Map<String, Map<String, dynamic>> entriesByPosition = {};

    for (final entry in currentTableEntries) {
      final positionId = entry['positionId'] ?? entry['position_id'];
      if (positionId == null) continue;
      final arrivalTime = entry['arrival_time'];
      bool include = true;
      if (arrivalTime != null) {
        try {
          final arrivalDate = DateTime.parse(arrivalTime);
          include = arrivalDate.year == today.year &&
              arrivalDate.month == today.month &&
              arrivalDate.day == today.day;
        } catch (_) {
          include = false;
        }
      }
      if (include) {
        entriesByPosition[positionId.toString()] =
            Map<String, dynamic>.from(entry as Map);
      }
    }

    for (final pos in _positions) {
      final id = (pos['positionId'] ?? pos['position_id'])?.toString();
      if (id == null) continue;
      final entry = entriesByPosition[id];
      if (entry != null) {
        pos['positionEntry'] = entry;
      } else {
        pos.remove('positionEntry');
      }
    }
  }

  void _sortPositions() {
    _positions.sort((a, b) {
      final aNum = a['number']?.toString() ?? '';
      final bNum = b['number']?.toString() ?? '';

      final aNumVal = int.tryParse(aNum);
      final bNumVal = int.tryParse(bNum);
      if (aNumVal != null && bNumVal != null) {
        return aNumVal.compareTo(bNumVal);
      }

      final aName = a['name']?.toString() ?? aNum;
      final bName = b['name']?.toString() ?? bNum;
      return aName.toLowerCase().compareTo(bName.toLowerCase());
    });
  }

  @override
  void dispose() {
    _tablesScroll.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredPositions {
    if (_selectedZoneId == _allZoneId) return _positions;
    final selected = _selectedZoneId.toString();
    return _positions.where((p) {
      final zoneId = (p['positionZoneId'] ?? p['position_zone_id'])?.toString();
      return zoneId != null && zoneId == selected;
    }).toList();
  }

  bool _isAvailable(Map<String, dynamic> pos) {
    final entry = pos['positionEntry'];
    return entry == null;
  }

  @override
  Widget build(BuildContext context) {
    // Responsive height calculation - smaller and more compact
    final screenH = MediaQuery.sizeOf(context).height;
    final screenW = MediaQuery.sizeOf(context).width;
    
    // Use smaller height factor, with minimum for very small screens
    final baseHeight = screenH * widget.heightFactor;
    final height = max(90.0, min(baseHeight, screenH * 0.15)); // Max 15% of screen
    
    // Responsive zones bar - smaller on mobile
    final zonesBarHeight = 28.0;
    final tablesStripHeight = height - zonesBarHeight - 20; // 4px spacing

    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Header row: "TABLES" label (left) + zone pills (right)
          SizedBox(
            height: zonesBarHeight,
            child: Row(
              children: [
                // TABLES title
                Padding(
                  padding: EdgeInsets.only(left: screenW < 600 ? 8 : 12),
                  child: Text(
                    'TABLES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurfaceVariant,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Zone pills — scrollable, right-aligned
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.only(right: screenW < 600 ? 8 : 12),
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    itemCount: _zones.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(width: screenW < 600 ? 6 : 8),
                    itemBuilder: (context, index) {
                      // reverse: true reverses rendering order, so reverse index too
                      final z = _zones[_zones.length - 1 - index];
                      final id = z['positionZoneId']?.toString() ?? '';
                      final selected = id == _selectedZoneId;

                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedZoneId = id);
                          widget.onZoneChanged?.call(z);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          constraints: const BoxConstraints(minWidth: 60),
                          padding: const EdgeInsets.symmetric(
                            horizontal: kPaddingMedium,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: selected ? cs.primary : Colors.transparent,
                            borderRadius: appButtonRadius,
                            border: Border.all(
                              color: selected
                                  ? cs.primary
                                  : cs.outline.withValues(alpha: 0.4),
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              z['positionZoneName']?.toString() ?? 'Zone',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color:
                                    selected ? kWhiteColor : cs.onSurface,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // TABLES / POSITIONS (horizontal; with scrollbar) - more compact
          SizedBox(
            height: tablesStripHeight,
            width: double.infinity,
            child: _filteredPositions.isEmpty
                ? Center(
                    child: Text(
                      'No table available in this zone',
                      style: TextStyle(
                        fontSize: screenW < 600 ? 11 : 13,
                        fontWeight: FontWeight.w500,
                        color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                    ),
                  )
                : Scrollbar(
              controller: _tablesScroll,
              thickness: screenW < 600 ? 8 : 12,
              trackVisibility: true,
              notificationPredicate: (notif) =>
                  notif.metrics.axis == Axis.horizontal,
              child: ListView.separated(
                controller: _tablesScroll,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: screenW < 600 ? 8 : 12),
                itemCount: _filteredPositions.length,
                separatorBuilder: (_, __) => SizedBox(width: screenW < 600 ? 6 : 8),
                itemBuilder: (_, index) {
                  final pos = _filteredPositions[index];
                  final number = pos['number']?.toString() ?? '?';
                  final available = _isAvailable(pos);

                  // Responsive card width
                  final cardWidth = screenW < 600 ? 80.0 : 100.0;
                  final fontSize = screenW < 600 ? 10.0 : 11.0;

                    // ---- dark card with colored status text ----
                  return GestureDetector(
                    onTap: () => widget.onTableTap(pos),
                    onLongPress: widget.onTableLongPress == null
                        ? null
                        : () => widget.onTableLongPress!(pos),
                    child: Container(
                      width: cardWidth,
                      height: tablesStripHeight,
                      margin: EdgeInsets.symmetric(
                        vertical: screenW < 600 ? 2 : 3,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _statusColor(available, 0.5),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _statusColor(available, 0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            number,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: fontSize + 2,
                              fontWeight: FontWeight.bold,
                              color: _statusColor(available, 1.0),
                              letterSpacing: .3,
                            ),
                          ),
                          Text(
                            available ? 'OPEN' : 'SEATED',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: fontSize - 1.5,
                              fontWeight: FontWeight.w600,
                              color: _statusColor(available, 0.8),
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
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
