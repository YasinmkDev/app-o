import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/driver.dart';
import 'package:resturantpos/models/fleet.dart';
import 'package:resturantpos/repositories/driver_repository.dart';
import 'package:resturantpos/repositories/fleet_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:uuid/uuid.dart';

class AddOrEditFleetPage extends StatefulWidget {
  const AddOrEditFleetPage({super.key, this.fleet, this.driver});

  final Fleet? fleet;
  final Driver? driver; // optional pre-selected driver (from driver screen)

  @override
  State<AddOrEditFleetPage> createState() => _AddOrEditFleetPageState();
}

class _AddOrEditFleetPageState extends State<AddOrEditFleetPage> {
  final _formKey = GlobalKey<FormState>();
  final FleetRepository _repository = FleetRepository();
  final DriverRepository _driverRepository = DriverRepository();

  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _plateController = TextEditingController();
  final _colorController = TextEditingController();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _vinController = TextEditingController();
  final _remarkController = TextEditingController();

  final _heightController = TextEditingController();
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();
  final _weightController = TextEditingController();
  final _capacityController = TextEditingController();
  final _fabricationYearController = TextEditingController();

  bool _isLoading = false;
  bool _isActive = true;
  bool _isGps = false;
  bool _isInternalTruck = false;

  bool _isLoadingDrivers = true;
  List<Driver> _drivers = [];
  String? _selectedDriverId;

  bool get isEditMode => widget.fleet != null;

  @override
  void initState() {
    super.initState();
    final f = widget.fleet;
    if (f != null) {
      _nameController.text = f.name ?? '';
      _typeController.text = f.type ?? '';
      _plateController.text = f.registrationPlate ?? '';
      _colorController.text = f.color ?? '';
      _makeController.text = f.make ?? '';
      _modelController.text = f.model ?? '';
      _vinController.text = f.vin ?? '';
      _remarkController.text = f.remark ?? '';

      _heightController.text = (f.height ?? '').toString();
      _lengthController.text = (f.length ?? '').toString();
      _widthController.text = (f.width ?? '').toString();
      _weightController.text = (f.weight ?? '').toString();
      _capacityController.text = (f.capacity ?? '').toString();
      _fabricationYearController.text = (f.fabricationYear ?? '').toString();

      _isActive = f.isActive ?? true;
      _isGps = f.isGps ?? false;
      _isInternalTruck = f.isInternalTruck ?? false;

      _selectedDriverId = f.defaultDriverId;
    } else if (widget.driver?.driverId != null) {
      _selectedDriverId = widget.driver!.driverId;
    }

    _loadDrivers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _plateController.dispose();
    _colorController.dispose();
    _makeController.dispose();
    _modelController.dispose();
    _vinController.dispose();
    _remarkController.dispose();
    _heightController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _weightController.dispose();
    _capacityController.dispose();
    _fabricationYearController.dispose();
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
      await LogService().log('ERROR', 'Load drivers for fleet',
          stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_loading_drivers'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingDrivers = false);
    }
  }

  num _numFromController(TextEditingController c) {
    final t = c.text.trim();
    if (t.isEmpty) return 0;
    return num.tryParse(t) ?? 0;
  }

  int _intFromController(TextEditingController c) {
    final t = c.text.trim();
    if (t.isEmpty) return 0;
    return int.tryParse(t) ?? 0;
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
    final driverName =
        ('${selectedDriver.firstname ?? ''} ${selectedDriver.surname ?? ''}')
            .trim();

    final model = Fleet(
      fleetId: isEditMode ? widget.fleet!.fleetId : uuid.v4(),
      defaultDriverId: _selectedDriverId,
      defaultDriverName: driverName.isEmpty ? null : driverName,
      name: _nameController.text.trim(),
      type: _typeController.text.trim(),
      registrationPlate: _plateController.text.trim(),
      height: _numFromController(_heightController),
      length: _numFromController(_lengthController),
      width: _numFromController(_widthController),
      weight: _numFromController(_weightController),
      capacity: _numFromController(_capacityController),
      color: _colorController.text.trim(),
      fabricationYear: _intFromController(_fabricationYearController),
      remark: _remarkController.text.trim(),
      photo: widget.fleet?.photo,
      isActive: _isActive,
      isGps: _isGps,
      make: _makeController.text.trim(),
      model: _modelController.text.trim(),
      vin: _vinController.text.trim(),
      isInternalTruck: _isInternalTruck,
      transactionEmployeeId: signedUser?.employeeId ?? nullId,
      branchId: branchIdValue?.toString(),
      companyId: companyIdValue?.toString(),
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
          : await _repository.create(body);
      final ok = res['isSuccessful'] == true;
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(isEditMode
                ? 'fleet_updated_successfully'
                : 'fleet_created_successfully'),
            backgroundColor: kGreenColor,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(res['message'] ??
                (isEditMode
                    ? 'failed_to_update_fleet'
                    : 'failed_to_create_fleet')),
            backgroundColor: kRedColor,
          ),
        );
      }
    } catch (e) {
      await LogService().log('ERROR', 'Save fleet', stackTrace: e.toString());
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
    final title = isEditMode ? 'edit_fleet' : 'create_fleet';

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
                    controller: _nameController,
                    labelKey: 'fleet_name',
                    validatorKey: 'field_cant_be_empty',
                  ),
                  const SizedBox(height: 12),
                  _buildDriverDropdown(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildText(
                          controller: _typeController,
                          labelKey: 'fleet_type',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildText(
                          controller: _plateController,
                          labelKey: 'registration_plate',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildText(
                          controller: _makeController,
                          labelKey: 'make',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildText(
                          controller: _modelController,
                          labelKey: 'model',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildText(controller: _vinController, labelKey: 'vin'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildText(
                          controller: _colorController,
                          labelKey: 'color',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildText(
                          controller: _fabricationYearController,
                          labelKey: 'fabrication_year',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildText(
                          controller: _heightController,
                          labelKey: 'height',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildText(
                          controller: _lengthController,
                          labelKey: 'length',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildText(
                          controller: _widthController,
                          labelKey: 'width',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildText(
                          controller: _weightController,
                          labelKey: 'weight',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _capacityController,
                    labelKey: 'capacity',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _remarkController,
                    labelKey: 'remark',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                    title: const LocaleText('active'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: _isGps,
                    onChanged: (v) => setState(() => _isGps = v),
                    title: const LocaleText('gps'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: _isInternalTruck,
                    onChanged: (v) => setState(() => _isInternalTruck = v),
                    title: const LocaleText('internal_truck'),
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
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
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

