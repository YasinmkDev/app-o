import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/station_repository.dart';
import 'package:resturantpos/services/log_service.dart';

import '../management_responsive.dart';
import 'add_or_edit_station.dart';

class StationManagementPage extends ConsumerStatefulWidget {
  const StationManagementPage({Key? key}) : super(key: key);

  @override
  ConsumerState<StationManagementPage> createState() =>
      _StationManagementPageState();
}

class _StationManagementPageState extends ConsumerState<StationManagementPage> {
  bool _isLoading = false;
  final StationRepository _repository = StationRepository();
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadStations();
    _searchController.addListener(() {
      final next = _searchController.text.trim();
      if (next == _query) return;
      setState(() => _query = next);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStations() async {
    setState(() => _isLoading = true);
    try {
      final result = await _repository.getAllStations();
      if (result != null) {
        stations.clear();
        stations.addAll(result);
        setState(() {});
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Load stations', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error_loading_stations'),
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

  Future<void> _deleteStation(Map<String, dynamic> station) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('delete_station'),
        content: Text(
            '${Locales.string(context, 'are_you_sure_you_want_to_delete_this_station')} ${station['name'] ?? Locales.string(context, 'this_station')}?'),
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
      final stationId =
          station['stationConfigId'] ?? station['station_config_id'];
      if (stationId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('invalid_station_id'),
              backgroundColor: kRedColor,
            ),
          );
        }
        return;
      }

      final employeeIdValue = signedUser?.employeeId ?? nullId;
      final branchIdValue =
          (station['branchId'] ?? station['branch_id'] ?? signedBranch?['branchId'] ?? branchId)
              .toString();
      if (branchIdValue.isEmpty) {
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

      final result = await _repository.deleteStation(
        id: stationId.toString(),
        employeeId: employeeIdValue.toString(),
        branchId: branchIdValue,
      );
      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('station_deleted_successfully'),
              backgroundColor: kGreenColor,
            ),
          );
          _loadStations();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  LocaleText(result['message'] ?? 'failed_to_delete_station'),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Delete station', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error_deleting_station'),
            backgroundColor: kRedColor,
          ),
        );
      }
    }
  }

  List<Map<String, dynamic>> get _filteredStations {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return stations.cast<Map<String, dynamic>>();
    final list = stations.cast<Map<String, dynamic>>();
    return list.where((s) {
      final name = (s['name'] ?? '').toString().toLowerCase();
      final branchName =
          (s['branchName'] ?? s['branch_name'] ?? '').toString().toLowerCase();
      final id = (s['stationConfigId'] ?? s['station_config_id'] ?? '')
          .toString()
          .toLowerCase();
      return name.contains(q) || branchName.contains(q) || id.contains(q);
    }).toList();
  }

  Future<void> _openCreateStation() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddOrEditStationPage(),
      ),
    );
    if (result == true && mounted) _loadStations();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor =
        isDark ? theme.textTheme.titleLarge?.color : kTextColor;
    final compact = managementIsCompactLayout(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          'station_management',
          style: managementAppBarTitleStyle(context, color: titleColor),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.refresh,
              color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            ),
            onPressed: _loadStations,
          ),
          if (!compact) ...[
            const SizedBox(width: 8),
            Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: ElevatedButton.icon(
                onPressed: _openCreateStation,
                icon: const Icon(Icons.add),
                label: const LocaleText('create_station'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: kWhiteColor,
                  padding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      floatingActionButton: compact
          ? FloatingActionButton.extended(
              heroTag: 'station_management_create',
              backgroundColor: kPrimaryColor,
              foregroundColor: kWhiteColor,
              onPressed: _openCreateStation,
              icon: const Icon(Icons.add),
              label: const LocaleText('create_station'),
            )
              .animate()
              .fadeIn(
                duration: 320.ms,
                curve: Curves.easeOutCubic,
              )
              .slideY(
                begin: 0.22,
                end: 0,
                duration: 420.ms,
                curve: Curves.easeOutCubic,
              )
              .scale(
                duration: 420.ms,
                begin: const Offset(0.88, 0.88),
                curve: Curves.easeOutBack,
              )
          : null,
      body: _isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : stations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.computer_outlined,
                        size: 64,
                        color: kGreyColor.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 16),
                      const LocaleText(
                        'no_stations_found',
                        style: TextStyle(
                          fontSize: 18,
                          color: kGreyColor,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadStations,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final cols = w >= 1400
                          ? 3
                          : w >= 980
                              ? 2
                              : 1;

                      return ListView(
                        padding: EdgeInsets.all(kPaddingMedium),
                        children: [
                          _StationSearchBar(
                            controller: _searchController,
                            onClear: () => _searchController.clear(),
                          ),
                          const SizedBox(height: 12),
                          if (_filteredStations.isEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 28),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 52,
                                    color: theme.hintColor.withValues(alpha: 0.7),
                                  ),
                                  const SizedBox(height: 10),
                                  const LocaleText(
                                    'no_results_found',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: kGreyColor,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (cols == 1)
                            ..._filteredStations.map(
                              (station) => Padding(
                                padding: EdgeInsets.only(bottom: 12),
                                child: _StationCard(
                                  station: station,
                                  onEdit: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddOrEditStationPage(
                                            station: station),
                                      ),
                                    );
                                    if (result == true && mounted) {
                                      _loadStations();
                                    }
                                  },
                                  onDelete: () => _deleteStation(station),
                                ),
                              ),
                            )
                          else
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _filteredStations.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: cols == 2 ? 2.7 : 3.1,
                              ),
                              itemBuilder: (context, index) {
                                final station = _filteredStations[index];
                                return _StationCard(
                                  station: station,
                                  onEdit: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddOrEditStationPage(
                                            station: station),
                                      ),
                                    );
                                    if (result == true && mounted) {
                                      _loadStations();
                                    }
                                  },
                                  onDelete: () => _deleteStation(station),
                                );
                              },
                            ),
                        ],
                      );
                    },
                  ),
                ),
    );
  }
}

class _StationSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onClear;

  const _StationSearchBar({
    required this.controller,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(
        color: theme.dividerColor.withValues(alpha: isDark ? 0.50 : 0.70),
      ),
    );

    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        suffixIcon: controller.text.trim().isEmpty
            ? null
            : IconButton(
                tooltip: Locales.string(context, 'clear'),
                onPressed: onClear,
                icon: const Icon(Icons.close),
              ),
        hintText: Locales.string(context, 'search_station'),
        filled: true,
        fillColor: theme.cardColor,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(
            color: theme.colorScheme.primary.withValues(alpha: 0.55),
          ),
        ),
        contentPadding:
            EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

class _StationCard extends StatelessWidget {
  final Map<String, dynamic> station;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _StationCard({
    required this.station,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final stationName = (station['name'] ?? '').toString().trim();
    final branchName =
        (station['branchName'] ?? station['branch_name'] ?? '').toString().trim();
    final stationId = (station['stationConfigId'] ??
            station['station_config_id'] ??
            '')
        .toString()
        .trim();

    Widget kv(String labelKey, String value) {
      if (value.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: Text(
                Locales.string(context, labelKey),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              flex: 7,
              child: Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  ),
                  child: Icon(
                    Icons.computer_outlined,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stationName.isEmpty
                            ? Locales.string(context, 'this_station')
                            : stationName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (branchName.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Text(
                            branchName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.hintColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _StationActions(
                  onEdit: onEdit,
                  onDelete: onDelete,
                ),
              ],
            ),
            kv('branch_name', branchName),
            kv('station_id', stationId),
          ],
        ),
      ),
    );
  }
}

class _StationActions extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _StationActions({
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: Locales.string(context, 'edit'),
          onPressed: onEdit,
          icon: Icon(Icons.edit, color: cs.primary, size: 20),
        ),
        IconButton(
          tooltip: Locales.string(context, 'delete'),
          onPressed: onDelete,
          icon: const Icon(Icons.delete, color: kRedColor, size: 20),
        ),
      ],
    );
  }
}
