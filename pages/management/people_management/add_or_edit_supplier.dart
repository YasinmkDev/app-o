import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_data.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/country.dart';
import 'package:resturantpos/models/department.dart';
import 'package:resturantpos/models/supplier.dart';
import 'package:resturantpos/repositories/country_repository.dart';
import 'package:resturantpos/repositories/department_repository.dart';
import 'package:resturantpos/repositories/supplier_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:uuid/uuid.dart';

class AddOrEditSupplierPage extends StatefulWidget {
  const AddOrEditSupplierPage({super.key, this.supplier});

  final Supplier? supplier;

  @override
  State<AddOrEditSupplierPage> createState() => _AddOrEditSupplierPageState();
}

class _AddOrEditSupplierPageState extends State<AddOrEditSupplierPage> {
  final _formKey = GlobalKey<FormState>();
  final SupplierRepository _repository = SupplierRepository();
  final DepartmentRepository _departmentRepository = DepartmentRepository();
  final CountryRepository _countryRepository = CountryRepository();

  final _titleController = TextEditingController();
  final _nameController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _contactHomephoneController = TextEditingController();
  final _contactOfficephoneController = TextEditingController();
  final _contactMobilephoneController = TextEditingController();
  final _contactFaxphoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _remarkController = TextEditingController();
  final _contactHoursController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _professionController = TextEditingController();
  final _websiteController = TextEditingController();
  final _emailController = TextEditingController();
  final _groupsController = TextEditingController();
  final _taxIdNumberController = TextEditingController();
  final _taxExemptNumberController = TextEditingController();
  final _fiscalIdController = TextEditingController();
  final _rateController = TextEditingController();
  final _stateAddressController = TextEditingController();
  final _cityAddressController = TextEditingController();
  final _postalCodeAddressController = TextEditingController();
  final _contactNOController = TextEditingController();
  final _contactBranchNOController = TextEditingController();
  final _photoController = TextEditingController();
  final _refBranchesController = TextEditingController();

  bool _isLoading = false;
  bool _loadingEdit = false;
  bool _loadingLookups = true;
  bool _isActive = true;
  bool _isPreferred = false;
  bool _isSupplier = true;
  bool _taxExtempt = false;

  String? _selectedEmployeeId;
  String? _selectedDepartmentId;
  String? _selectedCountryId;

  List<Department> _departments = [];
  List<Country> _countries = [];

  bool get isEditMode => widget.supplier != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _populateFrom(widget.supplier!);
      _refreshFromServer();
    } else {
      _contactNOController.text = '0';
      _contactBranchNOController.text = '0';
      _rateController.text = '0';
    }
    _loadLookups();
  }

  Future<void> _refreshFromServer() async {
    final id = widget.supplier?.contactId?.trim();
    if (id == null || id.isEmpty) return;
    if (!mounted) return;
    setState(() => _loadingEdit = true);
    try {
      final m = await _repository.getById(id);
      if (m != null && mounted) {
        _populateFrom(Supplier.fromMap(m));
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Load supplier by id', stackTrace: e.toString());
    } finally {
      if (mounted) setState(() => _loadingEdit = false);
    }
  }

  void _populateFrom(Supplier s) {
    _titleController.text = s.title ?? '';
    _nameController.text = s.name ?? '';
    _contactPersonController.text = s.contactPerson ?? '';
    _contactHomephoneController.text = s.contactHomephone ?? '';
    _contactOfficephoneController.text = s.contactOfficephone ?? '';
    _contactMobilephoneController.text = s.contactMobilephone ?? '';
    _contactFaxphoneController.text = s.contactFaxphone ?? '';
    _addressController.text = s.address ?? '';
    _remarkController.text = s.remark ?? '';
    _contactHoursController.text = s.contactHours ?? '';
    _descriptionController.text = s.description ?? '';
    _professionController.text = s.profession ?? '';
    _websiteController.text = s.website ?? '';
    _emailController.text = s.email ?? '';
    _groupsController.text = s.groups ?? '';
    _taxIdNumberController.text = s.taxIdNumber ?? '';
    _taxExemptNumberController.text = s.taxExemptNumber ?? '';
    _fiscalIdController.text = s.fiscalId ?? '';
    _rateController.text = (s.rate ?? 0).toString();
    _stateAddressController.text = s.stateAddress ?? '';
    _cityAddressController.text = s.cityAddress ?? '';
    _postalCodeAddressController.text = s.postalCodeAddress ?? '';
    _contactNOController.text = (s.contactNO ?? 0).toString();
    _contactBranchNOController.text = (s.contactBranchNO ?? 0).toString();
    _photoController.text = s.photo ?? '';
    _refBranchesController.text = s.refBranches ?? '';

    _isActive = s.isActive ?? true;
    _isPreferred = s.isPreferred ?? false;
    _isSupplier = s.isSupplier ?? true;
    _taxExtempt = s.taxExtempt ?? false;

    _selectedEmployeeId = _normalizeSelect(s.employeeId);
    _selectedDepartmentId = _normalizeSelect(s.departmentId);
    _selectedCountryId = _normalizeSelect(s.countryIdAddress);
  }

  String? _normalizeSelect(String? id) {
    final t = id?.trim() ?? '';
    if (t.isEmpty || t == nullId) return null;
    return t;
  }

  /// Human-readable branch name (never shows raw UUID when a label exists).
  String _branchDisplayLabel(BuildContext context) {
    final maps = <Map?>[
      signedBranch,
      Provider.of<GlobalData>(context, listen: false).branch,
    ];
    for (final m in maps) {
      if (m == null || m.isEmpty) continue;
      final n = (m['branchName'] ?? m['name'] ?? m['branch_name'] ?? '')
          .toString()
          .trim();
      if (n.isNotEmpty) return n;
    }
    return '-';
  }

  String _companyDisplayLabel() {
    final m = defaultCompany;
    if (m != null && m.isNotEmpty) {
      final n = (m['companyName'] ?? m['name'] ?? m['company_name'] ?? '')
          .toString()
          .trim();
      if (n.isNotEmpty) return n;
    }
    return '-';
  }

  Future<void> _loadLookups() async {
    if (!mounted) return;
    setState(() => _loadingLookups = true);
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    final b = branchIdValue?.toString() ?? '';
    try {
      final deptList = b.isNotEmpty
          ? await _departmentRepository.getAllByBranch(branchIdValue: b)
          : <dynamic>[];
      final countryList = b.isNotEmpty
          ? await _countryRepository.getAllByBranch(b)
          : <dynamic>[];

      final depts = <Department>[];
      for (final e in deptList) {
        if (e is Map) {
          depts.add(Department.fromMap(Map<String, dynamic>.from(e)));
        }
      }
      final countries = <Country>[];
      for (final e in countryList) {
        if (e is Map) {
          countries.add(Country.fromJson(Map<String, dynamic>.from(e)));
        }
      }
      if (!mounted) return;
      setState(() {
        _departments = depts;
        _countries = countries;
      });
    } catch (e) {
      await LogService()
          .log('ERROR', 'Load supplier lookups', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${Locales.string(context, 'error')}: $e'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingLookups = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _nameController.dispose();
    _contactPersonController.dispose();
    _contactHomephoneController.dispose();
    _contactOfficephoneController.dispose();
    _contactMobilephoneController.dispose();
    _contactFaxphoneController.dispose();
    _addressController.dispose();
    _remarkController.dispose();
    _contactHoursController.dispose();
    _descriptionController.dispose();
    _professionController.dispose();
    _websiteController.dispose();
    _emailController.dispose();
    _groupsController.dispose();
    _taxIdNumberController.dispose();
    _taxExemptNumberController.dispose();
    _fiscalIdController.dispose();
    _rateController.dispose();
    _stateAddressController.dispose();
    _cityAddressController.dispose();
    _postalCodeAddressController.dispose();
    _contactNOController.dispose();
    _contactBranchNOController.dispose();
    _photoController.dispose();
    _refBranchesController.dispose();
    super.dispose();
  }

  int _intFrom(TextEditingController c) {
    final t = c.text.trim();
    if (t.isEmpty) return 0;
    return int.tryParse(t) ?? 0;
  }

  num _numFrom(TextEditingController c) {
    final t = c.text.trim();
    if (t.isEmpty) return 0;
    return num.tryParse(t) ?? 0;
  }

  String _guidOrNullId(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return nullId;
    return t;
  }

  Supplier _buildModel() {
    final uuid = const Uuid();
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    final companyIdValue =
        signedBranch?['companyId'] ?? defaultCompany?['companyId'] ?? nullId;

    return Supplier(
      contactId: isEditMode
          ? widget.supplier!.contactId
          : uuid.v4(),
      employeeId: _guidOrNullId(_selectedEmployeeId),
      companyId: companyIdValue?.toString(),
      branchId: branchIdValue?.toString(),
      contactNO: _intFrom(_contactNOController),
      contactBranchNO: _intFrom(_contactBranchNOController),
      title: _titleController.text.trim(),
      name: _nameController.text.trim(),
      contactPerson: _contactPersonController.text.trim(),
      contactHomephone: _contactHomephoneController.text.trim(),
      contactOfficephone: _contactOfficephoneController.text.trim(),
      contactMobilephone: _contactMobilephoneController.text.trim(),
      contactFaxphone: _contactFaxphoneController.text.trim(),
      address: _addressController.text.trim(),
      remark: _remarkController.text.trim(),
      contactHours: _contactHoursController.text.trim(),
      description: _descriptionController.text.trim(),
      profession: _professionController.text.trim(),
      website: _websiteController.text.trim(),
      email: _emailController.text.trim(),
      groups: _groupsController.text.trim(),
      taxIdNumber: _taxIdNumberController.text.trim(),
      taxExemptNumber: _taxExemptNumberController.text.trim(),
      isActive: _isActive,
      isPreferred: _isPreferred,
      isSupplier: _isSupplier,
      departmentId: _guidOrNullId(_selectedDepartmentId),
      fiscalId: _fiscalIdController.text.trim(),
      rate: _numFrom(_rateController),
      stateAddress: _stateAddressController.text.trim(),
      cityAddress: _cityAddressController.text.trim(),
      countryIdAddress: _guidOrNullId(_selectedCountryId),
      postalCodeAddress: _postalCodeAddressController.text.trim(),
      taxExtempt: _taxExtempt,
      photo: _photoController.text.trim(),
      refBranches: _refBranchesController.text.trim(),
    );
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
      final body = _buildModel().toApiMap();
      final res = isEditMode
          ? await _repository.update(body)
          : await _repository.create(body);
      final ok = res['isSuccessful'] == true;
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(isEditMode
                ? 'supplier_updated_successfully'
                : 'supplier_created_successfully'),
            backgroundColor: kGreenColor,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(res['message'] ??
                (isEditMode
                    ? 'failed_to_update_supplier'
                    : 'failed_to_create_supplier')),
            backgroundColor: kRedColor,
          ),
        );
      }
    } catch (e) {
      await LogService().log('ERROR', 'Save supplier', stackTrace: e.toString());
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

  Widget _sectionTitle(String key) {
    return Padding(
      padding: EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        Locales.string(context, key),
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 15,
          color: kPrimaryColor,
        ),
      ),
    );
  }

  Widget _employeeDropdown() {
    final seen = <String>{};
    final empItems = <DropdownMenuItem<String>>[];
    for (final raw in employees) {
      if (raw is! Map) continue;
      final e = Map<String, dynamic>.from(raw);
      final id = e['employeeId']?.toString() ?? '';
      if (id.isEmpty || !seen.add(id)) continue;
      final fn = e['firstName'] ?? e['firstname'] ?? '';
      final sn = e['surName'] ?? e['surname'] ?? '';
      final label = ('$fn $sn').trim();
      empItems.add(
        DropdownMenuItem<String>(
          value: id,
          child: Text(label.isEmpty ? id : label),
        ),
      );
    }

    final items = <DropdownMenuItem<String>>[
      DropdownMenuItem<String>(
        value: '',
        child: Text(
          '${Locales.string(context, 'select')} ${Locales.string(context, 'employee')}',
        ),
      ),
      ...empItems,
    ];

    final normalized = (_selectedEmployeeId ?? '').trim();

    return InputDecorator(
      decoration: InputDecoration(
        labelText: Locales.string(context, 'employee'),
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
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: normalized.isEmpty ||
                  !items.any((it) => it.value == normalized)
              ? ''
              : normalized,
          isExpanded: true,
          items: items,
          onChanged: (v) => setState(() {
            _selectedEmployeeId = (v == null || v.isEmpty) ? null : v;
          }),
        ),
      ),
    );
  }

  Widget _departmentDropdown() {
    final theme = Theme.of(context);
    final items = <DropdownMenuItem<String>>[
      DropdownMenuItem<String>(
        value: '',
        child: Text(
          '${Locales.string(context, 'select')} ${Locales.string(context, 'department')}',
        ),
      ),
      ..._departments.map((d) {
        final id = d.departmentId ?? '';
        final n = (d.name ?? '').trim();
        return DropdownMenuItem<String>(
          value: id,
          child: Text(n.isEmpty ? id : n),
        );
      }),
    ];

    final normalized = (_selectedDepartmentId ?? '').trim();
    final validValue = normalized.isEmpty ||
            !items.any((it) => it.value == normalized)
        ? ''
        : normalized;

    return InputDecorator(
      decoration: InputDecoration(
        labelText: Locales.string(context, 'department'),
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
      child: _loadingLookups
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
                value: validValue,
                isExpanded: true,
                items: items,
                onChanged: (v) => setState(() {
                  _selectedDepartmentId = (v == null || v.isEmpty) ? null : v;
                }),
              ),
            ),
    );
  }

  Widget _countryDropdown() {
    final theme = Theme.of(context);
    final items = <DropdownMenuItem<String>>[
      DropdownMenuItem<String>(
        value: '',
        child: Text(
          '${Locales.string(context, 'select')} ${Locales.string(context, 'country')}',
        ),
      ),
      ..._countries.map((c) {
        final id = c.countryId ?? '';
        return DropdownMenuItem<String>(
          value: id,
          child: Text(c.displayLabel.isEmpty ? id : c.displayLabel),
        );
      }),
    ];

    final normalized = (_selectedCountryId ?? '').trim();
    final validValue = normalized.isEmpty ||
            !items.any((it) => it.value == normalized)
        ? ''
        : normalized;

    return InputDecorator(
      decoration: InputDecoration(
        labelText: Locales.string(context, 'country_address'),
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
      child: _loadingLookups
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
                value: validValue,
                isExpanded: true,
                items: items,
                onChanged: (v) => setState(() {
                  _selectedCountryId = (v == null || v.isEmpty) ? null : v;
                }),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final title = isEditMode ? 'edit_supplier' : 'create_supplier';

    final branchDisplay = _branchDisplayLabel(context);
    final companyDisplay = _companyDisplayLabel();

    if (_loadingEdit) {
      return Scaffold(
        appBar: AppBar(
          elevation: 0,
          title: LocaleText(title),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: CupertinoActivityIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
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
                  Text(
                    '${Locales.string(context, 'branch')}: $branchDisplay',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    '${Locales.string(context, 'company')}: $companyDisplay',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  _sectionTitle('supplier_basic_section'),
                  _buildText(
                    controller: _nameController,
                    labelKey: 'supplier_name',
                    validatorKey: 'field_cant_be_empty',
                  ),
                  const SizedBox(height: 12),
                  _buildText(controller: _titleController, labelKey: 'title'),
                  const SizedBox(height: 12),
                  _employeeDropdown(),
                  const SizedBox(height: 12),
                  _departmentDropdown(),
                  const SizedBox(height: 16),
                  _sectionTitle('supplier_contact_section'),
                  _buildText(
                    controller: _contactPersonController,
                    labelKey: 'contact_person',
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _emailController,
                    labelKey: 'email',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _contactHomephoneController,
                    labelKey: 'contact_home_phone',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _contactOfficephoneController,
                    labelKey: 'office_phone',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _contactMobilephoneController,
                    labelKey: 'mobile_phone',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _contactFaxphoneController,
                    labelKey: 'fax',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _websiteController,
                    labelKey: 'website',
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _contactHoursController,
                    labelKey: 'contact_hours',
                  ),
                  const SizedBox(height: 16),
                  _sectionTitle('supplier_address_section'),
                  _buildText(
                    controller: _addressController,
                    labelKey: 'address',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildText(
                          controller: _cityAddressController,
                          labelKey: 'city',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildText(
                          controller: _stateAddressController,
                          labelKey: 'state',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _countryDropdown(),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _postalCodeAddressController,
                    labelKey: 'postal_code',
                  ),
                  const SizedBox(height: 16),
                  _sectionTitle('supplier_tax_section'),
                  _buildText(
                    controller: _taxIdNumberController,
                    labelKey: 'tax_id_number',
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _taxExemptNumberController,
                    labelKey: 'tax_exempt_number',
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _fiscalIdController,
                    labelKey: 'fiscal_id',
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _rateController,
                    labelKey: 'rate',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: _taxExtempt,
                    onChanged: (v) => setState(() => _taxExtempt = v),
                    title: const LocaleText('tax_extempt'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 12),
                  _buildText(controller: _groupsController, labelKey: 'groups'),
                  const SizedBox(height: 16),
                  _sectionTitle('supplier_other_section'),
                  _buildText(
                    controller: _professionController,
                    labelKey: 'profession',
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _descriptionController,
                    labelKey: 'description',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _remarkController,
                    labelKey: 'remark',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildText(
                          controller: _contactNOController,
                          labelKey: 'contact_no',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildText(
                          controller: _contactBranchNOController,
                          labelKey: 'contact_branch_no',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildText(controller: _photoController, labelKey: 'photo'),
                  const SizedBox(height: 12),
                  _buildText(
                    controller: _refBranchesController,
                    labelKey: 'ref_branches',
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                    title: const LocaleText('active'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: _isPreferred,
                    onChanged: (v) => setState(() => _isPreferred = v),
                    title: const LocaleText('is_preferred'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: _isSupplier,
                    onChanged: (v) => setState(() => _isSupplier = v),
                    title: const LocaleText('is_supplier'),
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
}
