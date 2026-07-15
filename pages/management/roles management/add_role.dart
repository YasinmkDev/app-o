import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/controllers/roles/roles_provider.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/widgets/custom_button.dart';

import '../../../global/global_vars.dart';

class AddOrEditRolePage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? role; // For edit functionality

  const AddOrEditRolePage({super.key, this.role});

  @override
  ConsumerState<AddOrEditRolePage> createState() => _AddOrEditRolePageState();
}

class _AddOrEditRolePageState extends ConsumerState<AddOrEditRolePage> {
  final _formKey = GlobalKey<FormState>();
  final txtName = TextEditingController();
  final txtDescription = TextEditingController();
  bool _isSaving = false;

  bool get isUpdateMode => widget.role != null;

  @override
  void initState() {
    super.initState();
    if (isUpdateMode) {
      _populateFieldsForUpdate();
    }
  }

  void _populateFieldsForUpdate() {
    final role = widget.role!;
    txtName.text = role['roleName'] ?? '';
    txtDescription.text = role['roleDescription'] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final rolesNotifier = ref.read(rolesProvider.notifier);
    // We manage loading locally for the save button to ensure smooth UX.
    // Navigator.pop(context);
    return Scaffold(
      appBar: AppBar(
        title: LocaleText(isUpdateMode ? "edit_role" : "add_role"),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Role Name Field
                TextFormField(
                  decoration: InputDecoration(
                    labelText: Locales.string(context, 'role_name'),
                    hintText: Locales.string(context, 'enter_role_name'),
                    border: OutlineInputBorder(
                      borderRadius: appSurfaceRadius,
                    ),
                    prefixIcon: Icon(Icons.work_outline,
                        color: theme.colorScheme.primary),
                    filled: true,
                    fillColor: isDark
                        ? theme.colorScheme.surface.withValues(alpha: 0.6)
                        : theme.colorScheme.surface,
                  ),
                  controller: txtName,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return Locales.string(context, 'please_enter_role_name');
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // Description Field
                TextFormField(
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: Locales.string(context, 'description'),
                    hintText: Locales.string(context, 'enter_role_description'),
                    border: OutlineInputBorder(
                      borderRadius: appSurfaceRadius,
                    ),
                    prefixIcon: Icon(Icons.description_outlined,
                        color: theme.colorScheme.primary),
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: isDark
                        ? theme.colorScheme.surface.withValues(alpha: 0.6)
                        : theme.colorScheme.surface,
                  ),
                  controller: txtDescription,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return Locales.string(context, 'please_enter_description');
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 40),

                // Save/Update Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: CustomButton(
                    onTap: () async {
                      if (_isSaving) return;
                      if (!_formKey.currentState!.validate()) return;
                      setState(() => _isSaving = true);
                      try {
                        await _handleSave(rolesNotifier);
                      } finally {
                        if (mounted) setState(() => _isSaving = false);
                      }
                    },
                    color: _isSaving ? kPrimaryColor.withValues(alpha: 0.65) : null,
                    widget: _isSaving
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CupertinoActivityIndicator(
                                  color: kWhiteColor),
                              const SizedBox(width: 10),
                              LocaleText("loading",
                                  style: textNormalWhiteStyle),
                            ],
                          )
                        : LocaleText(
                            isUpdateMode ? "update_role" : "create_role",
                            style: textNormalWhiteStyle.copyWith(
                              fontSize: 16,
                              height: 1.1,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSave(RolesNotifier rolesNotifier) async {
    try {
      final body = {
        "employeeId": signedUser?.employeeId ?? nullId,
        "companyId": signedBranch?["companyId"] ?? nullId,
        "branchId": signedBranch?["branchId"] ?? nullId,
        "roleName": txtName.text,
        "roleDescription": txtDescription.text,
        "reports": "string",
        "userRoomFeatures": "string",
        "reminderTypes": "string",
        "isActive": true
      };

      if (isUpdateMode) {
        body["id"] = widget.role!["id"];
        final result = await rolesNotifier.updateRole(body);
        if (result["isSuccessful"] == true) {
          showAlert(context,
              Locales.string(context, "role_updated_successfully"));
          Future.delayed(const Duration(seconds: 1), () {
            Navigator.pop(context, true);
          });
        } else {
          showError(
              result["message"] ??
                  Locales.string(context, "failed_to_update_role"),
              context);
        }
      } else {
        final result = await rolesNotifier.createRole(body);
        if (result["isSuccessful"] == true) {
          showAlert(context,
              Locales.string(context, "role_created_successfully"));
          Future.delayed(const Duration(seconds: 1), () {
            Navigator.pop(context, true);
          });
        } else {
          showError(
              result["message"] ??
                  Locales.string(context, "failed_to_create_role"),
              context);
        }
      }
    } catch (e) {
      showError('${Locales.string(context, "error")}: $e', context);
    }
  }
}
