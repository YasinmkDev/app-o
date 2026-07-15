import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/country.dart';
import 'package:resturantpos/repositories/branch_repository.dart';
import 'package:resturantpos/repositories/company_repository.dart';
import 'package:resturantpos/repositories/country_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/widgets/reusable_input.dart';
import 'package:uuid/uuid.dart';

class AddOrEditBranchPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? branch;

  const AddOrEditBranchPage({Key? key, this.branch}) : super(key: key);

  @override
  ConsumerState<AddOrEditBranchPage> createState() =>
      _AddOrEditBranchPageState();
}

class _AddOrEditBranchPageState extends ConsumerState<AddOrEditBranchPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = BranchRepository();
  bool _isLoading = false;

  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _bankAccountController = TextEditingController();
  final _abbreviationController = TextEditingController();
  final _applicationNumberController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _branchAdministratorController = TextEditingController();
  final _urlController = TextEditingController();
  final _countryCodeController = TextEditingController();

  // Image files
  File? _logoImage;
  File? _smallLogoImage;
  Uint8List? _logoBytes;
  Uint8List? _smallLogoBytes;

  // Dropdown values (UUIDs)
  String? _companyId;
  String? _employeeId;
  String? _parentBranchId;
  String? _regionId;
  String? _userAdministrator;
  String? _countryId;
  String? _moneyTypeId;
  String? _ecommerceInventoryId;
  String? _centerOfDistribution;

  List<Country> _countries = [];
  bool _loadingCountries = false;
  String? _countriesLoadError;

  List<Map<String, dynamic>> _companies = [];
  bool _loadingCompanies = false;
  String? _companiesLoadError;

  bool get isEditMode => widget.branch != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _populateFields();
    } else {
      // Set default companyId if available (confirmed against list after load)
      if (defaultCompany != null) {
        _companyId = defaultCompany!['companyId']?.toString();
      }
      // API requires employeeId for branch create.
      _employeeId = (signedUser?.employeeId ??
              signedBranch?['employeeId'] ??
              signedBranch?['transactionEmployeeId'])
          ?.toString();
      if (_employeeId == null || _employeeId!.isEmpty) {
        _employeeId = nullId;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCountries();
      _loadCompanies();
    });
  }

  Future<void> _loadCompanies() async {
    setState(() {
      _loadingCompanies = true;
      _companiesLoadError = null;
    });
    try {
      final raw = await ref.read(companiesRepositoryProvider).getAllCompanies();
      final list = <Map<String, dynamic>>[];
      if (raw is List) {
        for (final e in raw) {
          if (e is Map) {
            final m = Map<String, dynamic>.from(e);
            m['companyId'] ??= m['company_id'];
            m['companyName'] ??= m['company_name'] ?? m['name'];
            list.add(m);
          }
        }
      }
      _ensureCompanyInList(list, defaultCompany);
      if (isEditMode && widget.branch != null) {
        final bid = widget.branch!['companyId']?.toString();
        if (bid != null &&
            bid.isNotEmpty &&
            bid != '00000000-0000-0000-0000-000000000000') {
          final has = list.any((m) => _companyMapId(m) == bid);
          if (!has) {
            list.add({
              'companyId': bid,
              'companyName': widget.branch!['companyName'] ??
                  widget.branch!['name'] ??
                  bid,
            });
          }
        }
      }
      if (mounted) {
        setState(() {
          _companies = list;
          _loadingCompanies = false;
        });
      }
    } catch (e) {
      if (mounted) {
        final fallback = <Map<String, dynamic>>[];
        _ensureCompanyInList(fallback, defaultCompany);
        if (isEditMode && widget.branch != null) {
          final bid = widget.branch!['companyId']?.toString();
          if (bid != null &&
              bid.isNotEmpty &&
              bid != '00000000-0000-0000-0000-000000000000') {
            fallback.add({
              'companyId': bid,
              'companyName': widget.branch!['companyName'] ??
                  widget.branch!['name'] ??
                  bid,
            });
          }
        }
        setState(() {
          _loadingCompanies = false;
          _companiesLoadError = e.toString();
          _companies = fallback;
        });
      }
    }
  }

  /// If [company] is not already in [list] (by id), append it so the dropdown can show it.
  void _ensureCompanyInList(
    List<Map<String, dynamic>> list,
    dynamic company,
  ) {
    if (company is! Map) return;
    final m = Map<String, dynamic>.from(company);
    final id = _companyMapId(m);
    if (id.isEmpty || id == '00000000-0000-0000-0000-000000000000') return;
    final has = list.any((e) => _companyMapId(e) == id);
    if (!has) list.add(m);
  }

  String _companyMapId(Map<String, dynamic> m) =>
      (m['companyId'] ?? m['company_id'] ?? '').toString();

  Future<void> _loadCountries() async {
    setState(() {
      _loadingCountries = true;
      _countriesLoadError = null;
    });
    try {
      final raw = await ref.read(countryRepositoryProvider).getAllByBranch(branchId);
      final list = <Country>[];
      for (final e in raw) {
        if (e is Map) {
          list.add(Country.fromJson(Map<String, dynamic>.from(e)));
        }
      }
      list.sort((a, b) =>
          a.displayLabel.toLowerCase().compareTo(b.displayLabel.toLowerCase()));
      if (mounted) {
        setState(() {
          _countries = list;
          _loadingCountries = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingCountries = false;
          _countriesLoadError = e.toString();
        });
      }
    }
  }

  Country? _countryById(String? id) {
    if (id == null || id.isEmpty) return null;
    final needle = id.toLowerCase();
    for (final c in _countries) {
      if (c.countryId?.toLowerCase() == needle) return c;
    }
    return null;
  }

  Future<void> _openCountrySearchSheet() async {
    if (_countries.isEmpty && !_loadingCountries) {
      await _loadCountries();
    }
    if (!mounted) return;

    String query = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(appButtonRadiusValue)),
      ),
      builder: (ctx) {
        final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          expand: false,
          builder: (ctx, scrollController) {
            return StatefulBuilder(
              builder: (ctx, setModalState) {
                List<Country> filtered(String q) {
                  final l = q.trim().toLowerCase();
                  if (l.isEmpty) return _countries;
                  return _countries
                      .where((c) => c.searchHaystack.contains(l))
                      .toList();
                }

                final list = filtered(query);

                return Padding(
                  padding: EdgeInsets.only(bottom: bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 12, 8, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: LocaleText(
                                'country',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(ctx).textTheme.titleLarge?.color,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
                        child: TextField(
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText: Locales.string(context, 'search'),
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: appButtonRadius,
                            ),
                            filled: true,
                          ),
                          onChanged: (v) => setModalState(() => query = v),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        dense: true,
                        title: LocaleText('clear_selection',
                            style: TextStyle(color: Theme.of(ctx).colorScheme.primary)),
                        leading: const Icon(Icons.clear),
                        onTap: () {
                          setState(() {
                            _countryId = null;
                            _countryCodeController.clear();
                          });
                          Navigator.pop(ctx);
                        },
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: list.isEmpty
                            ? Center(
                                child: LocaleText(
                                  query.isEmpty ? 'empty' : 'no_item',
                                ),
                              )
                            : ListView.builder(
                                controller: scrollController,
                                itemCount: list.length,
                                itemBuilder: (c, i) {
                                  final country = list[i];
                                  final subtitle = [
                                    if (country.alfaCode != null &&
                                        country.alfaCode!.isNotEmpty)
                                      country.alfaCode,
                                    if (country.codeAsString.isNotEmpty)
                                      country.codeAsString,
                                  ].join(' · ');
                                  return ListTile(
                                    title: Text(country.displayLabel),
                                    subtitle: subtitle.isEmpty
                                        ? null
                                        : Text(subtitle),
                                    onTap: () {
                                      setState(() {
                                        _countryId = country.countryId;
                                        _countryCodeController.text =
                                            country.codeAsString;
                                      });
                                      Navigator.pop(ctx);
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildCountryPickerField() {
    final theme = Theme.of(context);
    final selected = _countryById(_countryId);
    final label = Locales.string(context, 'country');

    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: kTextColor),
          border: OutlineInputBorder(borderRadius: appButtonRadius),
          filled: true,
          fillColor: kWhiteColor.withValues(alpha: 0.06),
          suffixIcon: _loadingCountries
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : const Icon(Icons.arrow_drop_down),
        ),
        child: InkWell(
          onTap: _loadingCountries ? null : _openCountrySearchSheet,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selected?.displayLabel ??
                        Locales.string(context, 'select_country'),
                    style: TextStyle(
                      fontSize: 16,
                      color: selected != null
                          ? theme.textTheme.bodyLarge?.color
                          : theme.hintColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _populateFields() {
    final branch = widget.branch!;
    String _str(dynamic v) => v == null ? '' : v.toString();

    _nameController.text =
        _str(branch['name'] ?? branch['name']);
    _emailController.text =
        _str(branch['branchEmail'] ?? branch['email']);
    _phoneController.text =
        _str(branch['branchPhone'] ?? branch['phone']);
    _addressController.text = _str(branch['address']);
    _cityController.text = _str(branch['city']);
    _stateController.text = _str(branch['state']);
    _zipController.text = _str(branch['zip']);
    _bankNameController.text = _str(branch['bankName']);
    _bankAccountController.text = _str(branch['bankAccount']);
    _abbreviationController.text = _str(branch['abbreviation']);
    _applicationNumberController.text =
        _str(branch['applicationNumber']);
    _registrationNumberController.text =
        _str(branch['registrationNumber']);
    _branchAdministratorController.text =
        _str(branch['branchAdministrator']);
    _urlController.text = _str(branch['url']);

    _logoBytes = _decodeBase64ImageBytes(branch['logo']);
    _smallLogoBytes = _decodeBase64ImageBytes(branch['smallLogo']);

    _companyId = branch['companyId']?.toString();
    _employeeId = branch['employeeId']?.toString();
    _parentBranchId = branch['parentBranchId']?.toString();
    _regionId = branch['regionId']?.toString();
    _userAdministrator = branch['userAdministrator']?.toString();
    _countryId = branch['countryId']?.toString();
    _countryCodeController.text =
        _str(branch['countryCode'] ?? branch['country_code']);
    _moneyTypeId = branch['moneyTypeId']?.toString();
    _ecommerceInventoryId = branch['ecommerceInventoryId']?.toString();
    _centerOfDistribution = branch['centerOfDistribution']?.toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _bankNameController.dispose();
    _bankAccountController.dispose();
    _abbreviationController.dispose();
    _applicationNumberController.dispose();
    _registrationNumberController.dispose();
    _branchAdministratorController.dispose();
    _urlController.dispose();
    _countryCodeController.dispose();
    super.dispose();
  }

  Uint8List? _decodeBase64ImageBytes(dynamic raw) {
    if (raw == null) return null;
    final s = raw.toString().trim();
    if (s.isEmpty) return null;
    try {
      final cleaned = s.contains(',') ? s.split(',').last.trim() : s;
      if (cleaned.isEmpty) return null;
      return base64Decode(cleaned);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _buildBranchData() {
    final uuid = const Uuid();
    final now = DateTime.now().toUtc().toIso8601String();
    final employeeIdValue = (_employeeId != null &&
            _employeeId!.isNotEmpty &&
            _employeeId != nullId)
        ? _employeeId
        : (signedUser?.employeeId?.toString() ??
            signedBranch?['employeeId']?.toString() ??
            signedBranch?['transactionEmployeeId']?.toString() ??
            nullId);

    return {
      'branchId': isEditMode
          ? widget.branch!['branchId']
          : uuid.v4(), // Generate new UUID for create
      'companyId': _companyId ?? '',
      'employeeId': employeeIdValue,
      'parentBranchId': _parentBranchId,
      'regionId': _regionId,
      'userAdministrator': _userAdministrator,
      'countryId': _countryId,
      'countryCode': _countryCodeController.text.trim().isEmpty
          ? null
          : _countryCodeController.text.trim(),
      'moneyTypeId': _moneyTypeId,
      'ecommerceInventoryId': _ecommerceInventoryId,
      'centerOfDistribution': _centerOfDistribution,
      'registerDate':
          isEditMode ? (widget.branch!['registerDate'] ?? now) : now,
      'id': isEditMode ? (widget.branch!['id'] ?? 0) : 0,
      'name': _nameController.text.trim(),
      'bankName': _bankNameController.text.trim().isEmpty
          ? null
          : _bankNameController.text.trim(),
      'bankAccount': _bankAccountController.text.trim().isEmpty
          ? null
          : _bankAccountController.text.trim(),
      'abbreviation': _abbreviationController.text.trim().isEmpty
          ? null
          : _abbreviationController.text.trim(),
      'applicationNumber': _applicationNumberController.text.trim().isEmpty
          ? null
          : _applicationNumberController.text.trim(),
      'registrationNumber': _registrationNumberController.text.trim().isEmpty
          ? null
          : _registrationNumberController.text.trim(),
      'zip': _zipController.text.trim().isEmpty
          ? null
          : _zipController.text.trim(),
      'email': _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      'city': _cityController.text.trim().isEmpty
          ? null
          : _cityController.text.trim(),
      'address': _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      'state': _stateController.text.trim().isEmpty
          ? null
          : _stateController.text.trim(),
      'phone': _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      'branchAdministrator': _branchAdministratorController.text.trim().isEmpty
          ? null
          : _branchAdministratorController.text.trim(),
      'logo': _logoImage != null
          ? base64Encode(_logoImage!.readAsBytesSync())
          : (isEditMode ? widget.branch!['logo'] : null),
      'smallLogo': _smallLogoImage != null
          ? base64Encode(_smallLogoImage!.readAsBytesSync())
          : (isEditMode ? widget.branch!['smallLogo'] : null),
      'url': _urlController.text.trim().isEmpty
          ? null
          : _urlController.text.trim(),
      'isActive': isEditMode ? (widget.branch!['isActive'] ?? true) : true,
    };
  }

  Future<void> _saveBranch() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_companyId == null || _companyId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocaleText('please_select_a_company'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    final employeeIdValue = (_employeeId != null &&
            _employeeId!.isNotEmpty &&
            _employeeId != nullId)
        ? _employeeId
        : (signedUser?.employeeId?.toString() ??
            signedBranch?['employeeId']?.toString() ??
            signedBranch?['transactionEmployeeId']?.toString() ??
            nullId);
    if (employeeIdValue == nullId) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const LocaleText(
            'employee_id_required_for_creating_a_new_branch',
          ),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final branchData = _buildBranchData();
      Map<String, dynamic> result;

      if (isEditMode) {
        result = await _repository.updateBranch(branchData);
      } else {
        result = await _repository.createBranch(branchData);
      }

      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(isEditMode
                  ? 'branch_updated_successfully'
                  : 'branch_created_successfully'),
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
                      ? 'failed_to_update_branch'
                      : 'failed_to_create_branch')),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService().log('ERROR', 'Save branch', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText('error'),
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
    required String label,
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
          labelText: label + (required ? ' *' : ''),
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
            child: Text('${Locales.string(context, 'select')} $label'),
          ),
          ...uniqueItems.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text(entry.value),
            );
          }),
        ],
        onChanged: onChanged,
        validator: required
            ? (val) => val == null || val.isEmpty
                ? Locales.string(context, 'required_field')
                : null
            : null,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    bool required = false,
    int? maxLines,
    bool fullWidth = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: ReusableInput(
        controller: controller,
        labelText: label,
        keyboardType: keyboardType,
        maxLines: maxLines,
        borderRadius: appButtonRadiusValue,
        errorText: required ? Locales.string(context, 'required_field') : '',
      ),
    );
  }

  int _getColumnsCount(double width) {
    if (width < 600) {
      return 1; // Mobile: 1 column
    } else if (width < 1200) {
      return 2; // Tablet: 2 columns
    } else {
      return 3; // Desktop: 3 columns
    }
  }

  Widget _buildResponsiveRow({
    required List<Widget> children,
    required double screenWidth,
    bool fullWidth = false,
  }) {
    if (fullWidth) {
      return children[0];
    }

    final columns = _getColumnsCount(screenWidth);
    final spacing = 16.0;

    if (columns == 1 || children.length == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }

    // Calculate how many items per row based on available columns
    final itemsPerRow = columns > children.length ? children.length : columns;

    // Group children into rows
    List<Widget> rows = [];
    for (int i = 0; i < children.length; i += itemsPerRow) {
      final rowChildren = children.skip(i).take(itemsPerRow).toList();
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowChildren.asMap().entries.map((entry) {
            final index = entry.key;
            final child = entry.value;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index < rowChildren.length - 1 ? spacing : 0,
                ),
                child: child,
              ),
            );
          }).toList(),
        ),
      );
      if (i + itemsPerRow < children.length) {
        rows.add(SizedBox(height: spacing));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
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
          isEditMode ? 'edit_branch' : 'create_branch',
          style: TextStyle(
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            fontSize: 24,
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
          : LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;

                return Form(
                  key: _formKey,
                  child: ListView(
                    padding: EdgeInsets.all(20),
                    children: [
                      // Basic Information Section
                      _buildSectionCard(
                        titleKey: 'basic_information',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildResponsiveRow(
                              screenWidth: screenWidth,
                              children: [
                                _buildTextField(
                                  controller: _nameController,
                                  label: 'branch_name',
                                  required: true,
                                ),
                              ],
                            ),
                            _buildResponsiveRow(
                              screenWidth: screenWidth,
                              children: [
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (_companiesLoadError != null)
                                      Padding(
                                        padding:
                                            EdgeInsets.only(bottom: 8),
                                        child: Text(
                                          _companiesLoadError!,
                                          style: const TextStyle(
                                            color: kRedColor,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    if (_loadingCompanies &&
                                        _companies.isEmpty)
                                      const Padding(
                                        padding: EdgeInsets.only(bottom: 12),
                                        child: Center(
                                          child: SizedBox(
                                            height: 28,
                                            width: 28,
                                            child: CupertinoActivityIndicator(),
                                          ),
                                        ),
                                      ),
                                    _buildDropdownField(
                                      label:
                                          Locales.string(context, 'company'),
                                      value: _companyId,
                                      items: _companies,
                                      displayKey: 'companyName',
                                      valueKey: 'companyId',
                                      onChanged: (val) =>
                                          setState(() => _companyId = val),
                                      required: true,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Contact Information Section
                      _buildSectionCard(
                        titleKey: 'contact_information',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildResponsiveRow(
                              screenWidth: screenWidth,
                              children: [
                                _buildTextField(
                                  controller: _emailController,
                                  label: 'email',
                                  keyboardType: TextInputType.emailAddress,
                                ),
                                _buildTextField(
                                  controller: _phoneController,
                                  label: 'phone',
                                  keyboardType: TextInputType.phone,
                                ),
                              ],
                            ),
                            _buildResponsiveRow(
                              screenWidth: screenWidth,
                              fullWidth: true,
                              children: [
                                _buildTextField(
                                  controller: _addressController,
                                  label: 'address',
                                  maxLines: 2,
                                  fullWidth: true,
                                ),
                              ],
                            ),
                            _buildResponsiveRow(
                              screenWidth: screenWidth,
                              children: [
                                _buildTextField(
                                  controller: _cityController,
                                  label: 'city',
                                ),
                                _buildTextField(
                                  controller: _stateController,
                                  label: 'state',
                                ),
                                _buildTextField(
                                  controller: _zipController,
                                  label: 'zip_code',
                                ),
                              ],
                            ),
                            if (_countriesLoadError != null)
                              Padding(
                                padding: EdgeInsets.only(bottom: 8),
                                child: Text(
                                  _countriesLoadError!,
                                  style: const TextStyle(
                                    color: kRedColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            _buildResponsiveRow(
                              screenWidth: screenWidth,
                              children: [
                                _buildCountryPickerField(),
                                _buildTextField(
                                  controller: _countryCodeController,
                                  label: 'country_code',
                                  keyboardType: TextInputType.text,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Additional Information Section
                      _buildSectionCard(
                        titleKey: 'additional_information',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildResponsiveRow(
                              screenWidth: screenWidth,
                              children: [
                                _buildTextField(
                                  controller: _abbreviationController,
                                  label: 'abbreviation',
                                ),
                                _buildTextField(
                                  controller: _applicationNumberController,
                                  label: 'application_number',
                                ),
                                _buildTextField(
                                  controller: _registrationNumberController,
                                  label: 'registration_number',
                                ),
                              ],
                            ),
                            _buildResponsiveRow(
                              screenWidth: screenWidth,
                              children: [
                                _buildTextField(
                                  controller: _branchAdministratorController,
                                  label: 'branch_administrator',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Banking Information Section
                      _buildSectionCard(
                        titleKey: 'banking_information',
                        child: _buildResponsiveRow(
                          screenWidth: screenWidth,
                          children: [
                            _buildTextField(
                              controller: _bankNameController,
                              label: 'bank_name',
                            ),
                            _buildTextField(
                              controller: _bankAccountController,
                              label: 'bank_account',
                            ),
                          ],
                        ),
                      ),

                      // Media & Links Section
                      _buildSectionCard(
                        titleKey: 'media_and_links',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildResponsiveRow(
                              screenWidth: screenWidth,
                              children: [
                                _buildImagePicker(
                                  image: _logoImage,
                                  label: 'logo',
                                  onImageSelected: (file) {
                                    setState(() {
                                      _logoImage = file;
                                      _logoBytes = file == null
                                          ? _decodeBase64ImageBytes(
                                              widget.branch?['logo'],
                                            )
                                          : null;
                                    });
                                  },
                                  bytes: _logoBytes,
                                ),
                                _buildImagePicker(
                                  image: _smallLogoImage,
                                  label: 'small_logo',
                                  onImageSelected: (file) {
                                    setState(() {
                                      _smallLogoImage = file;
                                      _smallLogoBytes = file == null
                                          ? _decodeBase64ImageBytes(
                                              widget.branch?['smallLogo'],
                                            )
                                          : null;
                                    });
                                  },
                                  bytes: _smallLogoBytes,
                                ),
                              ],
                            ),
                            _buildResponsiveRow(
                              screenWidth: screenWidth,
                              children: [
                                _buildTextField(
                                  controller: _urlController,
                                  label: 'website_url',
                                  keyboardType: TextInputType.url,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveBranch,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: appButtonRadius,
                            ),
                          ),
                          child: _isLoading
                              ? const CupertinoActivityIndicator()
                              : LocaleText(
                                  isEditMode
                                      ? 'update_branch'
                                      : 'create_branch',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: kWhiteColor,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                );
              },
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

  Widget _buildImagePicker({
    required File? image,
    Uint8List? bytes,
    required String label,
    required Function(File?) onImageSelected,
  }) {
    final showBytes = image == null && bytes != null && bytes.isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LocaleText(
            label,
            style: TextStyle(
              fontSize: 14,
              color: kTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                elevation: 1,
                borderRadius: appButtonRadius,
                child: InkWell(
                  onTap: () => _showImagePickerOptions(onImageSelected),
                  child: Container(
                    width: double.infinity,
                    height: 150,
                    decoration: BoxDecoration(
                      borderRadius: appButtonRadius,
                      color: kGreyColor.withValues(alpha: 0.1),
                      border: Border.all(color: kBlackColor.withValues(alpha: 0.12)),
                      image: image == null
                          ? null
                          : DecorationImage(
                              image: FileImage(image),
                              fit: BoxFit.cover,
                            ),
                    ),
                    child: image == null && !showBytes
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  color: kGreyColor,
                                  size: 48,
                                ),
                                const SizedBox(height: 8),
                                LocaleText(
                                  'tap_to_add_image',
                                  style: TextStyle(
                                    color: kGreyColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : showBytes
                            ? ClipRRect(
                                borderRadius: appButtonRadius,
                                child: Image.memory(
                                  bytes,
                                  width: double.infinity,
                                  height: 150,
                                  fit: BoxFit.cover,
                                  gaplessPlayback: true,
                                  errorBuilder: (_, __, ___) => Center(
                                    child: Icon(
                                      Icons.broken_image_outlined,
                                      color: kGreyColor,
                                      size: 40,
                                    ),
                                  ),
                                ),
                              )
                            : null,
                  ),
                ),
              ),
              if (image != null || showBytes)
                Positioned(
                  right: -8,
                  top: -8,
                  child: Material(
                    elevation: 2,
                    shape: const CircleBorder(),
                    color: kTextColor,
                    child: IconButton(
                      iconSize: 20,
                      constraints:
                          const BoxConstraints.tightFor(width: 36, height: 36),
                      icon: const Icon(
                        CupertinoIcons.delete,
                        color: kPrimaryColor,
                      ),
                      onPressed: () {
                        setState(() {
                          onImageSelected(null);
                        });
                      },
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(
      ImageSource source, Function(File?) onImageSelected) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile =
        await picker.pickImage(imageQuality: 50, source: source);
    if (pickedFile != null) {
      onImageSelected(File(pickedFile.path));
    }
  }

  void _showImagePickerOptions(Function(File?) onImageSelected) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Material(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(appButtonRadiusValue)),
        child: CupertinoActionSheet(
          title: LocaleText(
            'select_from',
            style: const TextStyle(fontSize: 16),
          ),
          cancelButton: CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
            },
            isDestructiveAction: false,
            child: LocaleText('cancel'),
          ),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                _pickImage(ImageSource.camera, onImageSelected);
                Navigator.pop(context);
              },
              child: const LocaleText("camera"),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                _pickImage(ImageSource.gallery, onImageSelected);
                Navigator.pop(context);
              },
              child: const LocaleText("gallery"),
            ),
          ],
        ),
      ),
    );
  }
}
