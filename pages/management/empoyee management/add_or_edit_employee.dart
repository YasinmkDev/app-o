import 'dart:convert';
import 'package:resturantpos/constants.dart';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart' as provider;
import 'package:resturantpos/global/global_data.dart';
import 'package:resturantpos/providers/employee_providers.dart';
import 'package:uuid/uuid.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../models/employee.dart';
import '../../../widgets/reusable_input.dart';

class AddOrEditEmployee extends ConsumerStatefulWidget {
  final Map<String, dynamic>? employee;

  const AddOrEditEmployee({Key? key, this.employee}) : super(key: key);

  @override
  ConsumerState<AddOrEditEmployee> createState() => _AddEmployeeState();
}

class _AddEmployeeState extends ConsumerState<AddOrEditEmployee> {
  late TextEditingController txtFirstName = TextEditingController();
  late TextEditingController txtSurname = TextEditingController();
  late TextEditingController txtEmail = TextEditingController();
  late TextEditingController txtPhone = TextEditingController();
  late TextEditingController txtAddress = TextEditingController();
  late TextEditingController txtProfession = TextEditingController();
  late TextEditingController txtCityAddress = TextEditingController();
  late TextEditingController txtStateAddress = TextEditingController();
  late TextEditingController txtPassword = TextEditingController();
  final txtBirthDay = TextEditingController();

  File? selImage;
  final formKey = GlobalKey<FormState>();
  Uint8List? selImageData;
  String selectedDropDownItem = "";
  bool isEditMode = false;
  String? employeeId;

  @override
  void initState() {
    super.initState();
    isEditMode = widget.employee != null;
    if (isEditMode) {
      _populateFields();
    }
  }

  @override
  void dispose() {
    txtFirstName.dispose();
    txtSurname.dispose();
    txtEmail.dispose();
    txtPhone.dispose();
    txtAddress.dispose();
    txtProfession.dispose();
    txtCityAddress.dispose();
    txtStateAddress.dispose();
    txtPassword.dispose();
    txtBirthDay.dispose();
    super.dispose();
  }

  void _populateFields() {
    if (widget.employee == null) return;
    final e = widget.employee!;
    String _str(dynamic v) => v == null ? '' : v.toString();

    txtFirstName.text = _str(e['firstName']);
    txtSurname.text = _str(e['surName'] ?? e['surname']);
    txtEmail.text = _str(e['email']);
    txtPhone.text = _str(e['contactMobilePhone']);
    txtAddress.text = _str(e['address']);
    txtProfession.text = _str(e['profession']);
    txtCityAddress.text = _str(e['cityAddress']);
    txtStateAddress.text = _str(e['stateAddress']);
    txtPassword.text = _str(e['password']);
    txtBirthDay.text = _str(e['BirthDay'] ?? e['birthDay']);
    employeeId = e['employeeId']?.toString();

    if (e['photo'] != null && e['photo'].toString().isNotEmpty) {
      try {
        selImageData = base64Decode(e['photo'].toString());
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? theme.scaffoldBackgroundColor : kGreyColor.withValues(alpha: 0.05),
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          isEditMode ? 'edit_employee' : 'add_employee',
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          return SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildProfileImageSection(),
                  const SizedBox(height: 24),
                  _buildSectionCard(
                    titleKey: 'basic_information',
                    child: _buildResponsiveRow(
                      screenWidth: screenWidth,
                      children: [
                        ReusableInput(
                          controller: txtFirstName,
                          labelText: 'first_name',
                          errorText: Locales.string(context, 'name_cant_be_empty'),
                          keyboardType: TextInputType.text,
                          borderRadius: appButtonRadiusValue,
                        ),
                        ReusableInput(
                          controller: txtSurname,
                          labelText: 'surname',
                          errorText: Locales.string(context, 'surname_cant_be_empty'),
                          keyboardType: TextInputType.text,
                          borderRadius: appButtonRadiusValue,
                        ),
                      ],
                    ),
                  ),
                  _buildSectionCard(
                    titleKey: 'contact_information',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildResponsiveRow(
                          screenWidth: screenWidth,
                          children: [
                            ReusableInput(
                              controller: txtEmail,
                              labelText: 'email',
                              errorText: Locales.string(context, 'email_cant_be_empty'),
                              keyboardType: TextInputType.emailAddress,
                              borderRadius: appButtonRadiusValue,
                            ),
                            ReusableInput(
                              controller: txtPassword,
                              labelText: 'password',
                              keyboardType: TextInputType.text,
                              borderRadius: appButtonRadiusValue,
                            ),
                          ],
                        ),
                        _buildResponsiveRow(
                          screenWidth: screenWidth,
                          children: [
                            ReusableInput(
                              controller: txtPhone,
                              labelText: 'contact_phone',
                              errorText: Locales.string(context, 'phone_cant_be_empty'),
                              keyboardType: TextInputType.phone,
                              borderRadius: appButtonRadiusValue,
                            ),
                            InkWell(
                              onTap: () {
                                showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(1999),
                                  lastDate: DateTime(2050),
                                ).then((value) {
                                  if (value != null) {
                                    txtBirthDay.text =
                                        value.toString().substring(0, 10);
                                  }
                                });
                              },
                              child: ReusableInput(
                                enabled: false,
                                controller: txtBirthDay,
                                labelText: 'birth_day',
                                borderRadius: appButtonRadiusValue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildSectionCard(
                    titleKey: 'address',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ReusableInput(
                          controller: txtAddress,
                          labelText: 'address',
                          errorText: Locales.string(context, 'address_cant_be_empty'),
                          borderRadius: appButtonRadiusValue,
                        ),
                        const SizedBox(height: 16),
                        _buildResponsiveRow(
                          screenWidth: screenWidth,
                          children: [
                            ReusableInput(
                              controller: txtCityAddress,
                              labelText: 'city_address',
                              keyboardType: TextInputType.text,
                              borderRadius: appButtonRadiusValue,
                            ),
                            ReusableInput(
                              controller: txtStateAddress,
                              labelText: 'state_address',
                              keyboardType: TextInputType.text,
                              borderRadius: appButtonRadiusValue,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildSectionCard(
                    titleKey: 'profession',
                    child: ReusableInput(
                      controller: txtProfession,
                      labelText: 'profession',
                      keyboardType: TextInputType.text,
                      borderRadius: appButtonRadiusValue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (await isValidate() && formKey.currentState!.validate()) {
                          showLoadingProgress(context);
                          try {
                            final globalData = provider.Provider.of<GlobalData>(
                                context,
                                listen: false);
                            final branchData = globalData.branch;
                            final branchIdValue = branchId.isNotEmpty
                                ? branchId
                                : (branchData["branchId"] ?? nullId);
                            final companyIdValue = signedBranch?["companyId"] ??
                                defaultCompany?["companyId"] ??
                                nullId;
                            final transactionEmployeeIdValue =
                                signedUser?.employeeId ?? nullId;

                            final employee = Employee(
                              employeeId: isEditMode
                                  ? (employeeId ?? widget.employee!['employeeId']?.toString() ?? '')
                                  : const Uuid().v4(),
                              companyId: companyIdValue,
                              branchId: branchIdValue,
                              transactionEmployeeId:
                                  transactionEmployeeIdValue,
                              firstName: txtFirstName.text.trim(),
                              surName: txtSurname.text.trim(),
                              profession: txtProfession.text.trim().isEmpty
                                  ? null
                                  : txtProfession.text.trim(),
                              address: txtAddress.text.trim(),
                              contactMobilePhone: txtPhone.text.trim(),
                              cityAddress: txtCityAddress.text.trim().isEmpty
                                  ? null
                                  : txtCityAddress.text.trim(),
                              stateAddress: txtStateAddress.text.trim().isEmpty
                                  ? null
                                  : txtStateAddress.text.trim(),
                              email: txtEmail.text.trim(),
                              password: txtPassword.text.trim().isEmpty
                                  ? null
                                  : txtPassword.text.trim(),
                              photo: selImage != null
                                  ? base64Encode(selImage!.readAsBytesSync())
                                  : selImageData != null
                                      ? base64Encode(selImageData!)
                                      : (isEditMode &&
                                              widget.employee?['photo'] !=
                                                  null &&
                                              widget.employee!['photo']
                                                  .toString()
                                                  .isNotEmpty
                                          ? widget.employee!['photo'].toString()
                                          : null),
                            );

                            if (isEditMode) {
                              final updateNotifier =
                                  ref.read(updateEmployeeProvider.notifier);
                              await updateNotifier.updateEmployee(
                                  employee, context);
                              final updateState =
                                  ref.read(updateEmployeeProvider);
                              Navigator.pop(context);
                              if (updateState.hasValue) {
                                final result = updateState.value;
                                if (result is Map<String, dynamic>) {
                                  final isSuccessful =
                                      result['isSuccessful'] ?? false;
                                  final message =
                                      result['message'] ?? 'Unknown error';
                                  if (isSuccessful) {
                                    showAlert(context, message);
                                    Navigator.pop(context);
                                  } else {
                                    showError(message, context);
                                  }
                                } else {
                                  showError(
                                      Locales.string(
                                          context, 'invalid_response_format'),
                                      context);
                                }
                              } else if (updateState.hasError) {
                                showError(
                                    '${Locales.string(context, 'error')}: ${updateState.error}',
                                    context);
                              }
                            } else {
                              final addNotifier =
                                  ref.read(addEmployeeProvider.notifier);
                              await addNotifier.addEmployee(employee, context);
                              final addState = ref.read(addEmployeeProvider);
                              Navigator.pop(context);
                              if (addState.hasValue) {
                                final result = addState.value;
                                if (result is Map<String, dynamic>) {
                                  final isSuccessful =
                                      result['isSuccessful'] ?? false;
                                  final message = result['message'] ??
                                      Locales.string(context,
                                          'employee_added_successfully');
                                  if (isSuccessful) {
                                    showAlert(context, message);
                                    Navigator.pop(context);
                                  } else {
                                    showError(message, context);
                                  }
                                } else {
                                  showError(
                                      Locales.string(
                                          context, 'invalid_response_format'),
                                      context);
                                }
                              } else if (addState.hasError) {
                                showError(
                                    '${Locales.string(context, 'error')}: ${addState.error}',
                                    context);
                              }
                            }
                          } catch (e) {
                            Navigator.pop(context);
                            showError("Error: ${e.toString()}", context);
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: appButtonRadius,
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
                  const SizedBox(height: 20),
                ],
              ),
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

  Widget _buildResponsiveRow({
    required double screenWidth,
    required List<Widget> children,
  }) {
    if (screenWidth < 600) {
      return Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            children[i],
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 16),
          Expanded(child: children[i]),
        ],
      ],
    );
  }

  Widget _buildProfileImageSection() {
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            elevation: 2,
            borderRadius: appButtonRadius,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: appButtonRadius,
                color: kPrimaryColor.withValues(alpha: 0.08),
                image: selImage != null
                    ? DecorationImage(
                        image: FileImage(selImage!),
                        fit: BoxFit.cover,
                      )
                    : selImageData != null
                        ? DecorationImage(
                            image: MemoryImage(selImageData!),
                            fit: BoxFit.cover,
                          )
                        : null,
              ),
              child: selImage == null && selImageData == null
                  ? Icon(
                      Icons.person,
                      size: 56,
                      color: kPrimaryColor.withValues(alpha: 0.6),
                    )
                  : null,
            ),
          ),
          Positioned(
            bottom: -4,
            right: -4,
            child: Material(
              elevation: 2,
              borderRadius: appButtonRadius,
              color: kPrimaryColor,
              child: InkWell(
                onTap: showImagePickerOptions,
                borderRadius: appButtonRadius,
                child: Padding(
                  padding: EdgeInsets.all(kPaddingSmall),
                  child: Icon(
                    Icons.camera_alt,
                    color: kWhiteColor,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> isValidate() async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    if (!(txtEmail.text.contains("@"))) {
      showError(
        'Please enter a valid email',
        context,
      );
      return false;
    }

    return true;
  }

  Future pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      imageQuality: 30,
      source: source,
    );

    if (pickedFile != null) {
      selImageData = await pickedFile.readAsBytes();
      setState(() {
        selImage = File(pickedFile.path);
      });
    }
  }

  void showImagePickerOptions() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showCupertinoModalPopup(
      context: context,
      builder: (context) => Material(
        color: isDark ? theme.dialogBackgroundColor : kWhiteColor,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(appButtonRadiusValue)),
        child: CupertinoActionSheet(
          title: LocaleText(
            'select_from',
            style: TextStyle(
              fontSize: 16,
              color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            ),
          ),
          cancelButton: CloseButton(
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                pickImage(ImageSource.camera);
                Navigator.pop(context);
              },
              child: LocaleText(
                "Camera",
                style: TextStyle(
                    color:
                        isDark ? theme.textTheme.bodyLarge?.color : kTextColor),
              ),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                pickImage(ImageSource.gallery);
                Navigator.pop(context);
              },
              child: LocaleText(
                "Gallery",
                style: TextStyle(
                    color:
                        isDark ? theme.textTheme.bodyLarge?.color : kTextColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
