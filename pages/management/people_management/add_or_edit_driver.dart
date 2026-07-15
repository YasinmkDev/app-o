import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/driver.dart';
import 'package:resturantpos/repositories/driver_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/widgets/reusable_input.dart';
import 'package:uuid/uuid.dart';

class AddOrEditDriverPage extends StatefulWidget {
  const AddOrEditDriverPage({super.key, this.driver});

  final Driver? driver;

  @override
  State<AddOrEditDriverPage> createState() => _AddOrEditDriverPageState();
}

class _AddOrEditDriverPageState extends State<AddOrEditDriverPage> {
  final _formKey = GlobalKey<FormState>();
  final DriverRepository _repository = DriverRepository();

  final _firstNameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _idController = TextEditingController();
  final _mobileController = TextEditingController();
  final _licenseController = TextEditingController();

  bool _isLoading = false;
  bool _isActive = true;

  bool get isEditMode => widget.driver != null;

  @override
  void initState() {
    super.initState();
    final d = widget.driver;
    if (d != null) {
      _firstNameController.text = d.firstname ?? '';
      _surnameController.text = d.surname ?? '';
      _idController.text = d.id ?? '';
      _mobileController.text = d.contactMobilePhone ?? '';
      _licenseController.text = d.password ?? '';
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _surnameController.dispose();
    _idController.dispose();
    _mobileController.dispose();
    _licenseController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildBody() {
    final uuid = const Uuid();
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    final companyIdValue = signedBranch?['companyId'] ?? defaultCompany?['companyId'] ?? nullId;

    return <String, dynamic>{
      'driverId': isEditMode ? widget.driver!.driverId : uuid.v4(),
      'companyId': companyIdValue,
      'branchId': branchIdValue,
      'firstName': _firstNameController.text.trim(),
      'surname': _surnameController.text.trim(),
      'id': _idController.text.trim(),
      'contactMobilePhone': _mobileController.text.trim(),
      'licenseDriver': _licenseController.text.trim(),
      'isActive': _isActive,
      'employeeId': signedUser?.employeeId ?? nullId,
    };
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
      final res = isEditMode ? await _repository.update(body) : await _repository.add(body);
      final ok = res['isSuccessful'] == true;
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(isEditMode
                ? 'driver_updated_successfully'
                : 'driver_created_successfully'),
            backgroundColor: kGreenColor,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(res['message'] ??
                (isEditMode ? 'failed_to_update_driver' : 'failed_to_create_driver')),
            backgroundColor: kRedColor,
          ),
        );
      }
    } catch (e) {
      await LogService().log('ERROR', 'Save driver', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error'),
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

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          isEditMode ? 'edit_driver' : 'create_driver',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(kPaddingMedium),
          children: [
            ReusableInput(
              controller: _firstNameController,
              labelText: 'first_name',
              errorText: Locales.string(context, 'required'),
            ),
            const SizedBox(height: 14),
            ReusableInput(
              controller: _surnameController,
              labelText: 'surname',
              errorText: Locales.string(context, 'required'),
            ),
            const SizedBox(height: 14),
            ReusableInput(
              controller: _mobileController,
              labelText: 'mobile_phone',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 14),
            ReusableInput(
              controller: _idController,
              labelText: 'id',
            ),
            const SizedBox(height: 14),
            ReusableInput(
              controller: _licenseController,
              labelText: 'driver_license',
              eyeVisible: true,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const LocaleText('active'),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(borderRadius: appSurfaceRadius),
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
          ],
        ),
      ),
    );
  }
}

