import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../models/driver.dart';
import '../../../models/fleet.dart';
import '../../../repositories/fleet_repository.dart';
import '../../../services/log_service.dart';
import '../management_responsive.dart';
import 'add_or_edit_fleet.dart';

class FleetManagementPage extends StatefulWidget {
  const FleetManagementPage({super.key, this.driver});

  /// Optional filter: open fleet vehicles for a specific driver.
  final Driver? driver;

  @override
  State<FleetManagementPage> createState() => _FleetManagementPageState();
}

class _FleetManagementPageState extends State<FleetManagementPage> {
  final FleetRepository _repository = FleetRepository();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  bool _isDeleting = false;
  List<Fleet> _fleets = [];
  String _query = '';

  String? get _driverIdFilter => widget.driver?.driverId?.toString();

  @override
  void initState() {
    super.initState();
    _loadFleet();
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

  Future<void> _loadFleet() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final list = await _repository.getAllByBranch();
      final mapped = <Fleet>[];
      for (final e in list) {
        if (e is Map) mapped.add(Fleet.fromMap(Map<String, dynamic>.from(e)));
      }
      if (!mounted) return;
      setState(() => _fleets = mapped);
    } catch (e) {
      await LogService().log('ERROR', 'Load fleet', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error_loading_fleet'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Fleet> get _filtered {
    final q = _query.trim().toLowerCase();
    final driverFilter = _driverIdFilter?.trim().toLowerCase();

    Iterable<Fleet> list = _fleets;

    if (driverFilter != null && driverFilter.isNotEmpty) {
      list = list.where((f) {
        final d1 = (f.defaultDriverId ?? '').trim().toLowerCase();
        if (d1.isNotEmpty) return d1 == driverFilter;
        final d2 = (f.defaultDriverName ?? '').trim().toLowerCase();
        return d2 == driverFilter;
      });
    }

    if (q.isEmpty) return list.toList();

    return list.where((f) {
      return (f.name ?? '').toLowerCase().contains(q) ||
          (f.type ?? '').toLowerCase().contains(q) ||
          (f.registrationPlate ?? '').toLowerCase().contains(q) ||
          (f.make ?? '').toLowerCase().contains(q) ||
          (f.model ?? '').toLowerCase().contains(q) ||
          (f.vin ?? '').toLowerCase().contains(q) ||
          (f.color ?? '').toLowerCase().contains(q) ||
          (f.defaultDriverName ?? '').toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _openCreate() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddOrEditFleetPage(driver: widget.driver),
      ),
    );
    if (ok == true) _loadFleet();
  }

  Future<void> _openEdit(Fleet fleet) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddOrEditFleetPage(fleet: fleet, driver: widget.driver),
      ),
    );
    if (ok == true) _loadFleet();
  }

  Future<void> _deleteFleet(Fleet fleet) async {
    if (_isDeleting) return;
    final id = fleet.fleetId?.toString().trim() ?? '';
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocaleText('invalid_fleet_id'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    final name = (fleet.name ?? '').trim();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('delete_fleet'),
        content: Text(
          '${Locales.string(context, 'are_you_sure_you_want_to_delete_this_fleet')} ${name.isEmpty ? Locales.string(context, 'this_fleet') : name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const LocaleText('cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: kRedColor),
            child: const LocaleText('delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isDeleting = true);
    try {
      final res = await _repository.delete(id);
      final ok = res['isSuccessful'] == true;
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('fleet_deleted_successfully'),
            backgroundColor: kGreenColor,
          ),
        );
        _loadFleet();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(res['message'] ?? 'failed_to_delete_fleet'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } catch (e) {
      await LogService().log('ERROR', 'Delete fleet', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_deleting_fleet'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final compact = managementIsCompactLayout(context);
    final titleColor = isDark ? theme.textTheme.titleLarge?.color : kTextColor;

    final list = _filtered;
    final driverName = widget.driver == null
        ? null
        : ('${widget.driver!.firstname ?? ''} ${widget.driver!.surname ?? ''}')
            .trim();

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            LocaleText(
              'fleet_management',
              style: managementAppBarTitleStyle(context, color: titleColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (driverName != null && driverName.isNotEmpty)
              Text(
                driverName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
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
            tooltip: Locales.string(context, 'refresh'),
            icon: Icon(
              Icons.refresh,
              color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            ),
            onPressed: _loadFleet,
          ),
          if (!compact) ...[
            const SizedBox(width: 8),
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: ElevatedButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const LocaleText('create_fleet'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: kWhiteColor,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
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
              heroTag: 'fleet_create',
              backgroundColor: kPrimaryColor,
              foregroundColor: kWhiteColor,
              onPressed: _openCreate,
              icon: const Icon(Icons.add),
              label: const LocaleText('create_fleet'),
            )
              .animate()
              .fadeIn(duration: 320.ms, curve: Curves.easeOutCubic)
              .slideY(begin: 0.22, end: 0, duration: 420.ms, curve: Curves.easeOutCubic)
              .scale(duration: 420.ms, begin: const Offset(0.9, 0.9), curve: Curves.easeOutBack)
          : null,
      body: _isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : RefreshIndicator(
              onRefresh: _loadFleet,
              child: ListView(
                padding: EdgeInsets.all(kPaddingMedium),
                children: [
                  _FleetSearchBar(
                    controller: _searchController,
                    onClear: () => _searchController.clear(),
                  ),
                  const SizedBox(height: 12),
                  if (list.isEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.local_shipping_outlined,
                              size: 58,
                              color: theme.hintColor.withValues(alpha: 0.7),
                            ),
                            const SizedBox(height: 10),
                            const LocaleText(
                              'no_fleet_found',
                              style: TextStyle(fontSize: 16, color: kGreyColor),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...list.map(
                      (f) => Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: _FleetCard(
                          fleet: f,
                          onEdit: () => _openEdit(f),
                          onDelete: () => _deleteFleet(f),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _FleetSearchBar extends StatelessWidget {
  const _FleetSearchBar({
    required this.controller,
    required this.onClear,
  });

  final TextEditingController controller;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: Locales.string(context, 'search'),
          prefixIcon: const Icon(Icons.search),
          suffixIcon: controller.text.trim().isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: onClear,
                ),
          filled: true,
          fillColor: kWhiteColor.withValues(alpha: 0.06),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: kGreyColor.withValues(alpha: 0.4)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: kGreyColor.withValues(alpha: 0.4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: kPrimaryColor, width: 1.2),
          ),
        ),
      ),
    );
  }
}

class _FleetCard extends StatelessWidget {
  const _FleetCard({
    required this.fleet,
    required this.onEdit,
    required this.onDelete,
  });

  final Fleet fleet;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final name = (fleet.name ?? '').trim();
    final plate = (fleet.registrationPlate ?? '').trim();
    final type = (fleet.type ?? '').trim();
    final driver = (fleet.defaultDriverName ?? '').trim();
    final makeModel = ('${fleet.make ?? ''} ${fleet.model ?? ''}').trim();
    final vin = (fleet.vin ?? '').trim();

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
                maxLines: 3,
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
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(18),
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
                      color: cs.primary.withValues(alpha: 0.12),
                    ),
                    child:
                        Icon(Icons.local_shipping_rounded, color: cs.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name.isEmpty ? Locales.string(context, 'this_fleet') : name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Row(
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
                  ),
                ],
              ),
              kv('registration_plate', plate),
              kv('fleet_type', type),
              kv('driver', driver),
              kv('make_model', makeModel),
              kv('vin', vin),
            ],
          ),
        ),
      ),
    );
  }
}

