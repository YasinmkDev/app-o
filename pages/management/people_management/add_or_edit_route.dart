import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/delivery_route.dart';
import 'package:resturantpos/models/driver.dart';
import 'package:resturantpos/repositories/driver_repository.dart';
import 'package:resturantpos/repositories/route_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:uuid/uuid.dart';

class AddOrEditRoutePage extends StatefulWidget {
  const AddOrEditRoutePage({super.key, this.route, this.driver});

  final DeliveryRoute? route;
  final Driver? driver; // optional pre-selected driver (from driver screen)

  @override
  State<AddOrEditRoutePage> createState() => _AddOrEditRoutePageState();
}

class _AddOrEditRoutePageState extends State<AddOrEditRoutePage> {
  final _formKey = GlobalKey<FormState>();
  final RouteRepository _repository = RouteRepository();
  final DriverRepository _driverRepository = DriverRepository();

  final _routeNameController = TextEditingController();
  final _regionController = TextEditingController();
  final _cityController = TextEditingController();
  final _citySectorsController = TextEditingController();
  final _assignedVehicleController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isLoading = false;
  bool _isActive = true;

  bool _isLoadingDrivers = true;
  List<Driver> _drivers = [];
  String? _selectedDriverId;

  bool get isEditMode => widget.route != null;

  @override
  void initState() {
    super.initState();
    final r = widget.route;
    if (r != null) {
      _routeNameController.text = r.routeName ?? '';
      _regionController.text = r.region ?? '';
      _cityController.text = r.city ?? '';
      _citySectorsController.text = r.citySectors ?? '';
      _assignedVehicleController.text = r.assignedVehicle ?? '';
      _descriptionController.text = r.description ?? '';
      _isActive = r.isActive ?? true;
      _selectedDriverId = r.assignedDriverId ?? r.assignedDriver;
    } else if (widget.driver?.driverId != null) {
      _selectedDriverId = widget.driver!.driverId;
    }

    _loadDrivers();
  }

  @override
  void dispose() {
    _routeNameController.dispose();
    _regionController.dispose();
    _cityController.dispose();
    _citySectorsController.dispose();
    _assignedVehicleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadDrivers() async {
    if (!mounted) return;
    setState(() => _isLoadingDrivers = true);
    try {
      final list = await _driverRepository.getAllByBranch();
      final mapped = <Driver>[];
      for (final e in list) {
        if (e is Map) mapped.add(Driver.fromMap(Map<String, dynamic>.from(e)));
      }
      if (!mounted) return;
      setState(() => _drivers = mapped);
    } catch (e) {
      await LogService().log('ERROR', 'Load drivers for routes',
          stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error_loading_drivers'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingDrivers = false);
    }
  }

  Map<String, dynamic> _buildBody() {
    final uuid = const Uuid();
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    final companyIdValue =
        signedBranch?['companyId'] ?? defaultCompany?['companyId'] ?? nullId;

    final selectedDriver = _drivers.firstWhere(
      (d) => (d.driverId?.toString() ?? '') == (_selectedDriverId ?? ''),
      orElse: () => Driver(),
    );
    final driverLabel =
        ('${selectedDriver.firstname ?? ''} ${selectedDriver.surname ?? ''}')
            .trim();

    final model = DeliveryRoute(
      routesId: isEditMode ? widget.route!.routesId : uuid.v4(),
      companyId: companyIdValue?.toString(),
      branchId: branchIdValue?.toString(),
      employeeId: signedUser?.employeeId ?? nullId,
      routeName: _routeNameController.text.trim(),
      region: _regionController.text.trim(),
      city: _cityController.text.trim(),
      citySectors: _citySectorsController.text.trim(),
      assignedDriverId: _selectedDriverId,
      // keep the legacy/human label too (helps UI even if API ignores it)
      assignedDriver: driverLabel.isEmpty ? _selectedDriverId : driverLabel,
      assignedVehicle: _assignedVehicleController.text.trim(),
      isActive: _isActive,
      description: _descriptionController.text.trim(),
    );
    return model.toApiMap();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    if (branchIdValue == null || branchIdValue.toString().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocaleText('please_select_a_branch'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final body = _buildBody();
      final res = isEditMode
          ? await _repository.update(body)
          : await _repository.add(body);
      final ok = res['isSuccessful'] == true;
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(isEditMode
                ? 'route_updated_successfully'
                : 'route_created_successfully'),
            backgroundColor: kGreenColor,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(res['message'] ??
                (isEditMode
                    ? 'failed_to_update_route'
                    : 'failed_to_create_route')),
            backgroundColor: kRedColor,
          ),
        );
      }
    } catch (e) {
      await LogService().log('ERROR', 'Save route', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${Locales.string(context, 'error')}: $e'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final title = isEditMode ? 'edit_route' : 'create_route';

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          title,
          style: TextStyle(
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            fontSize: 20,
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
          ? const Center(child: CupertinoActivityIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.all(20),
                children: [
                  _buildText(
                    controller: _routeNameController,
                    labelKey: 'route_name',
                    validatorKey: 'field_cant_be_empty',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildText(
                          controller: _regionController,
                          labelKey: 'region',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildText(
                          controller: _cityController,
                          labelKey: 'city',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _citySectorsController,
                    labelKey: 'city_sectors',
                  ),
                  const SizedBox(height: 12),
                  _buildDriverDropdown(),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _assignedVehicleController,
                    labelKey: 'assigned_vehicle',
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _descriptionController,
                    labelKey: 'description',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                    title: const LocaleText('active'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: LocaleText(
                        isEditMode ? 'update' : 'save',
                        style: const TextStyle(
                          color: kWhiteColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDriverDropdown() {
    final theme = Theme.of(context);
    final items = <DropdownMenuItem<String>>[
      DropdownMenuItem<String>(
        value: '',
        child: Text(
          '${Locales.string(context, 'select')} ${Locales.string(context, 'driver')}',
        ),
      ),
      ..._drivers.map((d) {
        final id = d.driverId?.toString() ?? '';
        final name = ('${d.firstname ?? ''} ${d.surname ?? ''}').trim();
        return DropdownMenuItem<String>(
          value: id,
          child: Text(name.isEmpty ? id : name),
        );
      }),
    ];

    final normalizedValue = (_selectedDriverId ?? '').trim();

    return InputDecorator(
      decoration: InputDecoration(
        labelText: Locales.string(context, 'driver'),
        labelStyle: TextStyle(color: kTextColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: kGreyColor.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kPrimaryColor, width: 1.2),
        ),
        filled: true,
        fillColor: kWhiteColor.withValues(alpha: 0.06),
        contentPadding:
            EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      child: _isLoadingDrivers
          ? Row(
              children: [
                const CupertinoActivityIndicator(),
                const SizedBox(width: 10),
                Text(
                  Locales.string(context, 'loading'),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            )
          : DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: normalizedValue,
                isExpanded: true,
                items: items,
                onChanged: (v) => setState(() {
                  _selectedDriverId = (v == null || v.isEmpty) ? null : v;
                }),
              ),
            ),
    );
  }

  Widget _buildText({
    required TextEditingController controller,
    required String labelKey,
    String? validatorKey,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validatorKey == null
          ? null
          : (v) => (v == null || v.trim().isEmpty)
              ? Locales.string(context, validatorKey)
              : null,
      decoration: InputDecoration(
        labelText: Locales.string(context, labelKey),
        labelStyle: TextStyle(color: kTextColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: kGreyColor.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kPrimaryColor, width: 1.2),
        ),
        filled: true,
        fillColor: kWhiteColor.withValues(alpha: 0.06),
        contentPadding:
            EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}

