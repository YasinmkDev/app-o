import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/station_repository.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/widgets/reusable_input.dart';
import 'package:uuid/uuid.dart';

class AddOrEditStationPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? station;

  const AddOrEditStationPage({Key? key, this.station}) : super(key: key);

  @override
  ConsumerState<AddOrEditStationPage> createState() =>
      _AddOrEditStationPageState();
}

class _AddOrEditStationPageState extends ConsumerState<AddOrEditStationPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = StationRepository();
  bool _isLoading = false;

  // Controllers
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _keyController = TextEditingController();
  final _cashTrayCodeController = TextEditingController();
  final _idController = TextEditingController();
  final _mobileAppPosTypeController = TextEditingController();

  // Dropdown values
  String? _defaultZoneId;

  // Boolean values
  bool _closeApplicationOnClosingDay = false;

  bool get isEditMode => widget.station != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _populateFields();
    }
    _loadZonesIfNeeded();
  }

  /// Normalize global zones to maps with positionZoneId and positionZoneName
  /// so dropdown works whether API returns camelCase or snake_case.
  List<Map<String, dynamic>> _zoneItemsForDropdown() {
    final List<Map<String, dynamic>> out = [];
    for (final z in zones) {
      if (z is! Map) continue;
      final m = Map<String, dynamic>.from(z);
      final id = m['positionZoneId'] ?? m['zoneId'] ?? m['position_zone_id'];
      final name = m['positionZoneName'] ?? m['name'] ?? m['position_zone_name'];
      if (id == null) continue;
      out.add({
        'positionZoneId': id.toString(),
        'positionZoneName': name?.toString() ?? '',
      });
    }
    return out;
  }

  Future<void> _loadZonesIfNeeded() async {
    if (zones.isNotEmpty) return;
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    if (branchIdValue.isEmpty) return;
    try {
      final loaded = await getZones(branchIdValue) as dynamic;
      List<dynamic> list;
      if (loaded is List) {
        list = loaded;
      } else if (loaded is Map) {
        final data = loaded['data'];
        list = data is List ? data : <dynamic>[];
      } else {
        list = <dynamic>[];
      }
      if (mounted) {
        setState(() {
          zones.clear();
          zones.addAll(list);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText('error'),
            backgroundColor: kRedColor,
          ),
        );
      }
    }
  }

  void _populateFields() {
    final station = widget.station!;
    String _str(dynamic v) => v == null ? '' : v.toString();

    _nameController.text = _str(station['name']);
    _descriptionController.text = _str(station['description']);
    _keyController.text = _str(station['key']);
    _cashTrayCodeController.text =
        _str(station['cashTrayCode'] ?? station['cashTray_code']);
    _idController.text = _str(station['id']);
    if (_idController.text.isEmpty) _idController.text = '0';
    _mobileAppPosTypeController.text =
        _str(station['mobileAppPosType'] ?? station['mobile_app_pos_type']);
    if (_mobileAppPosTypeController.text.isEmpty) {
      _mobileAppPosTypeController.text = '0';
    }

    _defaultZoneId = station['defaultZoneId']?.toString() ??
        station['default_zone_id']?.toString();
    _closeApplicationOnClosingDay = station['closeApplicationOnClosingDay'] ==
            true ||
        station['close_application_on_closing_day'] == true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _keyController.dispose();
    _cashTrayCodeController.dispose();
    _idController.dispose();
    _mobileAppPosTypeController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildStationData() {
    final uuid = const Uuid();

    // Get branch ID from global vars
    String? branchIdValue;
    if (isEditMode && widget.station != null) {
      branchIdValue =
          widget.station!['branchId'] ?? widget.station!['branch_id'];
    }
    branchIdValue ??= signedBranch?['branchId'] ?? branchId;

    // Get cash tray ID from global vars
    String? cashTrayIdValue;
    if (isEditMode && widget.station != null) {
      cashTrayIdValue =
          widget.station!['cashTrayId'] ?? widget.station!['cash_tray_id'];
    }
    cashTrayIdValue ??= cashTrayId.isNotEmpty ? cashTrayId : null;

    // Get sell inventory ID from selectedInventory
    String? sellInventoryIdValue;
    if (isEditMode && widget.station != null) {
      sellInventoryIdValue = widget.station!['sellInventoryId'] ??
          widget.station!['sell_inventory_id'];
    }
    sellInventoryIdValue ??= selectedInventory?['inventoryListId'];

    return {
      'stationConfigId': isEditMode
          ? (widget.station!['stationConfigId'] ??
              uuid.v4())
          : uuid.v4(),
      'name': _nameController.text.trim(),
      'description': _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      'branchId': branchIdValue ?? '',
      'id': int.tryParse(_idController.text.trim()) ?? 0,
      'key': _keyController.text.trim().isEmpty
          ? null
          : _keyController.text.trim(),
      'cashTrayId': cashTrayIdValue ?? '00000000-0000-0000-0000-000000000000',
      'defaultZoneId': _defaultZoneId ?? '00000000-0000-0000-0000-000000000000',
      'sellInventoryId':
          sellInventoryIdValue ?? '00000000-0000-0000-0000-000000000000',
      'closeApplicationOnClosingDay': _closeApplicationOnClosingDay,
      'cashTrayCode': _cashTrayCodeController.text.trim().isEmpty
          ? null
          : _cashTrayCodeController.text.trim(),
      'mobileAppPosType':
          int.tryParse(_mobileAppPosTypeController.text.trim()) ?? 0,
      'employeeId': signedUser?.employeeId ?? nullId,
      'transactionEmployeeId': signedUser?.employeeId ?? nullId,
      'companyId': signedBranch?['companyId'] ?? nullId,
      'isActive': isEditMode
          ? (widget.station!['isActive'] ??
              widget.station!['is_active'] ??
              true)
          : true,
    };
  }

  Future<void> _saveStation() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate branch ID from global vars
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    if (branchIdValue == null || branchIdValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const LocaleText('please_select_a_branch'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final stationData = _buildStationData();
      Map<String, dynamic> result;

      if (isEditMode) {
        result = await _repository.updateStation(stationData);
      } else {
        result = await _repository.createStation(stationData);
      }

      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(isEditMode
                  ? 'station_updated_successfully'
                  : 'station_created_successfully'),
              backgroundColor: kGreenColor,
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(result['message'] ??
                  (isEditMode
                      ? 'failed_to_update_station'
                      : 'failed_to_create_station')),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService().log('ERROR', 'Save station', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error'),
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

  Widget _buildDropdownField({
    required String labelKey,
    required String? value,
    required List<Map<String, dynamic>> items,
    required String displayKey,
    required String valueKey,
    required Function(String?) onChanged,
    bool required = false,
  }) {
    // Filter and deduplicate items first
    final Map<String, String> uniqueItems = {};
    for (final item in items) {
      final itemValue = item[valueKey]?.toString();
      if (itemValue != null &&
          itemValue.isNotEmpty &&
          itemValue != '00000000-0000-0000-0000-000000000000') {
        final itemDisplay =
            item[displayKey]?.toString() ?? Locales.string(context, 'unknown');
        // Only add if not already present (deduplicate)
        if (!uniqueItems.containsKey(itemValue)) {
          uniqueItems[itemValue] = itemDisplay;
        }
      }
    }

    // Normalize value: treat empty UUID as null, and ensure value exists in uniqueItems
    String? normalizedValue;
    if (value != null &&
        value.isNotEmpty &&
        value != '00000000-0000-0000-0000-000000000000') {
      // Only set value if it exists in the filtered unique items
      if (uniqueItems.containsKey(value)) {
        normalizedValue = value;
      } else {
        // Value doesn't exist in filtered items, set to null
        normalizedValue = null;
      }
    } else {
      normalizedValue = null;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: normalizedValue,
        decoration: InputDecoration(
          labelText:
              '${Locales.string(context, labelKey)}${required ? ' *' : ''}',
          labelStyle: TextStyle(color: kTextColor),
          border: OutlineInputBorder(
            borderRadius: appButtonRadius,
          ),
          filled: true,
          fillColor: kWhiteColor.withValues(alpha: 0.06),
        ),
        items: [
          DropdownMenuItem<String>(
            value: null,
            child: Text(
                '${Locales.string(context, 'select')} ${Locales.string(context, labelKey)}'),
          ),
          ...uniqueItems.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text(entry.value),
            );
          }),
        ],
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildResponsiveRow({
    required double screenWidth,
    required List<Widget> children,
    bool fullWidth = false,
  }) {
    if (fullWidth || screenWidth < 600) {
      return Column(children: children);
    }

    int columns = screenWidth > 1200 ? 3 : 2;
    List<Widget> rows = [];
    for (int i = 0; i < children.length; i += columns) {
      List<Widget> rowChildren = [];
      for (int j = 0; j < columns && i + j < children.length; j++) {
        rowChildren.add(Expanded(child: children[i + j]));
        if (j < columns - 1 && i + j < children.length - 1) {
          rowChildren.add(const SizedBox(width: 16));
        }
      }
      rows.add(Row(children: rowChildren));
      if (i + columns < children.length) {
        rows.add(const SizedBox(height: 0));
      }
    }
    return Column(children: rows);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          isEditMode ? 'edit_station' : 'create_station',
          style: const TextStyle(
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
                  _buildResponsiveRow(
                    screenWidth: screenWidth,
                    children: [
                      ReusableInput(
                        controller: _nameController,
                        labelText: 'name',
                        borderRadius: appButtonRadiusValue,
                      ),
                      ReusableInput(
                        controller: _descriptionController,
                        labelText: 'description',
                        borderRadius: appButtonRadiusValue,
                      ),
                    ],
                  ),
                  _buildResponsiveRow(
                    screenWidth: screenWidth,
                    children: [
                      ReusableInput(
                        controller: _keyController,
                        labelText: 'key',
                        borderRadius: appButtonRadiusValue,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _buildSectionCard(
              titleKey: 'zone_and_location',
              child: _buildResponsiveRow(
                screenWidth: screenWidth,
                children: [
                  _buildDropdownField(
                    labelKey: 'default_zone',
                    value: _defaultZoneId,
                    items: _zoneItemsForDropdown(),
                    displayKey: 'positionZoneName',
                    valueKey: 'positionZoneId',
                    onChanged: (value) =>
                        setState(() => _defaultZoneId = value),
                  ),
                ],
              ),
            ),
            _buildSectionCard(
              titleKey: 'station_settings',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildResponsiveRow(
                    screenWidth: screenWidth,
                    children: [
                      ReusableInput(
                        controller: _cashTrayCodeController,
                        labelText: 'cash_tray_code',
                        keyboardType: TextInputType.text,
                        borderRadius: appButtonRadiusValue,
                      ),
                      ReusableInput(
                        controller: _mobileAppPosTypeController,
                        labelText: 'mobile_app_pos_type',
                        keyboardType: TextInputType.number,
                        borderRadius: appButtonRadiusValue,
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: SwitchListTile(
                      title: const LocaleText(
                          'close_application_on_closing_day'),
                      value: _closeApplicationOnClosingDay,
                      onChanged: (value) {
                        setState(() {
                          _closeApplicationOnClosingDay = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveStation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: appButtonRadius,
                  ),
                ),
                child: _isLoading
                    ? const CupertinoActivityIndicator(color: kWhiteColor)
                    : LocaleText(
                        isEditMode ? 'update' : 'create',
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
}
