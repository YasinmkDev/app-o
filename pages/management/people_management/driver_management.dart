import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../models/driver.dart';
import '../../../repositories/driver_repository.dart';
import '../../../services/log_service.dart';
import '../management_responsive.dart';
import 'add_or_edit_driver.dart';
import 'route_management.dart';
import 'fleet_management.dart';

class DriverManagementPage extends StatefulWidget {
  const DriverManagementPage({super.key});

  @override
  State<DriverManagementPage> createState() => _DriverManagementPageState();
}

class _DriverManagementPageState extends State<DriverManagementPage> {
  final DriverRepository _repository = DriverRepository();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  bool _isDeleting = false;
  List<Driver> _drivers = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadDrivers();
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

  Future<void> _loadDrivers() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final list = await _repository.getAllByBranch();
      final mapped = <Driver>[];
      for (final e in list) {
        if (e is Map) {
          mapped.add(Driver.fromMap(Map<String, dynamic>.from(e)));
        }
      }
      if (!mounted) return;
      setState(() => _drivers = mapped);
    } catch (e) {
      await LogService().log('ERROR', 'Load drivers', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error_loading_drivers'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Driver> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _drivers;
    return _drivers.where((d) {
      final name =
          '${d.firstname ?? ''} ${d.surname ?? ''}'.trim().toLowerCase();
      final phone = (d.contactMobilePhone ?? '').toLowerCase();
      final id = (d.id ?? '').toLowerCase();
      return name.contains(q) || phone.contains(q) || id.contains(q);
    }).toList();
  }

  Future<void> _openCreate() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddOrEditDriverPage()),
    );
    if (ok == true) _loadDrivers();
  }

  Future<void> _openEdit(Driver driver) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddOrEditDriverPage(driver: driver)),
    );
    if (ok == true) _loadDrivers();
  }

  Future<void> _deleteDriver(Driver driver) async {
    if (_isDeleting) return;

    final id = driver.driverId?.toString().trim() ?? '';
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocaleText('invalid_driver_id'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    final name = ('${driver.firstname ?? ''} ${driver.surname ?? ''}').trim();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('delete_driver'),
        content: Text(
          '${Locales.string(context, 'are_you_sure_you_want_to_delete_this_driver')} ${name.isEmpty ? Locales.string(context, 'this_driver') : name}?',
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
            content: LocaleText('driver_deleted_successfully'),
            backgroundColor: kGreenColor,
          ),
        );
        _loadDrivers();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(res['message'] ?? 'failed_to_delete_driver'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } catch (e) {
      await LogService().log('ERROR', 'Delete driver', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_deleting_driver'),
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

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          'driver_management',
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
            tooltip: Locales.string(context, 'refresh'),
            icon: Icon(
              Icons.refresh,
              color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            ),
            onPressed: _loadDrivers,
          ),
          if (!compact) ...[
            const SizedBox(width: 8),
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: ElevatedButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const LocaleText('create_driver'),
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
              heroTag: 'driver_create',
              backgroundColor: kPrimaryColor,
              foregroundColor: kWhiteColor,
              onPressed: _openCreate,
              icon: const Icon(Icons.add),
              label: const LocaleText('create_driver'),
            )
              .animate()
              .fadeIn(duration: 320.ms, curve: Curves.easeOutCubic)
              .slideY(begin: 0.22, end: 0, duration: 420.ms, curve: Curves.easeOutCubic)
              .scale(duration: 420.ms, begin: const Offset(0.9, 0.9), curve: Curves.easeOutBack)
          : null,
      body: _isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : RefreshIndicator(
              onRefresh: _loadDrivers,
              child: ListView(
                padding: EdgeInsets.all(kPaddingMedium),
                children: [
                  _DriverSearchBar(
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
                              Icons.delivery_dining_outlined,
                              size: 58,
                              color: theme.hintColor.withValues(alpha: 0.7),
                            ),
                            const SizedBox(height: 10),
                            const LocaleText(
                              'no_drivers_found',
                              style: TextStyle(fontSize: 16, color: kGreyColor),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...list.map(
                      (d) => Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: _DriverCard(
                          driver: d,
                          onEdit: () => _openEdit(d),
                          onDelete: () => _deleteDriver(d),
                          onRoutes: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RouteManagementPage(driver: d),
                              ),
                            );
                          },
                          onFleet: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FleetManagementPage(driver: d),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _DriverSearchBar extends StatelessWidget {
  const _DriverSearchBar({
    required this.controller,
    required this.onClear,
  });

  final TextEditingController controller;
  final VoidCallback onClear;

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
        hintText: Locales.string(context, 'search_name_phone_or_email'),
        filled: true,
        fillColor: theme.cardColor,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(
            color: theme.colorScheme.primary.withValues(alpha: 0.55),
          ),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({
    required this.driver,
    required this.onEdit,
    required this.onDelete,
    required this.onRoutes,
    required this.onFleet,
  });

  final Driver driver;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRoutes;
  final VoidCallback onFleet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final name = ('${driver.firstname ?? ''} ${driver.surname ?? ''}').trim();
    final phone = (driver.contactMobilePhone ?? '').trim();
    final idText = (driver.id ?? '').trim();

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
                    child: Icon(Icons.delivery_dining_rounded, color: cs.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name.isEmpty ? Locales.string(context, 'this_driver') : name,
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
                        tooltip: Locales.string(context, 'routes'),
                        onPressed: onRoutes,
                        icon: Icon(Icons.alt_route_rounded,
                            color: cs.primary, size: 20),
                      ),
                      IconButton(
                        tooltip: Locales.string(context, 'fleet'),
                        onPressed: onFleet,
                        icon: Icon(Icons.local_shipping_rounded,
                            color: cs.primary, size: 20),
                      ),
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
              kv('mobile_phone', phone),
              kv('id', idText),
            ],
          ),
        ),
      ),
    );
  }
}

