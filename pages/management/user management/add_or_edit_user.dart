import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;
import 'package:resturantpos/controllers/users and employees/users_controller.dart';
import 'package:resturantpos/global/global_data.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/driver.dart';
import 'package:resturantpos/repositories/driver_repository.dart';
import 'package:resturantpos/repositories/role_repository.dart';
import 'package:uuid/uuid.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../models/user.dart';
import '../../../widgets/reusable_input.dart';

/// Treats empty / null GUID as null; lowercases so dropdown values match lists.
String? _normDropId(String? raw) {
  if (raw == null) return null;
  final t = raw.trim();
  if (t.isEmpty || t == nullId) return null;
  return t.toLowerCase();
}

String _shortGuidForLabel(String id) {
  final t = id.trim();
  if (t.length <= 13) return t;
  return '${t.substring(0, 8)}…';
}

class AddOrEditUser extends ConsumerStatefulWidget {
  final User? user; // For update functionality

  const AddOrEditUser({Key? key, this.user}) : super(key: key);

  @override
  ConsumerState<AddOrEditUser> createState() => _AddUserState();
}

enum IsAdministration { No, Yes }

class _AddUserState extends ConsumerState<AddOrEditUser> {
  late TextEditingController txtUserName = TextEditingController();
  late TextEditingController txtPosPassword = TextEditingController();
  late TextEditingController txtPassword = TextEditingController();

  final formKey = GlobalKey<FormState>();
  IsAdministration isAdministrator = IsAdministration.No;
  String selectedDropDownItem = "";
  final txtBirthDay = TextEditingController();

  // New fields
  String? selectedEmployeeId;
  String? selectedRoleId;
  String? selectedLanguageId;
  String? selectedDriverId;
  int? selectedUserType;
  bool showGridMenu = false;
  bool cashTrayUser = false;
  bool posAdministrator = false;
  bool inventoryManager = false;
  bool backOfficeWebUser = false;

  List<dynamic> roles = [];
  bool isLoadingRoles = false;

  List<Driver> drivers = [];
  bool isLoadingDrivers = false;

  bool get isUpdateMode => widget.user != null;

  @override
  void initState() {
    super.initState();
    _loadRoles();
    _loadDrivers();
    if (isUpdateMode) {
      _populateFieldsForUpdate();
    }
  }

  Future<void> _loadRoles() async {
    setState(() => isLoadingRoles = true);
    try {
      final rolesRepo = RolesRepository();
      roles = await rolesRepo.getAllRolesByBranch();
    } catch (e) {
      debugPrint('Error loading roles: $e');
      roles = [];
    } finally {
      setState(() => isLoadingRoles = false);
    }
  }

  void _populateFieldsForUpdate() {
    final user = widget.user!;
    txtUserName.text = user.username ?? '';
    txtPosPassword.text = user.posPassword ?? '';
    txtPassword.text = user.password ?? '';
    isAdministrator = user.isAdministrator == true
        ? IsAdministration.Yes
        : IsAdministration.No;

    final empRaw =
        user.employeeId == nullId ? null : user.employeeId?.toString();
    selectedEmployeeId = _normDropId(empRaw);
    selectedRoleId = _normDropId(user.roleId);
    selectedLanguageId = _normDropId(user.languageId);
    selectedDriverId = _normDropId(user.driverId);
    selectedUserType = user.userType ?? 0;

    showGridMenu = user.showGridMenu ?? false;
    inventoryManager = user.inventoryManager ?? false;
    cashTrayUser = user.cashTrayUser ?? false;
    backOfficeWebUser = user.backOfficeWebUser ?? false;
    posAdministrator = user.posAdministrator ?? false;
  }

  Future<void> _loadDrivers() async {
    if (!mounted) return;
    setState(() => isLoadingDrivers = true);
    try {
      final repo = DriverRepository();
      final list = await repo.getAllByBranch();
      final mapped = <Driver>[];
      for (final e in list) {
        if (e is Map) mapped.add(Driver.fromMap(Map<String, dynamic>.from(e)));
      }
      if (!mounted) return;
      setState(() => drivers = mapped);
    } catch (e) {
      debugPrint('Error loading drivers: $e');
      if (mounted) setState(() => drivers = []);
    } finally {
      if (mounted) setState(() => isLoadingDrivers = false);
    }
  }

  String _employeeOrphanLabel(String id) {
    final nid = id.toLowerCase();
    for (final emp in employees) {
      final eid = emp['employeeId']?.toString().trim().toLowerCase();
      if (eid == nid) {
        final name =
            '${emp['firstName'] ?? ''} ${emp['lastName'] ?? emp['surname'] ?? ''}'
                .trim();
        return name.isEmpty ? _shortGuidForLabel(id) : name;
      }
    }
    return '${Locales.string(context, 'unknown')} (${_shortGuidForLabel(id)})';
  }

  String _languageOrphanLabel(String id) {
    final nid = id.toLowerCase();
    for (final lang in languages) {
      final lid = lang.languageId?.trim().toLowerCase();
      if (lid == nid) {
        return lang.languageName ?? _shortGuidForLabel(id);
      }
    }
    return '${Locales.string(context, 'unknown')} (${_shortGuidForLabel(id)})';
  }

  Widget build(BuildContext context) {
    final usersNotifier = ref.read(usersProvider.notifier);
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
          isUpdateMode ? 'edit_user' : 'new_user',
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
        key: formKey,
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            _buildSectionCard(
              titleKey: 'basic_information',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ReusableInput(
                          controller: txtUserName,
                          labelText: 'username',
                          errorText: Locales.string(context, 'name_cant_be_empty'),
                          keyboardType: TextInputType.text,
                          borderRadius: appButtonRadiusValue,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ReusableInput(
                          controller: txtPassword,
                          labelText: 'password',
                          errorText: Locales.string(context, 'field_cant_be_empty'),
                          keyboardType: TextInputType.text,
                          eyeVisible: true,
                          borderRadius: appButtonRadiusValue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ReusableInput(
                    controller: txtPosPassword,
                    labelText: 'pos_password',
                    errorText: Locales.string(context, 'field_cant_be_empty'),
                    keyboardType: TextInputType.text,
                    eyeVisible: true,
                    borderRadius: appButtonRadiusValue,
                  ),
                ],
              ),
            ),
            _buildSectionCard(
              titleKey: 'assignments',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildDropdownField(
                    label: 'employee',
                    value: selectedEmployeeId,
                    items: [
                      for (final emp in employees)
                        if (_normDropId(emp['employeeId']?.toString()) != null)
                          DropdownMenuItem<String>(
                            value: _normDropId(emp['employeeId']?.toString()),
                            child: Text(() {
                              final firstName =
                                  emp['firstName']?.toString() ?? '';
                              final lastName = emp['lastName']?.toString() ??
                                  emp['surname']?.toString() ??
                                  '';
                              final name = '$firstName $lastName'.trim();
                              final id =
                                  _normDropId(emp['employeeId']?.toString())!;
                              return name.isEmpty ? id : name;
                            }()),
                          ),
                    ],
                    orphanItemLabel: selectedEmployeeId != null
                        ? _employeeOrphanLabel(selectedEmployeeId!)
                        : null,
                    onChanged: (value) =>
                        setState(() => selectedEmployeeId = value),
                  ),
                  _buildDropdownField(
                    label: 'role',
                    value: selectedRoleId,
                    items: isLoadingRoles
                        ? [
                            DropdownMenuItem<String>(
                              value: null,
                              child: LocaleText('loading'),
                            )
                          ]
                        : [
                            for (final role in roles)
                              if (_normDropId(
                                      (role['id'] ?? role['roleId'])
                                          ?.toString()) !=
                                  null)
                                DropdownMenuItem<String>(
                                  value: _normDropId(
                                    (role['id'] ?? role['roleId'])
                                        ?.toString(),
                                  ),
                                  child: Text(
                                    role['roleName']?.toString() ??
                                        Locales.string(
                                            context, 'unknown_role'),
                                  ),
                                ),
                          ],
                    orphanItemLabel: !isLoadingRoles &&
                            selectedRoleId != null
                        ? Locales.string(context, 'unknown_role')
                        : null,
                    onChanged: isLoadingRoles
                        ? (_) {}
                        : (String? value) {
                            setState(() => selectedRoleId = value);
                          },
                  ),
                  _buildDropdownField(
                    label: 'language',
                    value: selectedLanguageId,
                    items: [
                      for (final lang in languages)
                        if (_normDropId(lang.languageId) != null)
                          DropdownMenuItem<String>(
                            value: _normDropId(lang.languageId),
                            child: Text(
                              lang.languageName ??
                                  Locales.string(context, 'unknown'),
                            ),
                          ),
                    ],
                    selectHintKey: 'select_language',
                    orphanItemLabel: selectedLanguageId != null
                        ? _languageOrphanLabel(selectedLanguageId!)
                        : null,
                    onChanged: (value) =>
                        setState(() => selectedLanguageId = value),
                  ),
                  _buildDropdownField(
                    label: 'driver',
                    value: selectedDriverId,
                    items: isLoadingDrivers
                        ? [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: LocaleText('loading'),
                            )
                          ]
                        : [
                            for (final d in drivers)
                              if (_normDropId(d.driverId?.toString()) != null)
                                DropdownMenuItem<String>(
                                  value: _normDropId(d.driverId?.toString()),
                                  child: Text(() {
                                    final name =
                                        '${d.firstname ?? ''} ${d.surname ?? ''}'
                                            .trim();
                                    final id =
                                        _normDropId(d.driverId?.toString())!;
                                    return name.isEmpty ? id : name;
                                  }()),
                                ),
                          ],
                    selectHintKey: 'select',
                    orphanItemLabel: !isLoadingDrivers &&
                            selectedDriverId != null
                        ? '${Locales.string(context, 'unknown')} (${_shortGuidForLabel(selectedDriverId!)})'
                        : null,
                    onChanged: isLoadingDrivers
                        ? (_) {}
                        : (value) => setState(() => selectedDriverId = value),
                  ),
                  _buildDropdownField(
                    label: 'user_type',
                    value: selectedUserType?.toString(),
                    items: [
                      DropdownMenuItem<String>(
                        value: '0',
                        child: LocaleText('pos_and_backoffice'),
                      ),
                      DropdownMenuItem<String>(
                        value: '1',
                        child: LocaleText('pos_user_only'),
                      ),
                      DropdownMenuItem<String>(
                        value: '2',
                        child: LocaleText('backoffice_user_only'),
                      ),
                    ],
                    onChanged: (value) => setState(() => selectedUserType =
                        value != null ? int.tryParse(value) : null),
                  ),
                ],
              ),
            ),
            _buildSectionCard(
              titleKey: 'permissions',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSwitchField(
                    label: 'show_grid_menu',
                    value: showGridMenu,
                    onChanged: (value) => setState(() => showGridMenu = value),
                  ),
                  _buildSwitchField(
                    label: 'cash_tray_user',
                    value: cashTrayUser,
                    onChanged: (value) => setState(() => cashTrayUser = value),
                  ),
                  _buildSwitchField(
                    label: 'pos_administrator',
                    value: posAdministrator,
                    onChanged: (value) =>
                        setState(() => posAdministrator = value),
                  ),
                  _buildSwitchField(
                    label: 'inventory_manager',
                    value: inventoryManager,
                    onChanged: (value) =>
                        setState(() => inventoryManager = value),
                  ),
                  _buildSwitchField(
                    label: 'back_office_web_user',
                    value: backOfficeWebUser,
                    onChanged: (value) =>
                        setState(() => backOfficeWebUser = value),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      LocaleText(
                        'is_administrator',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Radio<String>(
                        value: 'No',
                        groupValue: isAdministrator.name,
                        onChanged: (String? v) => setState(() =>
                            isAdministrator = v == 'Yes' ? IsAdministration.Yes : IsAdministration.No),
                        activeColor: Theme.of(context).colorScheme.primary,
                      ),
                      LocaleText(
                        'no',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(width: 8),
                      Radio<String>(
                        value: 'Yes',
                        groupValue: isAdministrator.name,
                        onChanged: (String? v) => setState(() =>
                            isAdministrator = v == 'Yes' ? IsAdministration.Yes : IsAdministration.No),
                        activeColor: Theme.of(context).colorScheme.primary,
                      ),
                      LocaleText(
                        'yes',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () async {
                  showLoadingProgress(context);
                  if (await isValidate()) {
                    await _handleSave(usersNotifier);
                  } else {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: appButtonRadius,
                  ),
                ),
                child: LocaleText(
                  isUpdateMode ? 'update' : 'save',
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

  Future<void> _handleSave(UsersNotifier usersNotifier) async {
    try {
      final branch =
          provider.Provider.of<GlobalData>(context, listen: false).branch;
      final branchIdValue = branch["branchId"] ?? branchId;
      final companyIdValue = defaultCompany?["companyId"] ?? nullId;

      Map<String, dynamic> userData = {
        "username": txtUserName.text,
        "password": txtPassword.text,
        "posPassword": txtPosPassword.text,
        "posAdministrator": isAdministrator == IsAdministration.Yes,
        "employeeId": selectedEmployeeId ?? nullId,
        "driverId": selectedDriverId ?? nullId,
        "branchId": branchIdValue,
        "companyId": companyIdValue,
        "roleId": selectedRoleId ?? nullId,
        "languageId": selectedLanguageId ?? nullId,
        "showGridMenu": showGridMenu,
        "cashTrayUser": cashTrayUser,
        "inventoryManager": inventoryManager,
        "backOfficeWebUser": backOfficeWebUser,
        "userType": selectedUserType ?? 0,
      };

      if (isUpdateMode) {
        userData["userId"] = widget.user!.userId;
        final result = await usersNotifier.updateUser(userData);
        if (result != null && result['isSuccessful'] == true) {
          Navigator.pop(context); // Close loading
          showAlert(
              context, Locales.string(context, "user_updated_successfully"));
          Navigator.pop(context); // Go back to list
        } else {
          Navigator.pop(context); // Close loading
          showError(Locales.string(context, "failed_to_update_user"), context);
        }
      } else {
        userData["userId"] = const Uuid().v4();
        final result = await usersNotifier.addUser(userData);
        if (result != null && result['isSuccessful'] == true) {
          Navigator.pop(context); // Close loading
          showAlert(
              context, Locales.string(context, "user_added_successfully"));
          Navigator.pop(context); // Go back to list
        } else {
          Navigator.pop(context); // Close loading
          showError(Locales.string(context, "failed_to_add_user"), context);
        }
      }
    } catch (e) {
      Navigator.pop(context); // Close loading
      showError(
          "Failed to ${isUpdateMode ? 'update' : 'add'} user: $e", context);
    }
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required dynamic Function(String?) onChanged,
    String? selectHintKey,
    /// Shown when [value] is set but not present in [items] (e.g. stale cache / other branch).
    String? orphanItemLabel,
  }) {
    // DropdownButtonFormField asserts if the selected value appears 0 times or >1 times.
    // Deduplicate items by value and normalize the selected value if needed.
    final Map<String?, DropdownMenuItem<String>> unique = {};
    for (final it in items) {
      final v = it.value;
      // Skip empty IDs to avoid duplicates like ''.
      if (v != null && v.toString().trim().isEmpty) continue;
      unique.putIfAbsent(v, () => it);
    }

    if (value != null &&
        value.trim().isNotEmpty &&
        !unique.containsKey(value)) {
      unique[value] = DropdownMenuItem<String>(
        value: value,
        child: Text(
          orphanItemLabel ??
              '${Locales.string(context, 'unknown')} (${_shortGuidForLabel(value)})',
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    final normalizedValue =
        unique.containsKey(value) ? value : null;

    final normalizedItems = <DropdownMenuItem<String>>[
      DropdownMenuItem<String>(
        value: null,
        child: Text(
          selectHintKey != null
              ? Locales.string(context, selectHintKey)
              : '${Locales.string(context, 'select')} ${Locales.string(context, label)}',
        ),
      ),
      ...unique.entries
          .where((e) => e.key != null)
          .map((e) => e.value),
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: normalizedValue,
        decoration: InputDecoration(
          labelText: Locales.string(context, label),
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
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        items: normalizedItems,
        onChanged: onChanged,
        isExpanded: true,
      ),
    );
  }

  Widget _buildSwitchField({
    required String label,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          LocaleText(
            label,
            style: textNormalStyle.copyWith(color: kTextColor),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Future<bool> isValidate() async {
    if (!(formKey.currentState!.validate())) {
      return false;
    }

    return true;
  }
}
