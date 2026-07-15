import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/cashtrays/cashtray_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/widgets/reusable_input.dart';
import 'package:uuid/uuid.dart';

class AddOrEditCashTrayPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? cashTray;

  const AddOrEditCashTrayPage({Key? key, this.cashTray}) : super(key: key);

  @override
  ConsumerState<AddOrEditCashTrayPage> createState() =>
      _AddOrEditCashTrayPageState();
}

class _AddOrEditCashTrayPageState extends ConsumerState<AddOrEditCashTrayPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = CashTrayRepository();
  bool _isLoading = false;

  // Controllers
  final _nameController = TextEditingController();
  final _serialNumberController = TextEditingController();

  // Boolean values
  bool _isActive = true;

  bool get isEditMode => widget.cashTray != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _populateFields();
    }
  }

  void _populateFields() {
    final cashTray = widget.cashTray!;
    String _str(dynamic v) => v == null ? '' : v.toString();
    _nameController.text = _str(cashTray['name']);
    _serialNumberController.text = _str(cashTray['serialNumber']);
    _isActive = cashTray['isActive'] == true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _serialNumberController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildCashTrayData() {
    final uuid = const Uuid();

    final branchIdValue = isEditMode && widget.cashTray != null
        ? widget.cashTray!['branchId']?.toString()
        : null;
    final companyIdValue = isEditMode && widget.cashTray != null
        ? widget.cashTray!['companyId']?.toString()
        : null;

    return {
      'cashTrayId':
          isEditMode ? widget.cashTray!['cashTrayId']?.toString() : uuid.v4(),
      'name': _nameController.text.trim(),
      'serialNumber': _serialNumberController.text.trim(),
      'isActive': _isActive,
      'employeeId': signedUser?.employeeId ?? nullId,
      'branchId': branchIdValue ?? signedBranch?['branchId'] ?? branchId ?? '',
      'companyId':
          companyIdValue ?? signedBranch?['companyId'] ?? defaultCompany?['companyId'] ?? nullId,
    };
  }

  Future<void> _saveCashTray() async {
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
      final cashTrayData = _buildCashTrayData();
      Map<String, dynamic> result;

      if (isEditMode) {
        result = await _repository.updateCashTray(cashTrayData);
      } else {
        result = await _repository.createCashTray(cashTrayData);
      }

      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(isEditMode
                  ? 'cash_tray_updated_successfully'
                  : 'cash_tray_created_successfully'),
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
                      ? 'failed_to_update_cash_tray'
                      : 'failed_to_create_cash_tray')),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Save cash tray', stackTrace: e.toString());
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
          isEditMode ? 'edit_cash_tray' : 'create_cash_tray',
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
      body: _isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : Form(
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
                              controller: _serialNumberController,
                              labelText: 'serial_number',
                              borderRadius: appButtonRadiusValue,
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: SwitchListTile(
                            title: const LocaleText('is_active'),
                            value: _isActive,
                            onChanged: (value) {
                              setState(() {
                                _isActive = value;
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
                      onPressed: _isLoading ? null : _saveCashTray,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: appButtonRadius,
                        ),
                      ),
                      child: _isLoading
                          ? const CupertinoActivityIndicator(
                              color: kWhiteColor)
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
