// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'package:resturantpos/constants.dart';
import 'dart:convert';
import 'dart:math' as math; // For sqrt, cos, sin, pi
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:resturantpos/controllers/dinein%20providers/tables_provider.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/tables_repository.dart';
import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../services/api_services.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/simple_cupertino_dialog.dart';
import 'add_position.dart';

// Arrangement type enum
enum TableArrangementType {
  rectangle,
  circle,
  concentricCircles,
  linearRows,
  ushape,
  lshape,
  diamond,
  spiral,
}

extension TableArrangementTypeExtension on TableArrangementType {
  String get localeKey {
    switch (this) {
      case TableArrangementType.rectangle:
        return 'arrangement_rectangle';
      case TableArrangementType.circle:
        return 'arrangement_circle';
      case TableArrangementType.concentricCircles:
        return 'arrangement_concentric_circles';
      case TableArrangementType.linearRows:
        return 'arrangement_linear_rows';
      case TableArrangementType.ushape:
        return 'arrangement_ushape';
      case TableArrangementType.lshape:
        return 'arrangement_lshape';
      case TableArrangementType.diamond:
        return 'arrangement_diamond';
      case TableArrangementType.spiral:
        return 'arrangement_spiral';
    }
  }

  IconData get icon {
    switch (this) {
      case TableArrangementType.rectangle:
        return Icons.grid_view;
      case TableArrangementType.circle:
        return Icons.circle_outlined;
      case TableArrangementType.concentricCircles:
        return Icons.radar;
      case TableArrangementType.linearRows:
        return Icons.view_agenda;
      case TableArrangementType.ushape:
        return Icons.crop_free;
      case TableArrangementType.lshape:
        return Icons.crop_landscape;
      case TableArrangementType.diamond:
        return Icons.change_circle;
      case TableArrangementType.spiral:
        return Icons.swap_calls;
    }
  }
}

class DineInManagement extends ConsumerStatefulWidget {
  const DineInManagement({Key? key}) : super(key: key);

  @override
  ConsumerState<DineInManagement> createState() => _DineInManagementState();
}

class _DineInManagementState extends ConsumerState<DineInManagement> {
  List tablePositions = [];
  List allPositions = [];
  List positionZones = [];
  Map? selectedZone;
  String? defaultZoneId;
  final txtSearchTableNumber = TextEditingController();

  bool isLoading = true;
  int buttonIndex = 0;
  bool _isArrangingTables = false; // Loading state for arrangement
  bool _isEditLayoutMode = false;
  double _lastSpacing = 200.0; // Remember last spacing value

  // Added GlobalKey to access child methods
  final _gridKey = GlobalKey<_CustomDraggableGridState>();

  @override
  void initState() {
    super.initState();
    _initializeData();
  }
  @override
  void dispose() {
    txtSearchTableNumber.dispose();
    super.dispose();
  }
  Future<void> _initializeData() async {
    setState(() {
      isLoading = true;
    });

    try {
      defaultZoneId = signedStation?["default_zone_id"]?.toString();
      selectedZone = null;

      await _loadCurrentTableEntries();
      await fetchZones();
      await fetchTablePositions();
    } catch (_) {
      // ignore
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _loadCurrentTableEntries() async {
    try {
      currentTableEntries = await TablesRepository().getAllCurrentTableEntries(branchId);
    } catch (_) {
      currentTableEntries = [];
    }
  }

  Future<void> fetchZones() async {
    positionZones.clear();

    if (zones.isEmpty) {
      buttonIndex = 0;
      if (mounted) setState(() {});
      return;
    }

    positionZones.addAll(zones);
    positionZones = sortAnything(positionZones, "positionZoneName");

    final String? zoneIdToFind = defaultZoneId ?? selectedZone?["positionZoneId"]?.toString();

    if (zoneIdToFind != null) {
      final foundZone = positionZones.firstWhere(
            (zone) => zone["positionZoneId"]?.toString() == zoneIdToFind,
        orElse: () => null,
      );
      if (foundZone != null) {
        selectedZone = foundZone;
        final zoneIndex = positionZones.indexWhere(
              (zone) => zone["positionZoneId"]?.toString() == zoneIdToFind,
        );
        buttonIndex = zoneIndex == -1 ? 0 : zoneIndex;
      } else {
        selectedZone = positionZones.isNotEmpty ? positionZones[0] : null;
        buttonIndex = 0;
      }
    } else {
      selectedZone = positionZones.isNotEmpty ? positionZones[0] : null;
      buttonIndex = 0;
    }

    if (mounted) setState(() {});
  }

  Future<void> fetchTablePositions() async {
    allPositions.clear();
    tablePositions.clear();

    if (positions.isEmpty || zones.isEmpty) {
      if (mounted) setState(() {});
      return;
    }

    if (selectedZone == null && positionZones.isNotEmpty) {
      selectedZone = positionZones[0];
      buttonIndex = 0;
    }

    _mapCurrentTableEntriesToPositions(positions);

    allPositions.addAll(positions);

    dynamic _zoneIdOf(dynamic m) {
      if (m is! Map) return null;
      return m["positionZoneId"] ?? m["position_zone_id"];
    }

    if (selectedZone != null && selectedZone!["positionZoneId"] != null) {
      final List newItems = positions
          .where((element) => selectedZone!["positionZoneId"] == _zoneIdOf(element))
          .toList();
      tablePositions.addAll(newItems);
    } else {
      tablePositions.addAll(positions);
    }

    sortPositions(false);
    if (mounted) setState(() {});
  }

  String? _positionIdOf(dynamic m) {
    if (m is! Map) return null;
    final v = m["positionId"] ?? m["position_id"];
    final s = v?.toString();
    if (s == null || s.isEmpty) return null;
    return s;
  }

  bool _applyPositionToList(List list, String positionId, double x, double y) {
    final idx = list.indexWhere((item) => _positionIdOf(item) == positionId);
    if (idx == -1) return false;
    list[idx]["locationX"] = x;
    list[idx]["locationY"] = y;
    return true;
  }

  void _syncUpdatedTableIntoCaches(String positionId, double x, double y) {
    _applyPositionToList(tablePositions, positionId, x, y);
    _applyPositionToList(allPositions, positionId, x, y);
    _applyPositionToList(positions, positionId, x, y);
  }

  void _updateTablePositionById(String positionId, double x, double y) {
    _syncUpdatedTableIntoCaches(positionId, x, y);
  }

  void _mapCurrentTableEntriesToPositions(List positionsList) {
    String? _posIdOf(dynamic m) {
      if (m is! Map) return null;
      final v = m["positionId"] ?? m["position_id"];
      final s = v?.toString();
      if (s == null || s.isEmpty) return null;
      return s;
    }

    if (currentTableEntries.isEmpty) {
      for (var position in positionsList) {
        if (position.containsKey("positionEntry")) {
          position.remove("positionEntry");
        }
      }
      return;
    }

    final validPositionIds = <String>{};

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
        } catch (_) {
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

  void sortPositions(bool descending) {
    if (!descending) {
      tablePositions.sort((a, b) => (a['number']).compareTo(b['number']));
    } else {
      tablePositions.sort((a, b) => (b['number']).compareTo(a['number']));
    }
  }

  // Show dialog to select arrangement type and spacing
  Future<void> _showArrangeDialog() async {
    // Prevent opening dialog if already arranging
    if (_isArrangingTables) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Locales.string(context, 'arrangement_in_progress')),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    TableArrangementType selectedType = TableArrangementType.rectangle;
    final spacingController =
        TextEditingController(text: _lastSpacing.toStringAsFixed(0));

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kTransparentColor,
      elevation: 0,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final cs = theme.colorScheme;

        final titleStyle = theme.textTheme.titleLarge?.copyWith(
              color: cs.onSurface,
              fontWeight: FontWeight.w900,
              fontFamily: appFontFamily,
              fontSize: 20,
            ) ??
            TextStyle(
              color: cs.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              fontFamily: appFontFamily,
            );

        final labelStyle = theme.textTheme.titleSmall?.copyWith(
              color: cs.onSurface,
              fontWeight: FontWeight.w700,
              fontFamily: appFontFamily,
              fontSize: 16,
            ) ??
            TextStyle(
              color: cs.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFamily: appFontFamily,
            );

        /// Flat input shell — no gradients or box shadows (theme outline only).
        Widget arrangeSheetField({required Widget child}) {
          return DecoratedBox(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: roundedRadiusBy10,
              border: Border.all(
                color: cs.outline.withValues(alpha: 0.32),
              ),
            ),
            child: child,
          );
        }

        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: SafeArea(
                top: false,
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.85,
                  ),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.only(
                      topLeft: appSurfaceRadius.topLeft,
                      topRight: appSurfaceRadius.topRight,
                    ),
                    border: Border(
                      top: BorderSide(
                        color: cs.outline.withValues(alpha: 0.18),
                      ),
                    ),
                  ),
                  child: Material(
                    color: kTransparentColor,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 46,
                          height: 5,
                          margin: EdgeInsets.only(top: 12, bottom: 16),
                          decoration: BoxDecoration(
                            color: cs.onSurface.withValues(alpha: 0.28),
                            borderRadius: appSurfaceRadius,
                          ),
                        ),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Padding(
                              padding:
                                  EdgeInsets.symmetric(horizontal: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  LocaleText('arrange_tables',
                                      style: titleStyle),
                                  sizedBox20,
                                  LocaleText('select_arrangement',
                                      style: labelStyle),
                                  sizedBox10,
                                  arrangeSheetField(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: kPaddingSmall,
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<TableArrangementType>(
                                          value: selectedType,
                                          isExpanded: true,
                                          borderRadius: roundedRadiusBy10,
                                          dropdownColor: cs.surface,
                                          icon: Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              color: cs.onSurfaceVariant),
                                          onChanged: (v) {
                                            if (v == null) return;
                                            setLocal(() => selectedType = v);
                                          },
                                          items: TableArrangementType.values
                                              .map((t) {
                                            return DropdownMenuItem<
                                                TableArrangementType>(
                                              value: t,
                                              child: Row(
                                                children: [
                                                  Icon(t.icon,
                                                      size: 20,
                                                      color: cs.onSurface),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: LocaleText(
                                                      t.localeKey,
                                                      style: theme.textTheme.bodyLarge?.copyWith(
                                                            color: cs.onSurface,
                                                            fontFamily:
                                                                appFontFamily,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w700,
                                                          ) ??
                                                          TextStyle(
                                                            color: cs.onSurface,
                                                            fontFamily:
                                                                appFontFamily,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w700,
                                                          ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow
                                                              .ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ),
                                  ),
                                  sizedBox20,
                                  LocaleText('spacing_pixels', style: labelStyle),
                                  sizedBox10,
                                  arrangeSheetField(
                                    child: TextField(
                                      controller: spacingController,
                                      keyboardType: TextInputType.number,
                                      style: TextStyle(
                                        color: cs.onSurface,
                                        fontSize: 16,
                                        fontFamily: appFontFamily,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: Locales.string(
                                            dialogContext, 'spacing_placeholder'),
                                        hintStyle: TextStyle(
                                          color: cs.onSurfaceVariant
                                              .withValues(alpha: 0.75),
                                          fontFamily: appFontFamily,
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 12),
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                  sizedBox20,
                                ],
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: kPaddingSmall),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              OutlinedButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: cs.onSurfaceVariant,
                                  side: BorderSide(
                                    color: cs.outline.withValues(alpha: 0.5),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: kPaddingSmall,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: roundedRadiusBy10,
                                  ),
                                ),
                                child: LocaleText(
                                  'cancel',
                                  style: TextStyle(
                                    color: cs.onSurfaceVariant,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: appFontFamily,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: () {
                                  final spacing =
                                      double.tryParse(spacingController.text) ??
                                          200.0;
                                  Navigator.pop(dialogContext, {
                                    'type': selectedType,
                                    'spacing': spacing.clamp(150.0, 1000.0),
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kPrimaryColor,
                                  foregroundColor: kWhiteColor,
                                  elevation: 0,
                                  shadowColor: kTransparentColor,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: kPaddingSmall,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: roundedRadiusBy10,
                                  ),
                                ),
                                child: LocaleText(
                                  'arrange',
                                  style: TextStyle(
                                    color: kWhiteColor,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: appFontFamily,
                                  ),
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
            );
          },
        );
      },
    );

    if (result != null && result['type'] != null) {
      final type = result['type'] as TableArrangementType;
      final spacing = result['spacing'] as double;
      _lastSpacing = spacing;
      await _arrangeTables(type, spacing);
    }
  }

  // Main arrangement method with configurable spacing
  Future<void> _arrangeTables(TableArrangementType type, double spacing) async {
    if (tablePositions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: LocaleText('no_tables_to_arrange')),
      );
      return;
    }

    setState(() {
      _isArrangingTables = true;
    });

    try {
      // Sort by number to maintain order
      sortPositions(false);
      final tables = List<Map<String, dynamic>>.from(tablePositions);

      // Calculate bounding box from current positions
      double minX = double.infinity, minY = double.infinity;
      double maxX = double.negativeInfinity, maxY = double.negativeInfinity;

      for (final t in tables) {
        final x = double.tryParse(t["locationX"]?.toString() ?? "0") ?? 0.0;
        final y = double.tryParse(t["locationY"]?.toString() ?? "0") ?? 0.0;
        minX = math.min(minX, x);
        minY = math.min(minY, y);
        maxX = math.max(maxX, x);
        maxY = math.max(maxY, y);
      }

      final boundsW = maxX - minX;
      final boundsH = maxY - minY;

      // If invalid bounds, use default
      if (boundsW <= 0 || boundsH <= 0 || !boundsW.isFinite || !boundsH.isFinite) {
        minX = 0.0;
        minY = 0.0;
        maxX = spacing * math.sqrt(tables.length.toDouble()) * 2;
        maxY = spacing * math.sqrt(tables.length.toDouble()) * 2;
      }

      final bounds = Rect.fromLTWH(minX, minY, maxX - minX, maxY - minY);
      final calculatedPositions = _calculateArrangementPositions(type, tables.length, bounds, spacing);

      // Apply positions to tables (update directly in tablePositions)
      for (int i = 0; i < tablePositions.length && i < calculatedPositions.length; i++) {
        final table = tablePositions[i];
        final nextX = calculatedPositions[i].dx;
        final nextY = calculatedPositions[i].dy;
        final positionId = _positionIdOf(table);
        if (positionId != null) {
          _updateTablePositionById(positionId, nextX, nextY);
        } else {
          table["locationX"] = nextX;
          table["locationY"] = nextY;
        }
      }

      // Optimistic UI update
      setState(() {});

      // Sequential save positions - wait for each one to finish before calling the next
      int successCount = 0;
      int errorCount = 0;
      const delayBetweenCalls = Duration(milliseconds: 150); // Small delay between API calls

      for (int i = 0; i < tablePositions.length; i++) {
        if (!mounted || !_isArrangingTables) break; // Allow cancellation

        final table = tablePositions[i];
        try {
          await _persistTablePosition(table);
          successCount++;

          // Update progress in UI (optional - can show progress indicator)
          if (mounted && (i + 1) % 5 == 0) {
            // Update UI every 5 tables to show progress
            setState(() {});
          }

          // Wait before next API call (except for the last one)
          if (i < tablePositions.length - 1) {
            await Future.delayed(delayBetweenCalls);
          }
        } catch (e) {
          errorCount++;
          print('Error persisting position ${i + 1}/${tablePositions.length}: $e');
          // Continue with next table even if one fails
          if (i < tablePositions.length - 1) {
            await Future.delayed(delayBetweenCalls);
          }
        }
      }

      // Fit to view after all saves complete
      if (mounted) {
        _gridKey.currentState?._fitToView();
        final arrangementName = Locales.string(context, type.localeKey);

        String message;
        if (errorCount == 0) {
          message = '${Locales.string(context, 'tables_arranged_success')} ($arrangementName)';
        } else if (successCount > 0) {
          message = '${successCount} ${Locales.string(context, 'tables_arranged_success')} ($arrangementName). ${errorCount} failed.';
        } else {
          message = Locales.string(context, 'error_arranging_tables');
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 3),
            backgroundColor: errorCount > 0 ? kOrangeColor : null,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isArrangingTables = false;
        });
      }
    }
  }

  // Helper method to persist a single table position
  // Throws error if API call fails so sequential processing can handle it
  Future<void> _persistTablePosition(Map table) async {
    final id = _positionIdOf(table);
    if (id == null) {
      throw Exception('Position ID is null');
    }

    final x = double.tryParse(table["locationX"]?.toString() ?? "0") ?? 0.0;
    final y = double.tryParse(table["locationY"]?.toString() ?? "0") ?? 0.0;

    // Await and let errors propagate for sequential handling
    final response = await updatePositionXY(id, x.toString(), y.toString());

    // Check if response indicates success (if it returns a Map)
    if (response is Map && response["isSuccessful"] == false) {
      throw Exception(response["message"]?.toString() ?? 'API returned isSuccessful: false');
    }
  }

  // Calculate positions based on arrangement type
  List<Offset> _calculateArrangementPositions(
    TableArrangementType type,
    int count,
    Rect bounds,
    double spacing,
  ) {
    switch (type) {
      case TableArrangementType.rectangle:
        return _arrangeRectangle(count, bounds, spacing);
      case TableArrangementType.circle:
        return _arrangeCircle(count, bounds, spacing);
      case TableArrangementType.concentricCircles:
        return _arrangeConcentricCircles(count, bounds, spacing);
      case TableArrangementType.linearRows:
        return _arrangeLinearRows(count, bounds, spacing);
      case TableArrangementType.ushape:
        return _arrangeUShape(count, bounds, spacing);
      case TableArrangementType.lshape:
        return _arrangeLShape(count, bounds, spacing);
      case TableArrangementType.diamond:
        return _arrangeDiamond(count, bounds, spacing);
      case TableArrangementType.spiral:
        return _arrangeSpiral(count, bounds, spacing);
    }
  }

  // Rectangle Grid arrangement
  List<Offset> _arrangeRectangle(int count, Rect bounds, double spacing) {
    if (count == 0) return [];
    if (count == 1) return [Offset(bounds.center.dx, bounds.center.dy)];

    final cols = math.sqrt(count.toDouble()).ceil().toInt();
    final rows = (count / cols).ceil().toInt();

    final totalW = (cols - 1) * spacing;
    final totalH = (rows - 1) * spacing;

    final startX = bounds.center.dx - totalW / 2;
    final startY = bounds.center.dy - totalH / 2;

    final positions = <Offset>[];
    for (int i = 0; i < count; i++) {
      final row = i ~/ cols;
      final col = i % cols;
      positions.add(Offset(startX + col * spacing, startY + row * spacing));
    }
    return positions;
  }

  // Circle arrangement
  List<Offset> _calculateCirclePositions(int count, double centerX, double centerY, double radius) {
    if (count == 0) return [];
    if (count == 1) return [Offset(centerX, centerY)];

    final positions = <Offset>[];
    final angleStep = (2 * math.pi) / count;

    for (int i = 0; i < count; i++) {
      final angle = i * angleStep;
      final x = centerX + radius * math.cos(angle);
      final y = centerY + radius * math.sin(angle);
      positions.add(Offset(x, y));
    }
    return positions;
  }

  List<Offset> _arrangeCircle(int count, Rect bounds, double spacing) {
    final radius = (spacing * count) / (2 * math.pi);
    return _calculateCirclePositions(count, bounds.center.dx, bounds.center.dy, radius);
  }

  // Concentric Circles arrangement
  List<Offset> _arrangeConcentricCircles(int count, Rect bounds, double spacing) {
    if (count == 0) return [];
    if (count == 1) return [Offset(bounds.center.dx, bounds.center.dy)];

    final positions = <Offset>[];
    int remaining = count;
    double radius = spacing;
    int ring = 0;

    while (remaining > 0) {
      final tablesInRing = (ring == 0) ? 1 : (6 * ring).clamp(0, remaining);
      final ringPositions = _calculateCirclePositions(
        tablesInRing,
        bounds.center.dx,
        bounds.center.dy,
        radius,
      );
      positions.addAll(ringPositions);
      remaining -= tablesInRing;
      radius += spacing;
      ring++;
    }

    return positions.take(count).toList();
  }

  // Linear Rows arrangement
  List<Offset> _arrangeLinearRows(int count, Rect bounds, double spacing) {
    if (count == 0) return [];
    if (count == 1) return [Offset(bounds.center.dx, bounds.center.dy)];

    final rows = math.sqrt(count.toDouble()).ceil().toInt();
    final cols = (count / rows).ceil().toInt();

    final totalH = (rows - 1) * spacing;
    final startY = bounds.center.dy - totalH / 2;

    final positions = <Offset>[];
    for (int i = 0; i < count; i++) {
      final row = i ~/ cols;
      final col = i % cols;
      final totalW = (math.min(cols, count - row * cols) - 1) * spacing;
      final startX = bounds.center.dx - totalW / 2;
      positions.add(Offset(startX + col * spacing, startY + row * spacing));
    }
    return positions;
  }

  // U-Shape arrangement
  List<Offset> _arrangeUShape(int count, Rect bounds, double spacing) {
    if (count == 0) return [];
    if (count == 1) return [Offset(bounds.center.dx, bounds.center.dy)];
    if (count <= 3) return _arrangeLinearRows(count, bounds, spacing);

    final positions = <Offset>[];
    final sideCount = (count - 2) ~/ 2;
    final bottomCount = count - (sideCount * 2);

    // Left side
    for (int i = 0; i < sideCount; i++) {
      positions.add(Offset(bounds.center.dx - spacing, bounds.center.dy - (sideCount - i) * spacing));
    }

    // Bottom
    for (int i = 0; i < bottomCount; i++) {
      positions.add(Offset(bounds.center.dx - (bottomCount - 1 - i) * spacing / 2, bounds.center.dy + spacing));
    }

    // Right side
    for (int i = 0; i < sideCount; i++) {
      positions.add(Offset(bounds.center.dx + spacing, bounds.center.dy - (sideCount - i) * spacing));
    }

    return positions.take(count).toList();
  }

  // L-Shape arrangement
  List<Offset> _arrangeLShape(int count, Rect bounds, double spacing) {
    if (count == 0) return [];
    if (count == 1) return [Offset(bounds.center.dx, bounds.center.dy)];

    final positions = <Offset>[];
    final verticalCount = (count / 2).ceil().toInt();
    final horizontalCount = count - verticalCount;

    // Vertical line
    for (int i = 0; i < verticalCount; i++) {
      positions.add(Offset(bounds.center.dx - spacing, bounds.center.dy - (verticalCount - 1 - i) * spacing));
    }

    // Horizontal line (starting from bottom of vertical)
    for (int i = 1; i < horizontalCount; i++) {
      positions.add(Offset(bounds.center.dx - spacing + i * spacing, bounds.center.dy - (verticalCount - 1) * spacing));
    }

    return positions.take(count).toList();
  }

  // Diamond arrangement
  List<Offset> _arrangeDiamond(int count, Rect bounds, double spacing) {
    if (count == 0) return [];
    if (count == 1) return [Offset(bounds.center.dx, bounds.center.dy)];

    final positions = <Offset>[];
    int remaining = count;
    int layer = 0;

    while (remaining > 0) {
      final tablesInLayer = (layer == 0) ? 1 : (4 * layer).clamp(0, remaining);
      final layerSpacing = spacing * (layer + 1);

      if (layer == 0) {
        positions.add(Offset(bounds.center.dx, bounds.center.dy));
      } else {
        // Top
        for (int i = 0; i < layer && positions.length < count; i++) {
          positions.add(Offset(bounds.center.dx - layerSpacing + i * spacing * 2, bounds.center.dy - layerSpacing));
        }
        // Right
        for (int i = 0; i < layer && positions.length < count; i++) {
          positions.add(Offset(bounds.center.dx + layerSpacing, bounds.center.dy - layerSpacing + i * spacing * 2));
        }
        // Bottom
        for (int i = 0; i < layer && positions.length < count; i++) {
          positions.add(Offset(bounds.center.dx + layerSpacing - i * spacing * 2, bounds.center.dy + layerSpacing));
        }
        // Left
        for (int i = 0; i < layer && positions.length < count; i++) {
          positions.add(Offset(bounds.center.dx - layerSpacing, bounds.center.dy + layerSpacing - i * spacing * 2));
        }
      }

      remaining -= tablesInLayer;
      layer++;
    }

    return positions.take(count).toList();
  }

  // Spiral arrangement
  List<Offset> _arrangeSpiral(int count, Rect bounds, double spacing) {
    if (count == 0) return [];
    if (count == 1) return [Offset(bounds.center.dx, bounds.center.dy)];

    final positions = <Offset>[];
    double angle = 0;
    double radius = spacing;
    final angleStep = 0.5;

    positions.add(Offset(bounds.center.dx, bounds.center.dy));

    for (int i = 1; i < count; i++) {
      angle += angleStep;
      radius += spacing / (2 * math.pi);
      final x = bounds.center.dx + radius * math.cos(angle);
      final y = bounds.center.dy + radius * math.sin(angle);
      positions.add(Offset(x, y));
    }

    return positions;
  }

  @override
  Widget build(BuildContext context) {
    final selectedTable = ref.watch(selectedTableProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final screenTitleStyle = theme.textTheme.titleLarge?.copyWith(
          color: cs.onSurface,
          fontWeight: FontWeight.w900,
          fontFamily: appFontFamily,
        ) ??
        TextStyle(
          color: cs.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          fontFamily: appFontFamily,
        );

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 650;

          Future<void> deleteSelected() async {
            if (selectedTable == null) return;
            showCupertinoModalPopup(
              context: context,
              builder: (context) {
                return SimpleCupertinoDialog(
                  contentText: '',
                  alertText: 'Do you want to delete position',
                  yesPressed: () async {
                    var body = await TablesRepository().removePosition(
                      selectedTable["positionId"] ?? selectedTable["position_id"],
                    );
                    if (body?["isSuccessful"] ?? false) {
                      showAlert(context, "Position deleted successfully");
                      tablePositions.remove(selectedTable);
                      positions.remove(selectedTable);
                      ref.read(selectedTableProvider.notifier).state = null;
                      Navigator.pop(context);
                    } else {
                      showError(body?["message"] ?? "Failed to delete position", context);
                      Navigator.pop(context);
                    }
                  },
                  noPressed: () => Navigator.pop(context),
                );
              },
            );
          }

          Future<void> editSelected() async {
            if (selectedTable == null) return;
            final initial = Map<String, dynamic>.from(selectedTable);
            Navigator.push(
              context,
              CupertinoPageRoute(builder: (_) => AddPositionPage(initialPosition: initial)),
            ).then((result) async {
              if (result == true && mounted) {
                try {
                  positions = await TablesRepository().getAllPositions();
                } catch (_) {}
                await fetchTablePositions();
                ref.read(selectedTableProvider.notifier).state = null;
              }
            });
          }

          Future<void> addPosition() async {
            Navigator.push(
              context,
              CupertinoPageRoute(builder: (_) => const AddPositionPage()),
            ).then((result) async {
              if (result == true && mounted) {
                try {
                  positions = await TablesRepository().getAllPositions();
                } catch (_) {}
                await fetchTablePositions();
              }
            });
          }

          Widget actionButton({
            required Widget child,
            required VoidCallback onTap,
            Color? color,
            double? width,
          }) {
            return SizedBox(
              width: width,
              height: 52,
              child: CustomButton(
                onTap: onTap,
                color: color,
                widget: Center(child: child),
              ),
            );
          }

          final actions = <Widget>[
            if (selectedTable != null)
              actionButton(
                width: isMobile ? 56 : 100,
                color: kRedColor.withValues(alpha: 0.55),
                onTap: deleteSelected,
                child: const Icon(Icons.delete, color: kWhiteColor),
              ),
            if (selectedTable != null)
              actionButton(
                width: isMobile ? null : 150,
                color: kBlueColor.withValues(alpha: 0.70),
                onTap: editSelected,
                child: isMobile
                    ? const Icon(Icons.edit, color: kWhiteColor)
                    : LocaleText('edit_position', style: textNormalWhiteStyle),
              ),
            actionButton(
              width: isMobile ? null : 170,
              onTap: addPosition,
              child: LocaleText("Add Position", style: textNormalWhiteStyle),
            ),
            IgnorePointer(
              ignoring: _isArrangingTables,
              child: Opacity(
                opacity: _isArrangingTables ? 0.6 : 1.0,
                child: actionButton(
                  width: isMobile ? null : 200,
                  onTap: _showArrangeDialog,
                  child: _isArrangingTables
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(kWhiteColor),
                          ),
                        )
                      : LocaleText("arrange_tables", style: textNormalWhiteStyle),
                ),
              ),
            ),
            actionButton(
              width: isMobile ? null : 210,
              onTap: () {
                setState(() {
                  _isEditLayoutMode = !_isEditLayoutMode;
                });
              },
              color: _isEditLayoutMode ? kOrangeColor : kPrimaryColor,
              child: Text(
                _isEditLayoutMode ? 'Exit Layout Edit' : 'Edit Layout',
                style: textNormalWhiteStyle,
              ),
            ),
          ];

          if (!isMobile) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (int i = 0; i < actions.length; i++) ...[
                  actions[i],
                  if (i != actions.length - 1) sizedBoxWidth(10),
                ],
              ],
            );
          }

          // Mobile: bottom action sheet with wrapping buttons.
          return SafeArea(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                runSpacing: 10,
                spacing: 10,
                children: actions
                    .map((w) => SizedBox(
                          width: (constraints.maxWidth - 12 * 2 - 10) / 2,
                          child: w,
                        ))
                    .toList(),
              ),
            ),
          );
        },
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SizedBox(
            height: getHeight(context),
            width: getWidth(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sizedBox10,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 20.0),
                      child: IconButton(
                        icon: Icon(Icons.arrow_back_ios, color: cs.onSurface),
                        onPressed: () {
                          ref.read(selectedTableProvider.notifier).state = null;
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 20.0),
                      child: LocaleText(
                        "Tables",
                        style: screenTitleStyle,
                      ),
                    ),
                    sizedBoxWidth10,
                    SizedBox(
                      width: getWidth(context) / 3,
                      child: CupertinoTextField(
                        style: TextStyle(
                          color: cs.onSurface,
                          fontSize: 15,
                          fontFamily: appFontFamily,
                        ),
                        onChanged: (String v) {
                          dynamic _zoneIdOf(dynamic m) {
                            if (m is! Map) return null;
                            return m["positionZoneId"] ?? m["position_zone_id"];
                          }

                          if (v.isEmpty) {
                            tablePositions.clear();
                            if (selectedZone == null ||
                                selectedZone!["positionZoneId"] == null) {
                              tablePositions.addAll(allPositions);
                            } else {
                              final filteredByZone = allPositions
                                  .where((element) =>
                              selectedZone!["positionZoneId"] ==
                                  _zoneIdOf(element))
                                  .toList();
                              tablePositions.addAll(filteredByZone);
                            }
                            sortPositions(false);
                          } else {
                            final baseList = selectedZone == null ||
                                selectedZone!["positionZoneId"] == null
                                ? allPositions
                                : allPositions
                                .where((element) =>
                            selectedZone!["positionZoneId"] ==
                                _zoneIdOf(element))
                                .toList();

                            final filteredItems = baseList
                                .where((position) => position["number"]
                                .toString()
                                .toLowerCase()
                                .contains(v.toLowerCase()))
                                .toList();

                            tablePositions = filteredItems;
                            sortPositions(false);
                          }
                          if (mounted) setState(() {});
                        },
                        padding: paddingBy10,
                        prefix: Padding(
                          padding: EdgeInsets.only(left: 8.0),
                          child: Icon(Icons.search, color: cs.onSurfaceVariant),
                        ),
                        decoration: BoxDecoration(
                          borderRadius: roundedRadiusBy30,
                          color: cs.surfaceContainerHighest,
                          border: Border.all(
                            color: cs.outline.withValues(alpha: 0.22),
                          ),
                        ),
                        placeholderStyle: TextStyle(
                          fontSize: 14,
                          color: cs.onSurfaceVariant.withValues(alpha: 0.85),
                          fontFamily: appFontFamily,
                        ),
                        placeholder: Locales.string(context, 'Table number'),
                        controller: txtSearchTableNumber,
                      ),
                    ),
                  ],
                ),
                sizedBox20,
                SizedBox(
                  width: getWidth(context),
                  height: 50,
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                    shrinkWrap: true,
                    scrollDirection: Axis.horizontal,
                    itemCount: positionZones.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () async {
                          if (allPositions.isEmpty) return;

                          dynamic _zoneIdOf(dynamic m) {
                            if (m is! Map) return null;
                            return m["positionZoneId"] ?? m["position_zone_id"];
                          }

                          buttonIndex = index;
                          selectedZone = positionZones[index];
                          tablePositions.clear();

                          if (selectedZone == null ||
                              selectedZone!["positionZoneId"] == null) {
                            tablePositions.addAll(allPositions);
                          } else {
                            final newItems = allPositions
                                .where((element) =>
                            selectedZone!["positionZoneId"] ==
                                _zoneIdOf(element))
                                .toList();
                            tablePositions.addAll(newItems);
                          }

                          sortPositions(false);
                          if (mounted) setState(() {});
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 50,
                            vertical: kPaddingSmall,
                          ),
                          decoration: BoxDecoration(
                            color: buttonIndex != index
                                ? cs.surfaceContainerHighest
                                : kPrimaryColor,
                            borderRadius: index == positionZones.length - 1
                                ? BorderRadius.horizontal(
                              right: appSurfaceRadius.topLeft,
                            )
                                : index == 0
                                ? BorderRadius.horizontal(
                              left: appSurfaceRadius.topLeft,
                            )
                                : null,
                            border: Border.all(
                              width: 1,
                              color: cs.outline.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              positionZones[index]["positionZoneName"],
                              style: TextStyle(
                                color: buttonIndex == index
                                    ? kWhiteColor
                                    : cs.onSurface,
                                fontSize: 12,
                                fontFamily: appFontFamily,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                sizedBox20,
                Expanded(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: roundedRadiusBy15,
                        child: selectedZone != null &&
                            selectedZone?["image_data"] != null
                            ? Image.memory(
                          filterQuality: FilterQuality.low,
                          gaplessPlayback: true,
                          base64Decode(selectedZone!["image_data"]),
                          fit: BoxFit.cover,
                          width: getWidth(context),
                          height: getHeight(context),
                        )
                            : Container(),
                      ),
                      SizedBox(
                        width: getWidth(context),
                        child: tablePositions.isNotEmpty
                            ? OrientationBuilder(
                          builder: (context, orientation) {
                            return  CustomDraggableGrid(
                              key: _gridKey,
                              tablePositions: tablePositions,
                              allPositions: allPositions,
                              orientation: orientation,
                              isEditMode: _isEditLayoutMode,
                              onTableMoved: _updateTablePositionById,
                              zoneId: selectedZone?["positionZoneId"]?.toString(),
                            );
                          },
                        )
                            : Center(
                          child: LocaleText(
                            "no_position_found",
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                                  color: cs.onSurface,
                                  fontFamily: appFontFamily,
                                ) ??
                                TextStyle(
                                  color: cs.onSurface,
                                  fontSize: 16,
                                  fontFamily: appFontFamily,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

class CustomDraggableGrid extends ConsumerStatefulWidget {
  const CustomDraggableGrid({
    Key? key,
    required this.tablePositions,
    required this.orientation,
    required this.allPositions,
    required this.isEditMode,
    required this.onTableMoved,
    required this.zoneId,
  }) : super(key: key);

  final List tablePositions;
  final List allPositions;
  final Orientation orientation;
  final bool isEditMode;
  final void Function(String positionId, double x, double y) onTableMoved;
  final String? zoneId;

  @override
  ConsumerState<CustomDraggableGrid> createState() {
    return _CustomDraggableGridState();
  }
}

class _CustomDraggableGridState extends ConsumerState<CustomDraggableGrid> {
  static const double _minScale = 0.3;
  static const double _maxScale = 6.0;
  static const double _zoomStep = 0.3;

  static const double _worldWidth = 12000.0;
  static const double _worldHeight = 8000.0;

  static const double _originShiftX = _worldWidth / 2;
  static const double _originShiftY = _worldHeight / 2;

  static const double _tableW = 150.0;
  static const double _tableH = 150.0;

  static const double _edgePanTrigger = 72.0;
  static const double _edgePanStep = 18.0;

  final TransformationController _transformationController =
  TransformationController();
  final GlobalKey _viewerKey = GlobalKey();

  double? _persistWorldXAtDragStart;
  double? _persistWorldYAtDragStart;

  String? _draggingPositionId;
  Offset? _dragPointerOffsetInScene;
  Offset? _lastGlobalPointerPosition;

  Timer? _edgePanTimer;
  bool _initialDone = false;

  String get _zoomStorageKey {
    final String zoneKey = widget.zoneId == null || widget.zoneId!.isEmpty
        ? 'default'
        : widget.zoneId!;
    return 'dine_in_zoom_state_camera_$zoneKey';
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }

      await _loadSavedZoomOrFit();
      _initialDone = true;
    });
  }

  @override
  void didUpdateWidget(CustomDraggableGrid oldWidget) {
    super.didUpdateWidget(oldWidget);

    final bool zoneChanged = oldWidget.zoneId != widget.zoneId;
    final bool layoutChanged = _buildLayoutSignature(oldWidget.tablePositions) !=
        _buildLayoutSignature(widget.tablePositions);

    if (!mounted) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }

      if (zoneChanged) {
        await _loadSavedZoomOrFit();
        return;
      }

      if (layoutChanged && _draggingPositionId == null) {
        _fitToView();
      }
    });
  }

  @override
  void dispose() {
    _edgePanTimer?.cancel();
    _transformationController.dispose();

    super.dispose();
  }

  String _buildLayoutSignature(List items) {
    final StringBuffer buffer = StringBuffer();

    for (final dynamic item in items) {
      final String id = _positionIdOf(item) ?? '';
      final double x = _locationXOf(item);
      final double y = _locationYOf(item);
      buffer.write('$id:$x:$y|');
    }

    return buffer.toString();
  }

  double _vw() {
    return getWidth(context);
  }

  double _vh() {
    return getHeight(context);
  }

  double _currentScale() {
    final List<double> m = _transformationController.value.storage;
    return m[0];
  }

  Offset _currentTranslation() {
    final List<double> m = _transformationController.value.storage;
    return Offset(m[12], m[13]);
  }

  Matrix4 _matrixFrom(double scale, Offset translation) {
    return Matrix4.identity()
      ..translate(translation.dx, translation.dy)
      ..scale(scale);
  }

  double _worldX(Map table) {
    final double raw =
        double.tryParse(table["locationX"]?.toString() ?? "0") ?? 0.0;
    return raw + _originShiftX;
  }

  double _worldY(Map table) {
    final double raw =
        double.tryParse(table["locationY"]?.toString() ?? "0") ?? 0.0;
    return raw + _originShiftY;
  }

  String? _positionIdOf(dynamic m) {
    if (m is! Map) {
      return null;
    }

    final dynamic v = m["positionId"] ?? m["position_id"];
    final String? s = v?.toString();

    if (s == null || s.isEmpty) {
      return null;
    }

    return s;
  }

  double _locationXOf(dynamic table) {
    return double.tryParse(
      (table is Map ? table["locationX"] : null)?.toString() ?? "0",
    ) ??
        0.0;
  }

  double _locationYOf(dynamic table) {
    return double.tryParse(
      (table is Map ? table["locationY"] : null)?.toString() ?? "0",
    ) ??
        0.0;
  }

  double _clampWorldX(double value) {
    return value
        .clamp(-_originShiftX + 24, _originShiftX - _tableW - 24)
        .toDouble();
  }

  double _clampWorldY(double value) {
    return value
        .clamp(-_originShiftY + 24, _originShiftY - _tableH - 24)
        .toDouble();
  }

  void _applyPositionLocally(String positionId, double x, double y) {
    final int allPosIndex = widget.allPositions.indexWhere((dynamic p) {
      return _positionIdOf(p) == positionId;
    });

    if (allPosIndex != -1) {
      widget.allPositions[allPosIndex]["locationX"] = x;
      widget.allPositions[allPosIndex]["locationY"] = y;
    }

    final int globalPosIndex = positions.indexWhere((dynamic p) {
      return _positionIdOf(p) == positionId;
    });

    if (globalPosIndex != -1) {
      positions[globalPosIndex]["locationX"] = x;
      positions[globalPosIndex]["locationY"] = y;
    }
  }

  Map? _findTableByPositionId(String positionId) {
    try {
      return widget.tablePositions.firstWhere((dynamic item) {
        return _positionIdOf(item) == positionId;
      });
    } catch (_) {
      return null;
    }
  }

  Offset? _viewerLocalFromGlobal(Offset globalPosition) {
    final BuildContext? viewerContext = _viewerKey.currentContext;
    if (viewerContext == null) {
      return null;
    }

    final RenderObject? renderObject = viewerContext.findRenderObject();
    if (renderObject is! RenderBox) {
      return null;
    }

    return renderObject.globalToLocal(globalPosition);
  }

  Size _viewerSize() {
    final BuildContext? viewerContext = _viewerKey.currentContext;
    if (viewerContext == null) {
      return Size(_vw(), _vh());
    }

    final RenderObject? renderObject = viewerContext.findRenderObject();
    if (renderObject is! RenderBox) {
      return Size(_vw(), _vh());
    }

    return renderObject.size;
  }

  Offset _tableSceneTopLeft(Map table) {
    return Offset(_worldX(table), _worldY(table));
  }

  void _handleTablePanStart(Map table, DragStartDetails details) {
    if (!widget.isEditMode) {
      return;
    }

    final String? positionId = _positionIdOf(table);
    if (positionId == null) {
      return;
    }

    final Offset? viewerLocal = _viewerLocalFromGlobal(details.globalPosition);
    if (viewerLocal == null) {
      return;
    }

    final Offset scenePoint = _transformationController.toScene(viewerLocal);
    final Offset tableTopLeft = _tableSceneTopLeft(table);

    _draggingPositionId = positionId;
    _dragPointerOffsetInScene = scenePoint - tableTopLeft;
    _lastGlobalPointerPosition = details.globalPosition;
    _persistWorldXAtDragStart = _locationXOf(table);
    _persistWorldYAtDragStart = _locationYOf(table);

    ref.read(selectedTableProvider.notifier).state = table;

    _startEdgePan();

    setState(() {});
  }

  void _handleTablePanUpdate(Map table, DragUpdateDetails details) {
    if (!widget.isEditMode) {
      return;
    }

    final String? positionId = _positionIdOf(table);
    if (positionId == null) {
      return;
    }

    _lastGlobalPointerPosition = details.globalPosition;
    _updateDraggedTableFromGlobal(positionId, details.globalPosition);
  }

  Future<void> _handleTablePanEnd(Map table) async {
    if (!widget.isEditMode) {
      return;
    }

    _edgePanTimer?.cancel();
    _edgePanTimer = null;

    final String? positionId = _positionIdOf(table);
    _draggingPositionId = null;
    _dragPointerOffsetInScene = null;
    _lastGlobalPointerPosition = null;

    setState(() {});

    if (positionId == null) {
      return;
    }

    await _persistPosition(table);
  }

  void _updateDraggedTableFromGlobal(String positionId, Offset globalPosition) {
    final Map? table = _findTableByPositionId(positionId);
    if (table == null) {
      return;
    }

    final Offset? viewerLocal = _viewerLocalFromGlobal(globalPosition);
    if (viewerLocal == null) {
      return;
    }

    final Offset scenePoint = _transformationController.toScene(viewerLocal);
    final Offset pointerOffset =
        _dragPointerOffsetInScene ?? const Offset(_tableW / 2, _tableH / 2);

    final Offset sceneTopLeft = scenePoint - pointerOffset;

    final double rawX = _clampWorldX(sceneTopLeft.dx - _originShiftX);
    final double rawY = _clampWorldY(sceneTopLeft.dy - _originShiftY);

    table["locationX"] = rawX;
    table["locationY"] = rawY;

    _applyPositionLocally(positionId, rawX, rawY);
    widget.onTableMoved(positionId, rawX, rawY);

    setState(() {});
  }

  void _startEdgePan() {
    _edgePanTimer?.cancel();

    _edgePanTimer = Timer.periodic(const Duration(milliseconds: 16), (Timer t) {
      if (!mounted) {
        return;
      }

      if (_draggingPositionId == null || _lastGlobalPointerPosition == null) {
        return;
      }

      final Offset? local =
      _viewerLocalFromGlobal(_lastGlobalPointerPosition!);
      if (local == null) {
        return;
      }

      final Size size = _viewerSize();

      double dx = 0.0;
      double dy = 0.0;

      if (local.dx < _edgePanTrigger) {
        dx = ((_edgePanTrigger - local.dx) / _edgePanTrigger) * _edgePanStep;
      } else if (local.dx > size.width - _edgePanTrigger) {
        dx = -((local.dx - (size.width - _edgePanTrigger)) / _edgePanTrigger) *
            _edgePanStep;
      }

      if (local.dy < _edgePanTrigger) {
        dy = ((_edgePanTrigger - local.dy) / _edgePanTrigger) * _edgePanStep;
      } else if (local.dy > size.height - _edgePanTrigger) {
        dy = -((local.dy - (size.height - _edgePanTrigger)) / _edgePanTrigger) *
            _edgePanStep;
      }

      if (dx == 0.0 && dy == 0.0) {
        return;
      }

      final double scale = _currentScale();
      final Offset translation = _currentTranslation();

      _transformationController.value =
          _matrixFrom(scale, Offset(translation.dx + dx, translation.dy + dy));

      _updateDraggedTableFromGlobal(
        _draggingPositionId!,
        _lastGlobalPointerPosition!,
      );
    });
  }

  Map<String, double> _contentBoundsWorld() {
    if (widget.tablePositions.isEmpty) {
      return <String, double>{
        "minX": _originShiftX - 300,
        "minY": _originShiftY - 300,
        "maxX": _originShiftX + 300,
        "maxY": _originShiftY + 300,
      };
    }

    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    for (final dynamic t in widget.tablePositions) {
      final double x = _worldX(t);
      final double y = _worldY(t);

      if (x < minX) {
        minX = x;
      }
      if (y < minY) {
        minY = y;
      }
      if (x + _tableW > maxX) {
        maxX = x + _tableW;
      }
      if (y + _tableH > maxY) {
        maxY = y + _tableH;
      }
    }

    const double pad = 200.0;

    return <String, double>{
      "minX": minX - pad,
      "minY": minY - pad,
      "maxX": maxX + pad,
      "maxY": maxY + pad,
    };
  }

  void _fitToView() {
    final Map<String, double> bounds = _contentBoundsWorld();

    final double minX = bounds["minX"]!;
    final double minY = bounds["minY"]!;
    final double maxX = bounds["maxX"]!;
    final double maxY = bounds["maxY"]!;

    final double contentW = maxX - minX;
    final double contentH = maxY - minY;

    if (contentW <= 0 || contentH <= 0 || !contentW.isFinite || !contentH.isFinite) {
      _resetZoom();
      return;
    }

    final double vw = _vw();
    final double vh = _vh();

    const double padding = 60.0;
    final double sx = (vw - padding * 2) / contentW;
    final double sy = (vh - padding * 2) / contentH;

    final double scale =
    (sx < sy ? sx : sy).clamp(_minScale, _maxScale * 0.9).toDouble();

    final double cx = minX + contentW / 2;
    final double cy = minY + contentH / 2;

    final Offset offset = Offset(
      vw / 2 - cx * scale,
      vh / 2 - cy * scale,
    );

    setState(() {
      _transformationController.value = _matrixFrom(scale, offset);
    });
  }

  void _setZoomKeepingCenter(double nextScale) {
    final double vw = _vw();
    final double vh = _vh();
    final Offset center = Offset(vw / 2, vh / 2);

    final double currentScale = _currentScale().clamp(_minScale, _maxScale);
    final Offset translation = _currentTranslation();

    final Offset scene = (center - translation) / currentScale;
    final Offset nextTranslation = center - scene * nextScale;

    setState(() {
      _transformationController.value =
          _matrixFrom(nextScale, nextTranslation);
    });
  }

  void _zoomIn() {
    final double current = _currentScale();
    final double next = (current + _zoomStep).clamp(_minScale, _maxScale);
    _setZoomKeepingCenter(next);
  }

  void _zoomOut() {
    final double current = _currentScale();
    final double next = (current - _zoomStep).clamp(_minScale, _maxScale);
    _setZoomKeepingCenter(next);
  }

  void _resetZoom() {
    setState(() {
      _transformationController.value = Matrix4.identity();
    });
  }

  Future<void> _saveZoom() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final double scale = _currentScale().clamp(_minScale, _maxScale);
      final Offset offset = _currentTranslation();

      final Map<String, dynamic> data = <String, dynamic>{
        "scale": scale,
        "offsetX": offset.dx,
        "offsetY": offset.dy,
      };

      await prefs.setString(_zoomStorageKey, jsonEncode(data));

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Locales.string(context, 'zoom_saved')),
          duration: const Duration(seconds: 2),
          backgroundColor: kPrimaryColor,
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Locales.string(context, 'error_saving_zoom')),
          duration: const Duration(seconds: 2),
          backgroundColor: kRedColor,
        ),
      );
    }
  }

  Future<void> _loadSavedZoomOrFit() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_zoomStorageKey);

      if (raw == null) {
        _fitToView();
        return;
      }

      final Map<String, dynamic> m =
      jsonDecode(raw) as Map<String, dynamic>;

      final double scale =
      ((m["scale"] as num?)?.toDouble() ?? 1.0).clamp(_minScale, _maxScale);
      final double ox = (m["offsetX"] as num?)?.toDouble() ?? 0.0;
      final double oy = (m["offsetY"] as num?)?.toDouble() ?? 0.0;

      setState(() {
        _transformationController.value =
            _matrixFrom(scale, Offset(ox, oy));
      });
    } catch (_) {
      _fitToView();
    }
  }

  Future<void> _persistPosition(Map table) async {
    final String? id = _positionIdOf(table);
    if (id == null) {
      return;
    }

    final double previousX =
        _persistWorldXAtDragStart ?? _locationXOf(table);
    final double previousY =
        _persistWorldYAtDragStart ?? _locationYOf(table);

    try {
      final double x =
          double.tryParse(table["locationX"]?.toString() ?? "0") ?? 0.0;
      final double y =
          double.tryParse(table["locationY"]?.toString() ?? "0") ?? 0.0;

      final dynamic response = await updatePositionXY(id, x.toString(), y.toString());

      if (response is Map && response["isSuccessful"] == false) {
        throw Exception(
          response["message"]?.toString() ??
              'Unable to save table position',
        );
      }
    } catch (_) {
      table["locationX"] = previousX;
      table["locationY"] = previousY;

      _applyPositionLocally(id, previousX, previousY);
      widget.onTableMoved(id, previousX, previousY);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            Locales.string(
              context,
              'something_went_wrong_please_try_again',
            ),
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: kOrangeColor,
        ),
      );

      setState(() {});
    }
  }

  Widget _buildControlButton({
    required String tooltip,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
    required bool isSmall,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color,
        borderRadius: appSurfaceRadius,
        elevation: 4,
        child: InkWell(
          onTap: onTap,
          borderRadius: appSurfaceRadius,
          child: SizedBox(
            width: isSmall ? 44 : 48,
            height: isSmall ? 44 : 48,
            child: Icon(
              icon,
              color: kWhiteColor,
              size: isSmall ? 20 : 24,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTableWidget(Map table) {
    final Widget tableItem = _TableItem(
      table: table,
      isEditMode: widget.isEditMode,
    );

    if (!widget.isEditMode) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          ref.read(selectedTableProvider.notifier).state = table;
        },
        child: tableItem,
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        ref.read(selectedTableProvider.notifier).state = table;
      },
      onPanStart: (DragStartDetails details) {
        _handleTablePanStart(table, details);
      },
      onPanUpdate: (DragUpdateDetails details) {
        _handleTablePanUpdate(table, details);
      },
      onPanEnd: (DragEndDetails details) async {
        await _handleTablePanEnd(table);
      },
      onPanCancel: () async {
        await _handleTablePanEnd(table);
      },
      child: tableItem,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = _vw();
    final bool isSmallScreen = screenWidth < 600;

    if (!_initialDone && widget.tablePositions.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }

        _fitToView();
      });
    }

    final bool viewerShouldHandlePanZoom = _draggingPositionId == null;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        InteractiveViewer(
          key: _viewerKey,
          transformationController: _transformationController,
          minScale: _minScale,
          maxScale: _maxScale,
          boundaryMargin: EdgeInsets.all(double.infinity),
          clipBehavior: Clip.none,
          constrained: false,
          panEnabled: viewerShouldHandlePanZoom,
          scaleEnabled: viewerShouldHandlePanZoom,
          trackpadScrollCausesScale: true,
          child: SizedBox(
            width: _worldWidth,
            height: _worldHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: widget.tablePositions.map((dynamic table) {
                final double x = _worldX(table);
                final double y = _worldY(table);

                return Positioned(
                  left: x,
                  top: y,
                  child: _buildTableWidget(table),
                );
              }).toList(),
            ),
          ),
        ),
        Positioned(
          bottom: isSmallScreen ? 70 : 90,
          right: isSmallScreen ? 16 : 24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isEditMode)
                Container(
                  padding:
                  EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
                  decoration: BoxDecoration(
                    color: kOrangeColor.withValues(alpha: 0.92),
                    borderRadius: appSurfaceRadius,
                  ),
                  child: Text(
                    _draggingPositionId == null
                        ? 'Edit mode: drag tables, pinch/wheel to zoom'
                        : 'Dragging table...',
                    style: const TextStyle(
                      color: kWhiteColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (widget.isEditMode) const SizedBox(height: 8),
              _buildControlButton(
                tooltip: Locales.string(context, 'zoom_in'),
                color: kPrimaryColor,
                icon: Icons.zoom_in,
                onTap: _zoomIn,
                isSmall: isSmallScreen,
              ),
              const SizedBox(height: 8),
              _buildControlButton(
                tooltip: Locales.string(context, 'zoom_out'),
                color: kPrimaryColor,
                icon: Icons.zoom_out,
                onTap: _zoomOut,
                isSmall: isSmallScreen,
              ),
              const SizedBox(height: 8),
              _buildControlButton(
                tooltip: Locales.string(context, 'fit_to_view'),
                color: kBlueColor,
                icon: Icons.fit_screen,
                onTap: _fitToView,
                isSmall: isSmallScreen,
              ),
              const SizedBox(height: 8),
              _buildControlButton(
                tooltip: Locales.string(context, 'reset_zoom'),
                color: kGreyColor.withValues(alpha: 0.7),
                icon: Icons.refresh,
                onTap: _resetZoom,
                isSmall: isSmallScreen,
              ),
              const SizedBox(height: 8),
              _buildControlButton(
                tooltip: Locales.string(context, 'save_zoom'),
                color: kGreenColor,
                icon: Icons.save,
                onTap: _saveZoom,
                isSmall: isSmallScreen,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TableItem extends ConsumerWidget {
  const _TableItem({
    required this.table,
    required this.isEditMode,
  });

  final Map table;
  final bool isEditMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTable = ref.watch(selectedTableProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isSelected = selectedTable == table;
    final tableNumberStyle = TextStyle(
      fontSize: 12,
      fontFamily: appFontFamily,
      fontWeight: FontWeight.w600,
      color: isSelected
          ? cs.onSurface
          : (theme.brightness == Brightness.dark
              ? kWhiteColor
              : cs.onSurface),
      shadows: isSelected
          ? null
          : [
              Shadow(
                color: kBlackColor.withValues(alpha: 0.55),
                blurRadius: 3,
              ),
            ],
    );

    return Container(
      height: 150,
      width: 150,
      decoration: isSelected
          ? BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: appSurfaceRadius,
              border: Border.all(color: cs.primary.withValues(alpha: 0.5)),
            )
          : null,
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: appSurfaceRadius.topLeft),
              child: table["positionType"] != null &&
                  table["positionType"]["image_data"] != null &&
                  table["positionType"]["image_data_busy"] != null
                  ? Image.memory(
                filterQuality: FilterQuality.low,
                gaplessPlayback: true,
                base64Decode(
                  table["positionEntry"] == null
                      ? table["positionType"]["image_data"]
                      : table["positionType"]["image_data_busy"],
                ),
                fit: BoxFit.cover,
              )
                  : Icon(Icons.error, color: cs.error),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
            child: Column(
              children: [
                Text(
                  table["number"]?.toString() ?? "",
                  style: tableNumberStyle,
                ),
                if (isEditMode)
                  Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'Drag',
                      style: TextStyle(
                        fontSize: textSmallStyle.fontSize,
                        fontWeight: FontWeight.w700,
                        color: kOrangeColor,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
