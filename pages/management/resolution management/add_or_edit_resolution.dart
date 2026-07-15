import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/resolution/resolution_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/widgets/reusable_input.dart';

class AddOrEditResolutionPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? resolution;

  const AddOrEditResolutionPage({Key? key, this.resolution}) : super(key: key);

  @override
  ConsumerState<AddOrEditResolutionPage> createState() =>
      _AddOrEditResolutionPageState();
}

class _AddOrEditResolutionPageState
    extends ConsumerState<AddOrEditResolutionPage> {
  final _formKey = GlobalKey<FormState>();
  final ResolutionRepository _repository = ResolutionRepository();
  bool _isLoading = false;

  // Controllers
  final _resolutionNameController = TextEditingController();
  final _resolutionNumberController = TextEditingController();
  final _receiptSeriesController = TextEditingController();
  final _startNoController = TextEditingController();
  final _endNoController = TextEditingController();
  final _refBranchesController = TextEditingController();
  final _refRolesController = TextEditingController();

  // Dropdown values
  int? _resolutionType;
  int? _resolutionApplicability;
  int? _requestType;

  // Date pickers
  DateTime? _startDate;
  DateTime? _endDate;

  bool get isEditMode => widget.resolution != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _populateFields();
    }
  }

  void _populateFields() {
    final resolution = widget.resolution!;
    _resolutionNameController.text = resolution['resolutionName'] ?? '';
    _resolutionNumberController.text = resolution['resolutionNumber'] ?? '';
    _receiptSeriesController.text = resolution['receiptSeries'] ?? '';
    _startNoController.text = resolution['startNo']?.toString() ?? '';
    _endNoController.text = resolution['endNo']?.toString() ?? '';
    _refBranchesController.text = resolution['refBranches'] ?? '';
    _refRolesController.text = resolution['refRoles'] ?? '';

    _resolutionType = resolution['resolutionType'] is int
        ? resolution['resolutionType']
        : int.tryParse(resolution['resolutionType']?.toString() ?? '');
    _resolutionApplicability = resolution['resolutionApplicability'] is int
        ? resolution['resolutionApplicability']
        : int.tryParse(
            resolution['resolutionApplicability']?.toString() ?? '');
    _requestType = resolution['requestType'] is int
        ? resolution['requestType']
        : int.tryParse(resolution['requestType']?.toString() ?? '');

    if (resolution['startDate'] != null) {
      _startDate = DateTime.tryParse(resolution['startDate'].toString());
    }
    if (resolution['endDate'] != null) {
      _endDate = DateTime.tryParse(resolution['endDate'].toString());
    }
  }

  @override
  void dispose() {
    _resolutionNameController.dispose();
    _resolutionNumberController.dispose();
    _receiptSeriesController.dispose();
    _startNoController.dispose();
    _endNoController.dispose();
    _refBranchesController.dispose();
    _refRolesController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildResolutionData() {
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    final companyIdValue = signedBranch?['companyId'] ??
        defaultCompany?['companyId'] ??
        '00000000-0000-0000-0000-000000000000';
    final employeeIdValue = signedUser?.employeeId ?? nullId;

    return {
      if (isEditMode) 'resolutionId': widget.resolution!['resolutionId'],
      'resolutionName': _resolutionNameController.text.trim(),
      'resolutionNumber': _resolutionNumberController.text.trim(),
      'receiptSeries': _receiptSeriesController.text.trim().isEmpty
          ? null
          : _receiptSeriesController.text.trim(),
      'requestType': _requestType ?? 0,
      'startNo': int.tryParse(_startNoController.text.trim()) ?? 0,
      'endNo': int.tryParse(_endNoController.text.trim()) ?? 0,
      'startDate': _startDate?.toIso8601String(),
      'endDate': _endDate?.toIso8601String(),
      'branchId': branchIdValue ?? nullId,
      'resolutionType': _resolutionType ?? 0,
      'resolutionApplicability': _resolutionApplicability ?? 0,
      'refBranches':
          _refBranchesController.text.trim().isEmpty ? null : _refBranchesController.text.trim(),
      'refRoles':
          _refRolesController.text.trim().isEmpty ? null : _refRolesController.text.trim(),
      'employeeId': employeeIdValue,
      'companyId': companyIdValue,
      'transactionEmployeeId': employeeIdValue,
    };
  }

  Future<void> _saveResolution() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    if (branchIdValue == null || branchIdValue.isEmpty) {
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
      final resolutionData = _buildResolutionData();
      Map<String, dynamic> result;

      if (isEditMode) {
        result = await _repository.update(resolutionData);
      } else {
        result = await _repository.create(resolutionData);
      }

      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(isEditMode
                  ? 'resolution_updated_successfully'
                  : 'resolution_created_successfully'),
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
                      ? 'failed_to_update_resolution'
                      : 'failed_to_create_resolution')),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Save resolution', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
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

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? (_startDate ?? DateTime.now()),
      firstDate: _startDate ?? DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: LocaleText(isEditMode ? 'edit_resolution' : 'add_resolution'),
        centerTitle: true,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(kPaddingMedium),
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _saveResolution,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: kWhiteColor,
                disabledBackgroundColor: kPrimaryColor.withValues(alpha: 0.45),
                disabledForegroundColor: kWhiteColor.withValues(alpha: 0.9),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: kWhiteColor,
                      ))
                  : const Icon(CupertinoIcons.check_mark_circled_solid),
              label: LocaleText(
                isEditMode ? 'Update' : 'Save',
                style: textNormalWhiteStyle.copyWith(fontSize: 18),
              ),
            ),
          ),
        ),
      ),
      body: AbsorbPointer(
        absorbing: _isLoading,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(kPaddingMedium),
            children: [
              // Basic Information Section
              Card(
                child: Padding(
                  padding: EdgeInsets.all(kPaddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Locales.string(context, 'basic_information'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ReusableInput(
                        controller: _resolutionNameController,
                        labelText: 'resolution_name',
                        errorText: 'required',
                      ),
                      const SizedBox(height: 16),
                      ReusableInput(
                        controller: _resolutionNumberController,
                        labelText: 'resolution_number',
                        errorText: 'required',
                      ),
                      const SizedBox(height: 16),
                      ReusableInput(
                        controller: _receiptSeriesController,
                        labelText: 'receipt_series',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Type and Applicability Section
              Card(
                child: Padding(
                  padding: EdgeInsets.all(kPaddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Locales.string(context, 'type_and_applicability'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Resolution Type
                      DropdownButtonFormField<int>(
                        value: _resolutionType,
                        decoration: InputDecoration(
                          labelText: 'resolution_type',
                          border: OutlineInputBorder(
                            borderRadius: appSurfaceRadius,
                          ),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 0,
                            child: Text(Locales.string(context, 'invoice')),
                          ),
                          DropdownMenuItem(
                            value: 1,
                            child: Text(Locales.string(context, 'credit_note')),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => _resolutionType = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      // Resolution Applicability
                      DropdownButtonFormField<int>(
                        value: _resolutionApplicability,
                        decoration: InputDecoration(
                          labelText:
                              Locales.string(context, 'resolution_applicability'),
                          border: OutlineInputBorder(
                            borderRadius: appSurfaceRadius,
                          ),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 0,
                            child: Text(Locales.string(context, 'paper')),
                          ),
                          DropdownMenuItem(
                            value: 1,
                            child: Text(Locales.string(context, 'electronic')),
                          ),
                          DropdownMenuItem(
                            value: 2,
                            child: Text(
                                Locales.string(context, 'paper_and_electronic')),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => _resolutionApplicability = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      // Request Type
                      DropdownButtonFormField<int>(
                        value: _requestType,
                        decoration: InputDecoration(
                          labelText: 'request_type',
                          border: OutlineInputBorder(
                            borderRadius: appSurfaceRadius,
                          ),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 0,
                            child: Text(Locales.string(context, 'disabled')),
                          ),
                          DropdownMenuItem(
                            value: 1,
                            child: Text(Locales.string(context, 'authorized')),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => _requestType = value);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Numbers and Dates Section
              Card(
                child: Padding(
                  padding: EdgeInsets.all(kPaddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Locales.string(context, 'numbers_and_dates'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ReusableInput(
                              controller: _startNoController,
                              labelText: 'start_number',
                              keyboardType: TextInputType.number,
                              errorText: 'required',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ReusableInput(
                              controller: _endNoController,
                              labelText: 'end_number',
                              keyboardType: TextInputType.number,
                              errorText: 'required',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _DateField(
                              label: Locales.string(context, 'start_date'),
                              date: _startDate,
                              onTap: _selectStartDate,
                              isDark: isDark,
                              theme: theme,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _DateField(
                              label: Locales.string(context, 'end_date'),
                              date: _endDate,
                              onTap: _selectEndDate,
                              isDark: isDark,
                              theme: theme,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Additional Information Section
              Card(
                child: Padding(
                  padding: EdgeInsets.all(kPaddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Locales.string(context, 'additional_information'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ReusableInput(
                        controller: _refBranchesController,
                        labelText: 'ref_branches',
                      ),
                      const SizedBox(height: 16),
                      ReusableInput(
                        controller: _refRolesController,
                        labelText: 'ref_roles',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  final bool isDark;
  final ThemeData theme;

  const _DateField({
    required this.label,
    required this.date,
    required this.onTap,
    required this.isDark,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kTransparentColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: appSurfaceRadius,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingMedium),
          decoration: BoxDecoration(
            color: isDark
                ? theme.scaffoldBackgroundColor.withValues(alpha: 0.5)
                : const Color(0xFFF4F6FA),
            borderRadius: appSurfaceRadius,
            border: Border.all(
              color: kGreyColor.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                CupertinoIcons.calendar,
                color: isDark
                    ? theme.textTheme.bodyMedium?.color
                    : const Color(0xFF6A6F7A),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: kGreyColor.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date != null
                          ? '${date!.day}/${date!.month}/${date!.year}'
                          : Locales.string(context, 'select_date'),
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark
                            ? theme.textTheme.bodyLarge?.color
                            : kBlackColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

