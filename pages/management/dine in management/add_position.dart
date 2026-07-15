// A Riverpod-powered page to Add Position
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/repositories/tables_repository.dart';
import 'package:resturantpos/widgets/reusable_input.dart';
import 'package:uuid/uuid.dart';

import '../../../controllers/dinein providers/position_types_provider.dart';
import '../../../global/global_vars.dart';

// ------------------ PROVIDERS ------------------
final isAddingProvider = StateProvider<bool>((ref) => false);
final selectedPositionTypeProvider = StateProvider<String?>((ref) => null);
final selectedZoneProvider = StateProvider<String?>((ref) => null);
final isSmokingProvider = StateProvider<bool>((ref) => false);

// ------------------ PAGE ------------------
class AddPositionPage extends ConsumerStatefulWidget {
  const AddPositionPage({super.key, this.initialPosition});

  /// When set, form is prefilled (e.g. edit). [position_id] is reused on save.
  final Map? initialPosition;

  @override
  ConsumerState<AddPositionPage> createState() => _AddPositionPageState();
}

class _AddPositionPageState extends ConsumerState<AddPositionPage> {
  static const List<int> _positionColorPalette = [
    0xFF2196F3, 0xFF1976D2, 0xFF03A9F4,
    0xFF009688, 0xFF00897B,
    0xFF4CAF50, 0xFF43A047,
    0xFFFF9800, 0xFFF57C00,
    0xFFE53935, 0xFFF44336,
    0xFF9C27B0, 0xFF7B1FA2,
    0xFF3F51B5, 0xFF5C6BC0,
    0xFFFFC107, 0xFFFFB300,
    0xFF00BCD4, 0xFF26C6DA,
    0xFFE91E63, 0xFFEC407A,
    0xFF8BC34A, 0xFF7CB342,
    0xFFFF5722, 0xFF795548,
    0xFF607D8B, 0xFF78909C,
  ];

  final _formKey = GlobalKey<FormState>();
  final txtNumber = TextEditingController();
  final txtGuestNo = TextEditingController(text: '0');
  final txtRemarks = TextEditingController();
  final txtInactiveReasons = TextEditingController();
  final txtSortNumber = TextEditingController(text: '0');
  final txtX = TextEditingController(text: '0');
  final txtLocationX = TextEditingController(text: '0');
  final txtY = TextEditingController(text: '0');
  final txtLocationY = TextEditingController(text: '0');

  String? _persistedPositionId;
  bool get _isEditMode => widget.initialPosition != null;

  bool _isInactive = false;
  bool _isOnLayout = true;
  bool _isActive = true;
  int _selectedColor = 0xFF2196F3;
  final List<String> _allowedEmployeeIds = [];

  @override
  void initState() {
    super.initState();
    final init = widget.initialPosition;
    if (init != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _hydrateFromPosition(init);
      });
    }
  }

  bool _asBool(dynamic v, {bool defaultValue = false}) {
    if (v == null) return defaultValue;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().trim().toLowerCase();
    if (s.isEmpty) return defaultValue;
    return s == 'true' || s == '1' || s == 'yes';
  }

  void _hydrateFromPosition(Map init) {
    _persistedPositionId =
        (init['positionId'] ?? init['position_id'])?.toString();
    txtNumber.text = init['number']?.toString() ?? '';
    final g = int.tryParse(
            (init['guestNumber'] ?? init['guest_number'])?.toString() ?? '0') ??
        0;
    txtGuestNo.text = g.clamp(0, 9999).toString();
    txtRemarks.text = init['remarks']?.toString() ?? '';
    txtInactiveReasons.text =
        (init['inactiveReasons'] ?? init['inactive_reasons'])?.toString() ?? '';
    txtSortNumber.text =
        (init['sortNumber'] ?? init['sort_number'])?.toString() ?? '0';
    txtX.text = init['x']?.toString() ?? '0';
    txtLocationX.text = init['locationX']?.toString() ?? '0';
    txtY.text = init['y']?.toString() ?? '0';
    txtLocationY.text = init['locationY']?.toString() ?? '0';

    _isInactive =
        _asBool(init['isInactive'] ?? init['is_inactive'], defaultValue: false);
    _isOnLayout = _asBool(init['isOnlayout'] ?? init['is_onlayout'],
        defaultValue: true);
    _isActive =
        _asBool(init['isActive'] ?? init['is_active'], defaultValue: true);

    final rawColor = init['color'];
    if (rawColor is int && (rawColor & 0xFFFFFF) != 0) {
      _selectedColor = 0xFF000000 | (rawColor & 0xFFFFFF);
    } else if (rawColor is num && (rawColor.toInt() & 0xFFFFFF) != 0) {
      _selectedColor = 0xFF000000 | (rawColor.toInt() & 0xFFFFFF);
    }

    final ae =
        (init['allowedEmployees'] ?? init['allowed_employees'])?.toString() ??
            '';
    _allowedEmployeeIds
      ..clear()
      ..addAll(
        ae
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty && e != nullId),
      );

    final pt = init['positionType'];
    ref.read(selectedPositionTypeProvider.notifier).state =
        (init['positionTypeId'] ?? init['position_type_id'])?.toString() ??
        (pt is Map ? pt['position_type_id']?.toString() : null) ??
        (pt is Map ? pt['id']?.toString() : null);
    ref.read(selectedZoneProvider.notifier).state =
        (init['positionZoneId'] ?? init['position_zone_id'])?.toString();
    ref.read(isSmokingProvider.notifier).state =
        _asBool(init['isSmoking'] ?? init['is_smoking'], defaultValue: false);

    setState(() {});
  }

  @override
  void dispose() {
    txtNumber.dispose();
    txtGuestNo.dispose();
    txtRemarks.dispose();
    txtInactiveReasons.dispose();
    txtSortNumber.dispose();
    txtX.dispose();
    txtLocationX.dispose();
    txtY.dispose();
    txtLocationY.dispose();
    super.dispose();
  }

  String _employeeIdOf(Map e) =>
      (e['employeeId'] ?? e['employee_id'] ?? '').toString();

  String _employeeName(Map e) {
    final fn = (e['firstName'] ?? e['first_name'] ?? '').toString();
    final ln = (e['lastName'] ?? e['last_name'] ?? '').toString();
    final full = ('$fn $ln').trim();
    if (full.isNotEmpty) return full;
    return (e['name'] ?? e['employeeName'] ?? _employeeIdOf(e)).toString();
  }

  Map? _employeeMapById(String id) {
    for (final raw in employees) {
      if (raw is Map && _employeeIdOf(raw) == id) return raw;
    }
    return null;
  }

  void _adjustGuest(int delta) {
    final n = (int.tryParse(txtGuestNo.text) ?? 0) + delta;
    setState(() {
      txtGuestNo.text = n.clamp(0, 9999).toString();
    });
  }

  Map<String, dynamic> _buildPayload() {
    final allowedCsv = _allowedEmployeeIds.join(',');
    final id = _isEditMode
        ? (_persistedPositionId ??
            (widget.initialPosition?['positionId']?.toString()) ??
            (widget.initialPosition?['position_id']?.toString()))
        : null;
    return <String, dynamic>{
      "positionId": id ?? const Uuid().v4(),
      "employeeId": signedUser?.employeeId ?? nullId,
      "companyId": signedBranch?["companyId"] ?? nullId,
      "branchId": signedBranch?["branchId"] ?? nullId,
      "guestNumber": int.tryParse(txtGuestNo.text) ?? 0,
      "positionTypeId": ref.read(selectedPositionTypeProvider.notifier).state,
      "sortNumber": int.tryParse(txtSortNumber.text) ?? 0,
      "positionZoneId": ref.read(selectedZoneProvider.notifier).state,
      "isSmoking": ref.read(isSmokingProvider),
      "remarks": txtRemarks.text.trim(),
      "number": txtNumber.text.trim(),
      "isInactive": _isInactive,
      "inactiveReasons": txtInactiveReasons.text.trim(),
      "allowedEmployees": allowedCsv,
      "color": _selectedColor & 0xFFFFFF,
      "isOnlayout": _isOnLayout,
      "isActive": _isActive,
      "x": double.tryParse(txtX.text) ?? 0.0,
      "locationX": int.tryParse(txtLocationX.text) ?? 0,
      "y": double.tryParse(txtY.text) ?? 0.0,
      "locationY": int.tryParse(txtLocationY.text) ?? 0,
      "statusId": 0,
      "width": 0.0,
      "heigth": 0.0,
    };
  }

  Future<bool> savePosition() async {
    if (_isEditMode) {
      final pid = _persistedPositionId ??
          widget.initialPosition?['positionId']?.toString() ??
          widget.initialPosition?['position_id']?.toString();
      if (pid == null || pid.isEmpty || pid == nullId) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText('error'),
              backgroundColor: kRedColor,
            ),
          );
        }
        return false;
      }
    }

    ref.read(isAddingProvider.notifier).state = true;
    try {
      final body = _buildPayload();
      final result = _isEditMode
          ? await TablesRepository().editPosition(body)
          : await TablesRepository().addPosition(body);
      final ok = result is Map && (result['isSuccessful'] == true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(
              ok
                  ? (_isEditMode ? 'position_updated' : 'position_saved')
                  : (result['message']?.toString() ?? 'error'),
            ),
            backgroundColor: ok ? kGreenColor : kRedColor,
          ),
        );
      }

      if (!ok) return false;
      if (mounted) Navigator.pop(context, true);
      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: kRedColor,
          ),
        );
      }
      return false;
    } finally {
      if (mounted) ref.read(isAddingProvider.notifier).state = false;
    }
  }

  String? _normalizeDropdownValue(String? value, List<String> itemValues) {
    if (value == null || value.isEmpty) return null;
    return itemValues.contains(value) ? value : null;
  }

  Widget _buildGuestNumberField() {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Locales.string(context, 'guest_number'),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Material(
              color: cs.surfaceContainerHighest,
              borderRadius: appButtonRadius,
              child: InkWell(
                borderRadius: appButtonRadius,
                onTap: () => _adjustGuest(-1),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.remove, color: cs.onSurface),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: txtGuestNo,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  border: OutlineInputBorder(borderRadius: appButtonRadius),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: appButtonRadius,
                    borderSide: BorderSide(color: cs.outline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: appButtonRadius,
                    borderSide: BorderSide(color: cs.primary, width: 1.2),
                  ),
                  filled: true,
                  fillColor: cs.surfaceContainerHighest,
                ),
                onChanged: (v) {
                  final n = int.tryParse(v);
                  if (n != null && (n < 0 || n > 9999)) {
                    txtGuestNo.text = n.clamp(0, 9999).toString();
                    txtGuestNo.selection = TextSelection.fromPosition(
                      TextPosition(offset: txtGuestNo.text.length),
                    );
                  }
                },
                validator: (v) {
                  if (int.tryParse(v ?? '') == null) {
                    return Locales.string(context, 'please_enter_guest_number');
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 10),
            Material(
              color: cs.surfaceContainerHighest,
              borderRadius: appButtonRadius,
              child: InkWell(
                borderRadius: appButtonRadius,
                onTap: () => _adjustGuest(1),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.add, color: cs.onSurface),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildColorPicker() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Locales.string(context, 'position_color'),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: EdgeInsets.all(kPaddingMedium),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark
                ? kGreyColor.withValues(alpha: 0.85)
                : kGreyColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.dividerColor.withValues(alpha: 0.3),
            ),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _positionColorPalette.map((int colorValue) {
              final isSelected = _selectedColor == colorValue;
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = colorValue),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Color(colorValue),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(colorValue).withValues(alpha: 0.5),
                        blurRadius: isSelected ? 10 : 4,
                        spreadRadius: isSelected ? 2 : 0,
                      ),
                      BoxShadow(
                        color: kBlackColor.withValues(alpha: 0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    border: Border.all(
                      color: isSelected ? kWhiteColor : kTransparentColor,
                      width: 3,
                    ),
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check_rounded,
                          color: Color(colorValue).computeLuminance() > 0.5
                              ? kBlackColor.withValues(alpha: 0.87)
                              : kWhiteColor,
                          size: 26,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildAllowedEmployees() {
    final cs = Theme.of(context).colorScheme;
    final options = <Map>[];
    for (final raw in employees) {
      if (raw is! Map) continue;
      final id = _employeeIdOf(raw);
      if (id.isEmpty || id == nullId || _allowedEmployeeIds.contains(id)) {
        continue;
      }
      options.add(raw);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (employees.isEmpty)
          Text(
            Locales.string(context, 'no_employees_loaded'),
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
          )
        else ...[
          DropdownButtonFormField<String>(
            key: ValueKey(_allowedEmployeeIds.join(',')),
            value: null,
            decoration: InputDecoration(
              labelText: Locales.string(context, 'select_employee_to_add'),
              border: OutlineInputBorder(borderRadius: appButtonRadius),
              enabledBorder: OutlineInputBorder(
                borderRadius: appButtonRadius,
                borderSide: BorderSide(color: cs.outline),
              ),
            ),
            items: [
              DropdownMenuItem<String>(
                value: null,
                child: Text(Locales.string(context, 'select')),
              ),
              ...options.map(
                (e) => DropdownMenuItem<String>(
                  value: _employeeIdOf(e),
                  child: Text(_employeeName(e)),
                ),
              ),
            ],
            onChanged: (v) {
              if (v == null || v.isEmpty) return;
              setState(() {
                if (!_allowedEmployeeIds.contains(v)) {
                  _allowedEmployeeIds.add(v);
                }
              });
            },
          ),
        ],
        if (_allowedEmployeeIds.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allowedEmployeeIds.map((id) {
              final map = _employeeMapById(id);
              final label = map != null ? _employeeName(map) : id;
              return InputChip(
                label: Text(label, style: TextStyle(color: cs.onSurface)),
                deleteIconColor: cs.onSurfaceVariant,
                onDeleted: () {
                  setState(() => _allowedEmployeeIds.remove(id));
                },
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSmoking = ref.watch(isSmokingProvider);
    final selectedType = ref.watch(selectedPositionTypeProvider);
    final selectedZone = ref.watch(selectedZoneProvider);
    final positionTypesAsync = ref.watch(positionTypesProvider);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          _isEditMode ? 'edit_position' : 'add_position',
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
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            _buildSectionCard(
              titleKey: 'basic_information',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReusableInput(
                    controller: txtNumber,
                    labelText: 'number',
                    keyboardType: TextInputType.text,
                    borderRadius: appButtonRadiusValue,
                    errorText: Locales.string(context, 'please_enter_a_no'),
                  ),
                  const SizedBox(height: 16),
                  _buildGuestNumberField(),
                  const SizedBox(height: 16),
                  ReusableInput(
                    controller: txtRemarks,
                    labelText: 'position_remarks',
                    keyboardType: TextInputType.multiline,
                    borderRadius: appButtonRadiusValue,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  _buildSwitchRow(
                    value: isSmoking,
                    labelKey: 'smoking',
                    icon: Icons.smoking_rooms_rounded,
                    onChanged: (v) =>
                        ref.read(isSmokingProvider.notifier).state = v,
                  ),
                ],
              ),
            ),
            _buildSectionCard(
              titleKey: 'position_status',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSwitchRow(
                    value: _isOnLayout,
                    labelKey: 'on_layout',
                    icon: Icons.grid_on_rounded,
                    onChanged: (v) => setState(() => _isOnLayout = v),
                  ),
                  _buildSwitchRow(
                    value: _isActive,
                    labelKey: 'is_active',
                    icon: Icons.toggle_on_rounded,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                  _buildSwitchRow(
                    value: _isInactive,
                    labelKey: 'inactive',
                    icon: Icons.block_rounded,
                    onChanged: (v) => setState(() => _isInactive = v),
                  ),
                  if (_isInactive) ...[
                    const SizedBox(height: 12),
                    ReusableInput(
                      controller: txtInactiveReasons,
                      labelText: 'inactive_reasons',
                      keyboardType: TextInputType.multiline,
                      borderRadius: appButtonRadiusValue,
                      maxLines: 2,
                    ),
                  ],
                ],
              ),
            ),
            _buildSectionCard(
              titleKey: 'sort_and_coordinates',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReusableInput(
                    controller: txtSortNumber,
                    labelText: 'sort_number',
                    keyboardType: TextInputType.number,
                    borderRadius: appButtonRadiusValue,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ReusableInput(
                          controller: txtX,
                          labelText: 'x_label',
                          keyboardType: TextInputType.number,
                          borderRadius: appButtonRadiusValue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ReusableInput(
                          controller: txtLocationX,
                          labelText: 'location_x_label',
                          keyboardType: TextInputType.number,
                          borderRadius: appButtonRadiusValue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ReusableInput(
                          controller: txtY,
                          labelText: 'y_label',
                          keyboardType: TextInputType.number,
                          borderRadius: appButtonRadiusValue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ReusableInput(
                          controller: txtLocationY,
                          labelText: 'location_y_label',
                          keyboardType: TextInputType.number,
                          borderRadius: appButtonRadiusValue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _buildSectionCard(
              titleKey: 'allowed_employees_section',
              child: _buildAllowedEmployees(),
            ),
            _buildSectionCard(
              titleKey: 'position_color_section',
              child: _buildColorPicker(),
            ),
            _buildSectionCard(
              titleKey: 'position_type_and_zone',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  positionTypesAsync.when(
                    data: (types) {
                      final typeItems = types
                          .map<DropdownMenuItem<String>>((item) {
                            final id = item['id']?.toString() ??
                                item['position_type_id']?.toString() ??
                                '';
                            final name =
                                item['position_type']?.toString() ?? '';
                            return DropdownMenuItem<String>(
                              value: id,
                              child: Text(name),
                            );
                          })
                          .toList();
                      final typeValues = typeItems
                          .map((e) => e.value!)
                          .where((v) => v.isNotEmpty)
                          .toList();
                      final value =
                          _normalizeDropdownValue(selectedType, typeValues);

                      return Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: DropdownButtonFormField<String>(
                          value: value,
                          decoration: InputDecoration(
                            labelText:
                                Locales.string(context, 'position_type'),
                            labelStyle: TextStyle(color: kTextColor),
                            border: OutlineInputBorder(
                              borderRadius: appButtonRadius,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: appButtonRadius,
                              borderSide:
                                  BorderSide(color: kGreyColor.withValues(alpha: 0.4)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: appButtonRadius,
                              borderSide: const BorderSide(
                                  color: kPrimaryColor, width: 1.2),
                            ),
                            filled: true,
                            fillColor: kWhiteColor.withValues(alpha: 0.06),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 12),
                          ),
                          items: [
                            DropdownMenuItem<String>(
                              value: null,
                              child: Text(
                                  '${Locales.string(context, 'select')} ${Locales.string(context, 'position_type')}'),
                            ),
                            ...typeItems,
                          ],
                          onChanged: (v) {
                            ref
                                .read(selectedPositionTypeProvider.notifier)
                                .state = v;
                          },
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return Locales.string(
                                  context, 'please_select_position_type');
                            }
                            return null;
                          },
                        ),
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${Locales.string(context, 'error')}: $e',
                              style: const TextStyle(
                                  color: kRedColor, fontSize: 12),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              ref.read(positionTypesProvider.notifier).refresh();
                            },
                            icon: const Icon(Icons.refresh, size: 18),
                            label: LocaleText('retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (zones.isEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Text(
                        Locales.string(context, 'no_zones_available'),
                        style: TextStyle(
                          color: kGreyColor.withValues(alpha: 0.6),
                          fontSize: 14,
                        ),
                      ),
                    )
                  else
                    _buildZoneDropdown(selectedZone),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: ref.watch(isAddingProvider)
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate()) {
                          await savePosition();
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: appButtonRadius,
                  ),
                ),
                child: ref.watch(isAddingProvider)
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kWhiteColor,
                        ),
                      )
                    : LocaleText(
                        'save',
                        style: const TextStyle(
                          color: kWhiteColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required bool value,
    required String labelKey,
    required IconData icon,
    required ValueChanged<bool> onChanged,
  }) {
    return Material(
      color: kTransparentColor,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: appButtonRadius,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: kGreyColor.withValues(alpha: 0.3)),
            borderRadius: appButtonRadius,
          ),
          child: Row(
            children: [
              Icon(icon, size: 22, color: value ? kPrimaryColor : kGreyColor),
              const SizedBox(width: 12),
              Expanded(
                child: LocaleText(
                  labelKey,
                  style: TextStyle(
                    color: kTextColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeColor: kPrimaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String titleKey,
    required Widget child,
  }) {
    return Card(
      margin: EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: appButtonRadius),
      elevation: 1,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: LocaleText(
                titleKey,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryColor,
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildZoneDropdown(String? selectedZone) {
    final zoneItems = zones.map<DropdownMenuItem<String>>((item) {
      final id =
          (item['position_zone_id'] ?? item['positionZoneId'])?.toString() ??
              '';
      final name =
          (item['position_zone_name'] ?? item['positionZoneName'])?.toString() ??
              '';
      return DropdownMenuItem<String>(
        value: id,
        child: Text(name.isEmpty ? id : name),
      );
    }).where((e) => e.value != null && e.value!.isNotEmpty).toList();

    final zoneValues = zoneItems.map((e) => e.value!).toList();
    final value = _normalizeDropdownValue(selectedZone, zoneValues);

    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: Locales.string(context, 'select_zone'),
        labelStyle: TextStyle(color: kTextColor),
        border: OutlineInputBorder(borderRadius: appButtonRadius),
        enabledBorder: OutlineInputBorder(
          borderRadius: appButtonRadius,
          borderSide: BorderSide(color: kGreyColor.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: appButtonRadius,
          borderSide: const BorderSide(color: kPrimaryColor, width: 1.2),
        ),
        filled: true,
        fillColor: kWhiteColor.withValues(alpha: 0.06),
        contentPadding:
            EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      items: [
        DropdownMenuItem<String>(
          value: null,
          child: Text(Locales.string(context, 'select_zone')),
        ),
        ...zoneItems,
      ],
      onChanged: (v) {
        ref.read(selectedZoneProvider.notifier).state = v;
      },
      validator: (v) {
        if (v == null || v.isEmpty) {
          return Locales.string(context, 'please_select_a_zone');
        }
        return null;
      },
    );
  }
}
