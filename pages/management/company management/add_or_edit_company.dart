import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/company_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/widgets/reusable_input.dart';
import 'package:uuid/uuid.dart';

class AddOrEditCompanyPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? company;

  const AddOrEditCompanyPage({Key? key, this.company}) : super(key: key);

  @override
  ConsumerState<AddOrEditCompanyPage> createState() =>
      _AddOrEditCompanyPageState();
}

class _AddOrEditCompanyPageState extends ConsumerState<AddOrEditCompanyPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = CompanyRepository();
  bool _isLoading = false;

  final _companyNameController = TextEditingController();
  final _companyEmailController = TextEditingController();
  final _companyPhoneController = TextEditingController();

  File? _logoImage;
  File? _erpBackgroundImage;

  bool get isEditMode => widget.company != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _populateFields();
    }
  }

  void _populateFields() {
    final company = widget.company!;
    _companyNameController.text = company['companyName'] ?? '';
    _companyEmailController.text = company['companyEmail'] ?? '';
    _companyPhoneController.text = company['companyPhone'] ?? '';
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _companyEmailController.dispose();
    _companyPhoneController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildCompanyData() {
    const uuid = Uuid();
    return {
      'companyId': isEditMode ? widget.company!['companyId'] : uuid.v4(),
      'companyName': _companyNameController.text.trim(),
      'companyEmail': _companyEmailController.text.trim().isEmpty
          ? null
          : _companyEmailController.text.trim(),
      'companyPhone': _companyPhoneController.text.trim().isEmpty
          ? null
          : _companyPhoneController.text.trim(),
      'logo': null,
      'erpBackGround': null,
      'employeeId': signedUser?.employeeId,
      'branchId': signedBranch?['branchId'] ?? branchId,
      'companyIdAudit': null,
      'isActive': isEditMode ? (widget.company!['isActive'] ?? true) : true,
    };
  }

  Future<void> _saveCompany() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final companyData = _buildCompanyData();

      if (_logoImage != null) {
        final bytes = await _logoImage!.readAsBytes();
        companyData['logo'] = base64Encode(bytes);
      } else if (isEditMode && widget.company!['logo'] != null) {
        companyData['logo'] = widget.company!['logo'];
      }

      if (_erpBackgroundImage != null) {
        final bytes = await _erpBackgroundImage!.readAsBytes();
        companyData['erpBackGround'] = base64Encode(bytes);
      } else if (isEditMode && widget.company!['erpBackGround'] != null) {
        companyData['erpBackGround'] = widget.company!['erpBackGround'];
      }

      Map<String, dynamic> result;
      if (isEditMode) {
        result = await _repository.updateCompany(companyData);
      } else {
        result = await _repository.createCompany(companyData);
      }

      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(isEditMode
                  ? 'company_updated_successfully'
                  : 'company_created_successfully'),
              backgroundColor: kGreenColor,
              behavior: SnackBarBehavior.floating,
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
                      ? 'failed_to_update_company'
                      : 'failed_to_create_company')),
              backgroundColor: kRedColor,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      await LogService().log('ERROR', 'Save company', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error'),
            backgroundColor: kRedColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildImagePicker({
    required File? image,
    required String labelKey,
    required Function(File?) onImageSelected,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: LocaleText(
            labelKey,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kTextColor,
            ),
          ),
        ),
        Material(
          elevation: 0,
          borderRadius: BorderRadius.circular(16),
          color: isDark ? kWhiteColor.withValues(alpha: 0.06) : kGreyColor.withValues(alpha: 0.1),
          child: InkWell(
            onTap: () => _showImagePickerOptions(onImageSelected),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? kWhiteColor.withValues(alpha: 0.12) : kGreyColor.withValues(alpha: 0.3),
                  width: 1.5,
                ),
                image: image == null
                    ? null
                    : DecorationImage(
                        image: FileImage(image),
                        fit: BoxFit.cover,
                      ),
              ),
              child: image == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_rounded,
                          size: 44,
                          color: isDark ? kWhiteColor.withValues(alpha: 0.38) : kGreyColor.withValues(alpha: 0.4),
                        ),
                        const SizedBox(height: 8),
                        LocaleText(
                          'tap_to_add_image',
                          style: TextStyle(
                            color: isDark ? kWhiteColor.withValues(alpha: 0.38) : kGreyColor.withValues(alpha: 0.6),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      children: [
                        Positioned(
                          right: 12,
                          top: 12,
                          child: Material(
                            color: theme.colorScheme.error.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(20),
                            child: IconButton(
                              iconSize: 20,
                              padding: EdgeInsets.all(6),
                              icon: const Icon(Icons.close_rounded, color: kWhiteColor),
                              onPressed: () => setState(() => onImageSelected(null)),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showImagePickerOptions(Function(File?) onImageSelected) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: kTransparentColor,
      builder: (context) => SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: kGreyColor.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: kPrimaryColor.withValues(alpha: 0.15),
                  child: const Icon(Icons.camera_alt_rounded, color: kPrimaryColor),
                ),
                title: const LocaleText('take_photo'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: kPrimaryColor.withValues(alpha: 0.15),
                  child: const Icon(Icons.photo_library_rounded, color: kPrimaryColor),
                ),
                title: const LocaleText('choose_from_gallery'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );

    if (source != null) {
      await _pickImage(source, onImageSelected);
    }
  }

  Future<void> _pickImage(
      ImageSource source, Function(File?) onImageSelected) async {
    final picker = ImagePicker();
    final XFile? pickedFile =
        await picker.pickImage(imageQuality: 50, source: source);
    if (pickedFile != null) {
      onImageSelected(File(pickedFile.path));
    } else {
      onImageSelected(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 600;

    return Scaffold(
      backgroundColor: isDark ? theme.scaffoldBackgroundColor : kGreyColor.withValues(alpha: 0.05),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          isEditMode ? 'edit_company' : 'create_company',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 16 : 24,
            vertical: 20,
          ),
          children: [
            // Company information card
            Material(
              elevation: isDark ? 0 : 1,
              borderRadius: BorderRadius.circular(20),
              color: isDark ? theme.cardColor : kWhiteColor,
              shadowColor: kBlackColor.withValues(alpha: 0.06),
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(kPaddingSmall),
                          decoration: BoxDecoration(
                            color: kPrimaryColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.business_rounded,
                            color: kPrimaryColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        LocaleText(
                          'company_information',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? kWhiteColor : kTextColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ReusableInput(
                      controller: _companyNameController,
                      labelText: 'company_name',
                    ),
                    const SizedBox(height: 16),
                    if (isCompact)
                      Column(
                        children: [
                          ReusableInput(
                            controller: _companyEmailController,
                            labelText: 'company_email',
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 16),
                          ReusableInput(
                            controller: _companyPhoneController,
                            labelText: 'company_phone',
                            keyboardType: TextInputType.phone,
                          ),
                        ],
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: ReusableInput(
                              controller: _companyEmailController,
                              labelText: 'company_email',
                              keyboardType: TextInputType.emailAddress,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ReusableInput(
                              controller: _companyPhoneController,
                              labelText: 'company_phone',
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Media card
            Material(
              elevation: isDark ? 0 : 1,
              borderRadius: BorderRadius.circular(20),
              color: isDark ? theme.cardColor : kWhiteColor,
              shadowColor: kBlackColor.withValues(alpha: 0.06),
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(kPaddingSmall),
                          decoration: BoxDecoration(
                            color: kPrimaryColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.image_rounded,
                            color: kPrimaryColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        LocaleText(
                          'media',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? kWhiteColor : kTextColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (isCompact)
                      Column(
                        children: [
                          _buildImagePicker(
                            image: _logoImage,
                            labelKey: 'logo',
                            onImageSelected: (file) =>
                                setState(() => _logoImage = file),
                          ),
                          const SizedBox(height: 20),
                          _buildImagePicker(
                            image: _erpBackgroundImage,
                            labelKey: 'erp_background',
                            onImageSelected: (file) =>
                                setState(() => _erpBackgroundImage = file),
                          ),
                        ],
                      )
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildImagePicker(
                              image: _logoImage,
                              labelKey: 'logo',
                              onImageSelected: (file) =>
                                  setState(() => _logoImage = file),
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _buildImagePicker(
                              image: _erpBackgroundImage,
                              labelKey: 'erp_background',
                              onImageSelected: (file) =>
                                  setState(() => _erpBackgroundImage = file),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Save button
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveCompany,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: kWhiteColor,
                  elevation: 0,
                  shadowColor: kTransparentColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: kWhiteColor,
                          strokeWidth: 2,
                        ),
                      )
                    : LocaleText(
                        isEditMode ? 'update' : 'create',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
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
