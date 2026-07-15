import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../global/global_vars.dart';
import '../../../repositories/zone_repository.dart';
import 'add_or_edit_zone.dart';

class ZonesManagementPage extends StatefulWidget {
  const ZonesManagementPage({Key? key}) : super(key: key);

  @override
  State<ZonesManagementPage> createState() => _ZonesManagementPageState();
}

class _ZonesManagementPageState extends State<ZonesManagementPage> {
  bool _isLoading = false;
  String? _error;
  final ZoneRepository _zoneRepo = ZoneRepository();

  Future<void> _loadZonesIfNeeded() async {
    if (zones.isNotEmpty && _error == null) {
      setState(() {});
      return;
    }
    await _refreshZones();
  }

  /// Always fetch zones from API and update global list (e.g. after add/edit).
  Future<void> _refreshZones() async {
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    if (branchIdValue.isEmpty) {
      setState(() => _error = 'Branch not selected');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final loaded =
          await _zoneRepo.getZonesByBranchId(branchIdValue) as dynamic;
      List<dynamic> list = loaded is List
          ? loaded
          : (loaded is Map && loaded['data'] is List)
              ? loaded['data'] as List<dynamic>
              : <dynamic>[];
      zones.clear();
      zones.addAll(list);
      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadZonesIfNeeded();
  }

  Future<void> _openAddOrEdit([Map<String, dynamic>? zone]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddOrEditZonePage(zone: zone),
      ),
    );
    if (!mounted) return;
    await _refreshZones();
  }

  Future<void> _confirmDeleteZone(Map<String, dynamic> zone) async {
    final zoneId = (zone['positionZoneId'] ?? zone['position_zone_id'])?.toString();
    final name = (zone['positionZoneName'] ?? zone['position_zone_name'])?.toString();
    if (zoneId == null || zoneId.isEmpty) return;
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    final employeeIdValue = signedUser?.employeeId ?? nullId;
    if (branchIdValue.isEmpty || employeeIdValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Locales.string(context, 'please_select_a_branch')),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(Locales.string(ctx, 'delete_zone')),
        content: Text(
          Locales.string(ctx, 'delete_zone_confirm')
              .replaceAll('{0}', name ?? zoneId),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(Locales.string(ctx, 'cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: kRedColor),
            child: Text(Locales.string(ctx, 'delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _zoneRepo.deleteZone(zoneId, employeeIdValue, branchIdValue);
      if (!mounted) return;
      await _refreshZones();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocaleText('zone_deleted'),
          backgroundColor: kGreenColor,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: kRedColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          'zones',
          style: TextStyle(
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 48, color: kRedColor),
                        const SizedBox(height: 16),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: kRedColor),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _refreshZones,
                          icon: const Icon(Icons.refresh),
                          label: const LocaleText('retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: appButtonRadius,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : zones.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.grid_view_rounded,
                            size: 64,
                            color: kGreyColor.withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: 16),
                          LocaleText(
                            'no_zones_available',
                            style: TextStyle(
                              fontSize: 16,
                              color: kGreyColor.withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () => _openAddOrEdit(),
                            icon: const Icon(Icons.add),
                            label: const LocaleText('add_zone'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPrimaryColor,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: appButtonRadius,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _refreshZones,
                      child: ListView.builder(
                        padding: EdgeInsets.all(20),
                        itemCount: zones.length,
                        itemBuilder: (context, index) {
                          final z = zones[index] is Map
                              ? zones[index] as Map<String, dynamic>
                              : <String, dynamic>{};
                          final name = (z['positionZoneName'] ?? z['position_zone_name'])
                              ?.toString();
                          final description = (z['description'] ?? z['position_zone_description'])
                              ?.toString();
                          final subtitleText = (description ?? '').trim().isEmpty
                              ? null
                              : description;
                          return Card(
                            margin: EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: appButtonRadius,
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 20, vertical: kPaddingSmall),
                              leading: CircleAvatar(
                                backgroundColor: kPrimaryColor.withValues(alpha: 0.2),
                                child: Icon(
                                  Icons.grid_view_rounded,
                                  color: kPrimaryColor,
                                ),
                              ),
                              title: Text(
                                (name ?? '').isEmpty ? 'Zone' : name!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: subtitleText != null && subtitleText.isNotEmpty
                                  ? Text(
                                      subtitleText,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: kGreyColor.withValues(alpha: 0.6),
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    )
                                  : null,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.delete_outline, color: kRedColor, size: 22),
                                    onPressed: () => _confirmDeleteZone(z),
                                    tooltip: Locales.string(context, 'delete'),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    color: kPrimaryColor,
                                  ),
                                ],
                              ),
                              onTap: () => _openAddOrEdit(
                                Map<String, dynamic>.from(z),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
      floatingActionButton: zones.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _openAddOrEdit(),
              backgroundColor: kPrimaryColor,
              icon: const Icon(Icons.add),
              label: const LocaleText('add_zone'),
            )
          : null,
    );
  }
}
