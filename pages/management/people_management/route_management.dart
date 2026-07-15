import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../models/delivery_route.dart';
import '../../../models/driver.dart';
import '../../../repositories/route_repository.dart';
import '../../../services/log_service.dart';
import '../management_responsive.dart';
import 'add_or_edit_route.dart';

class RouteManagementPage extends StatefulWidget {
  const RouteManagementPage({super.key, this.driver});

  /// Optional filter: open routes for a specific driver.
  final Driver? driver;

  @override
  State<RouteManagementPage> createState() => _RouteManagementPageState();
}

class _RouteManagementPageState extends State<RouteManagementPage> {
  final RouteRepository _repository = RouteRepository();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  bool _isDeleting = false;
  List<DeliveryRoute> _routes = [];
  String _query = '';

  String? get _driverIdFilter => widget.driver?.driverId?.toString();

  @override
  void initState() {
    super.initState();
    _loadRoutes();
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

  Future<void> _loadRoutes() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final list = await _repository.getAllByBranch();
      final mapped = <DeliveryRoute>[];
      for (final e in list) {
        if (e is Map) {
          mapped.add(DeliveryRoute.fromMap(Map<String, dynamic>.from(e)));
        }
      }
      if (!mounted) return;
      setState(() => _routes = mapped);
    } catch (e) {
      await LogService().log('ERROR', 'Load routes', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error_loading_routes'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<DeliveryRoute> get _filtered {
    final q = _query.trim().toLowerCase();
    final driverFilter = _driverIdFilter?.trim().toLowerCase();

    Iterable<DeliveryRoute> list = _routes;

    if (driverFilter != null && driverFilter.isNotEmpty) {
      list = list.where((r) {
        final d1 = (r.assignedDriverId ?? '').trim().toLowerCase();
        if (d1.isNotEmpty) return d1 == driverFilter;
        // fallback: API might only return assignedDriver as string (id or name)
        final d2 = (r.assignedDriver ?? '').trim().toLowerCase();
        return d2 == driverFilter;
      });
    }

    if (q.isEmpty) return list.toList();

    return list.where((r) {
      final name = (r.routeName ?? '').toLowerCase();
      final region = (r.region ?? '').toLowerCase();
      final city = (r.city ?? '').toLowerCase();
      final sectors = (r.citySectors ?? '').toLowerCase();
      final drv = (r.assignedDriver ?? '').toLowerCase();
      final veh = (r.assignedVehicle ?? '').toLowerCase();
      return name.contains(q) ||
          region.contains(q) ||
          city.contains(q) ||
          sectors.contains(q) ||
          drv.contains(q) ||
          veh.contains(q);
    }).toList();
  }

  Future<void> _openCreate() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddOrEditRoutePage(
          driver: widget.driver,
        ),
      ),
    );
    if (ok == true) _loadRoutes();
  }

  Future<void> _openEdit(DeliveryRoute route) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddOrEditRoutePage(
          route: route,
          driver: widget.driver,
        ),
      ),
    );
    if (ok == true) _loadRoutes();
  }

  Future<void> _deleteRoute(DeliveryRoute route) async {
    if (_isDeleting) return;
    final id = route.routesId?.toString().trim() ?? '';
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocaleText('invalid_route_id'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    final name = (route.routeName ?? '').trim();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('delete_route'),
        content: Text(
          '${Locales.string(context, 'are_you_sure_you_want_to_delete_this_route')} ${name.isEmpty ? Locales.string(context, 'this_route') : name}?',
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
            content: LocaleText('route_deleted_successfully'),
            backgroundColor: kGreenColor,
          ),
        );
        _loadRoutes();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(res['message'] ?? 'failed_to_delete_route'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } catch (e) {
      await LogService().log('ERROR', 'Delete route', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_deleting_route'),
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
              'route_management',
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
            onPressed: _loadRoutes,
          ),
          if (!compact) ...[
            const SizedBox(width: 8),
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: ElevatedButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const LocaleText('create_route'),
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
              heroTag: 'route_create',
              backgroundColor: kPrimaryColor,
              foregroundColor: kWhiteColor,
              onPressed: _openCreate,
              icon: const Icon(Icons.add),
              label: const LocaleText('create_route'),
            )
              .animate()
              .fadeIn(duration: 320.ms, curve: Curves.easeOutCubic)
              .slideY(begin: 0.22, end: 0, duration: 420.ms, curve: Curves.easeOutCubic)
              .scale(duration: 420.ms, begin: const Offset(0.9, 0.9), curve: Curves.easeOutBack)
          : null,
      body: _isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : RefreshIndicator(
              onRefresh: _loadRoutes,
              child: ListView(
                padding: EdgeInsets.all(kPaddingMedium),
                children: [
                  _RouteSearchBar(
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
                              Icons.alt_route_rounded,
                              size: 58,
                              color: theme.hintColor.withValues(alpha: 0.7),
                            ),
                            const SizedBox(height: 10),
                            const LocaleText(
                              'no_routes_found',
                              style: TextStyle(fontSize: 16, color: kGreyColor),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...list.map(
                      (r) => Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: _RouteCard(
                          route: r,
                          onEdit: () => _openEdit(r),
                          onDelete: () => _deleteRoute(r),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _RouteSearchBar extends StatelessWidget {
  const _RouteSearchBar({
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

class _RouteCard extends StatelessWidget {
  const _RouteCard({
    required this.route,
    required this.onEdit,
    required this.onDelete,
  });

  final DeliveryRoute route;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final name = (route.routeName ?? '').trim();
    final city = (route.city ?? '').trim();
    final region = (route.region ?? '').trim();
    final sectors = (route.citySectors ?? '').trim();
    final driver = (route.assignedDriver ?? '').trim();
    final vehicle = (route.assignedVehicle ?? '').trim();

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
                    child: Icon(Icons.alt_route_rounded, color: cs.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name.isEmpty ? Locales.string(context, 'this_route') : name,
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
              kv('region', region),
              kv('city', city),
              kv('city_sectors', sectors),
              kv('assigned_driver', driver),
              kv('assigned_vehicle', vehicle),
            ],
          ),
        ),
      ),
    );
  }
}

