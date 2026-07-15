import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../../../controllers/customers/customer_controller.dart';

// =============== UI ===============
class AddOrEditCustomerPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? customer;

  const AddOrEditCustomerPage({super.key, this.customer});
  @override
  ConsumerState<AddOrEditCustomerPage> createState() => _AddCustomerPageState();
}

class _AddCustomerPageState extends ConsumerState<AddOrEditCustomerPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstCtrl = TextEditingController();
  final _surCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _homeCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  DateTime? _birthday;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.customer != null) {
        // Initialize edit mode
        ref
            .read(addCustomerControllerProvider.notifier)
            .initializeEditMode(widget.customer!);

        // Pre-fill form fields
        _firstCtrl.text =
            widget.customer!['firstName'] ?? widget.customer!['firstname'] ?? '';
        _surCtrl.text = widget.customer!['surname'] ?? '';
        _emailCtrl.text = widget.customer!['email'] ?? '';
        _mobileCtrl.text = widget.customer!['contactMobilePhone'] ??
            widget.customer!['contact_mobilephone'] ??
            '';
        _homeCtrl.text = widget.customer!['contactHomePhone'] ??
            widget.customer!['contact_homephone'] ??
            '';
        _addressCtrl.text = widget.customer!['address'] ?? '';

        // Parse birthday if available
        if (widget.customer!['birthDay'] != null &&
            widget.customer!['birthDay'].isNotEmpty) {
          try {
            _birthday = DateTime.parse(widget.customer!['birthDay']);
          } catch (e) {
            // Handle parsing error
          }
        }
      } else {
        // Reset to add mode when no customer is provided
        ref.read(addCustomerControllerProvider.notifier).resetToAddMode();

        // Clear form fields
        _firstCtrl.clear();
        _surCtrl.clear();
        _emailCtrl.clear();
        _mobileCtrl.clear();
        _homeCtrl.clear();
        _addressCtrl.clear();
        _birthday = null;
      }
    });
  }

  @override
  void dispose() {
    _firstCtrl.dispose();
    _surCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    _homeCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final x =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 40);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    ref.read(addCustomerControllerProvider.notifier).setPhoto(bytes);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => _birthday = picked);
  }

  @override
  Widget build(BuildContext context) {
    // Navigator.pop(context);
    final s = ref.watch(addCustomerControllerProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: LocaleText(s.isEditMode ? 'edit_customer' : 'add_customer'),
        centerTitle: true,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: kWhiteColor,
                disabledForegroundColor: kWhiteColor.withValues(alpha: 0.70),
                disabledBackgroundColor: kPrimaryColor.withValues(alpha: 0.5),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: s.isSaving
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) return;
                      final result = await ref
                          .read(addCustomerControllerProvider.notifier)
                          .submit(
                            context: context,
                            firstName: _firstCtrl.text.trim(),
                            surname: _surCtrl.text.trim(),
                            email: _emailCtrl.text.trim(),
                            mobile: _mobileCtrl.text.trim().isEmpty
                                ? null
                                : _mobileCtrl.text.trim(),
                            homePhone: _homeCtrl.text.trim().isEmpty
                                ? null
                                : _homeCtrl.text.trim(),
                            address: _addressCtrl.text.trim().isEmpty
                                ? null
                                : _addressCtrl.text.trim(),
                            birthday: _birthday,
                          );
                      if (!mounted) return;
                      final ok = result is Map<String, dynamic> &&
                          result['isSuccessful'] == true;
                      if (ok) {
                        // If API returned customer data, add it to the global customers list
                        if (result['data'] is Map) {
                          final customerData = Map<String, dynamic>.from(
                              result['data'] as Map<dynamic, dynamic>);
                          // Check if customer already exists in the list
                          final existingIndex = customers.indexWhere(
                            (c) =>
                                c['customerId'] == customerData['customerId'],
                          );
                          if (existingIndex >= 0) {
                            // Update existing customer
                            customers[existingIndex] = customerData;
                          } else {
                            // Add new customer
                            customers.add(customerData);
                          }
                        }
                        // Show success message (use API message if available)
                        final successMsg = result['message'] != null
                            ? result['message'].toString()
                            : Locales.string(
                                context, 'customer_saved_successfully');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(successMsg),
                            backgroundColor: kGreenColor,
                          ),
                        );
                        // Navigate back with true to trigger refresh
                        Navigator.pop(context, true);
                      } else {
                        final msg = (result is Map<String, dynamic> &&
                                result['message'] != null)
                            ? result['message'].toString()
                            : Locales.string(context, 'customer_not_saved');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(msg),
                            backgroundColor: kRedColor,
                          ),
                        );
                      }
                    },
              icon: s.isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: kWhiteColor,
                      ),
                    )
                  : const Icon(CupertinoIcons.check_mark_circled_solid),
              label: LocaleText(
                s.isEditMode ? 'update' : 'save',
                style: textNormalWhiteStyle.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
      body: AbsorbPointer(
        absorbing: s.isSaving,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              // Avatar + Quick toggles
              _AvatarPicker(
                onPick: _pickImage,
                bytes: s.photo,
                onClear: () => ref
                    .read(addCustomerControllerProvider.notifier)
                    .setPhoto(null),
              ),
              const SizedBox(height: 16),
              _Section(
                title: Locales.string(context, 'basic_information'),
                isDark: isDark,
                theme: theme,
                child: Column(
                  children: [
                    _LabeledField(
                      icon: CupertinoIcons.person_fill,
                      hint: Locales.string(context, 'first_name'),
                      controller: _firstCtrl,
                      isDark: isDark,
                      theme: theme,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? Locales.string(context, 'required')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _LabeledField(
                      icon: CupertinoIcons.person,
                      hint: Locales.string(context, 'surname'),
                      controller: _surCtrl,
                      isDark: isDark,
                      theme: theme,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? Locales.string(context, 'required')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _LabeledField(
                      icon: CupertinoIcons.envelope_fill,
                      hint: Locales.string(context, 'email'),
                      keyboardType: TextInputType.emailAddress,
                      controller: _emailCtrl,
                      isDark: isDark,
                      theme: theme,
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) {
                          return Locales.string(context, 'required');
                        }
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+').hasMatch(t)) {
                          return Locales.string(
                              context, 'invalid_email_format');
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),
              // More info toggle
              OutlinedButton.icon(
                onPressed: () => ref
                    .read(addCustomerControllerProvider.notifier)
                    .toggleMore(),
                icon: Icon(s.isMoreOpen
                    ? CupertinoIcons.chevron_up
                    : CupertinoIcons.chevron_down),
                label: LocaleText(
                  s.isMoreOpen ? 'less_info' : 'more_info',
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: !s.isMoreOpen
                    ? SizedBox.shrink(key: const ValueKey('collapsed'))
                    : Column(
                        key: const ValueKey('expanded'),
                        children: [
                          const SizedBox(height: 12),
                          _Section(
                            title: Locales.string(context, 'details'),
                            isDark: isDark,
                            theme: theme,
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _LabeledField(
                                        icon: CupertinoIcons.phone_fill,
                                        hint: Locales.string(
                                            context, 'mobile_phone'),
                                        keyboardType: TextInputType.phone,
                                        controller: _mobileCtrl,
                                        isDark: isDark,
                                        theme: theme,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _LabeledField(
                                        icon: CupertinoIcons.phone,
                                        hint: Locales.string(
                                            context, 'home_phone'),
                                        keyboardType: TextInputType.phone,
                                        controller: _homeCtrl,
                                        isDark: isDark,
                                        theme: theme,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _LabeledField(
                                  icon: CupertinoIcons.location_solid,
                                  hint: Locales.string(context, 'address'),
                                  controller: _addressCtrl,
                                  maxLines: 2,
                                  isDark: isDark,
                                  theme: theme,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _DateField(
                                        hint: _birthday == null
                                            ? Locales.string(
                                                context, 'birth_day')
                                            : _birthday!
                                                .toIso8601String()
                                                .substring(0, 10),
                                        onTap: _pickDate,
                                        isDark: isDark,
                                        theme: theme,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _GenderChips(
                                        value: s.gender,
                                        onChanged: (g) => ref
                                            .read(addCustomerControllerProvider
                                                .notifier)
                                            .setGender(g),
                                        isDark: isDark,
                                        theme: theme,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _CompanySwitch(
                                  value: s.isCompany,
                                  onChanged: (v) => ref
                                      .read(addCustomerControllerProvider
                                          .notifier)
                                      .setCompany(v),
                                  isDark: isDark,
                                  theme: theme,
                                ),
                              ],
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

// ——— UI Helpers ———
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    required this.isDark,
    required this.theme,
  });
  final String title;
  final Widget child;
  final bool isDark;
  final ThemeData theme;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : kWhiteColor,
        borderRadius: appSurfaceRadius,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? kBlackColor.withValues(alpha: 0.3)
                : const Color(0x11000000),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isDark
                  ? theme.textTheme.bodyMedium?.color
                  : const Color(0xFF6A6F7A),
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.icon,
    required this.hint,
    required this.controller,
    required this.isDark,
    required this.theme,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
  });
  final IconData icon;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      maxLines: maxLines,
      style: TextStyle(
        color: isDark ? theme.textTheme.bodyLarge?.color : kBlackColor,
      ),
      decoration: InputDecoration(
        prefixIcon: Icon(
          icon,
          color: isDark
              ? theme.textTheme.bodyMedium?.color
              : const Color(0xFF6A6F7A),
        ),
        hintText: hint,
        hintStyle: TextStyle(
          color: isDark
              ? theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5)
              : kGreyColor.withValues(alpha: 0.6),
        ),
        filled: true,
        fillColor: isDark
            ? theme.scaffoldBackgroundColor.withValues(alpha: 0.5)
            : const Color(0xFFF4F6FA),
        border: OutlineInputBorder(
          borderRadius: appSurfaceRadius,
          borderSide: BorderSide.none,
        ),
        contentPadding:
            EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.hint,
    required this.onTap,
    required this.isDark,
    required this.theme,
  });
  final String hint;
  final VoidCallback onTap;
  final bool isDark;
  final ThemeData theme;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: kTransparentColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: appSurfaceRadius,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: isDark
                ? theme.scaffoldBackgroundColor.withValues(alpha: 0.5)
                : const Color(0xFFF4F6FA),
            borderRadius: appSurfaceRadius,
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(
                CupertinoIcons.calendar,
                color: isDark
                    ? theme.textTheme.bodyMedium?.color
                    : const Color(0xFF6A6F7A),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hint,
                  style: TextStyle(
                    color: isDark
                        ? theme.textTheme.bodyMedium?.color
                        : const Color(0xFF6A6F7A),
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

class _GenderChips extends StatelessWidget {
  const _GenderChips({
    required this.value,
    required this.onChanged,
    required this.isDark,
    required this.theme,
  });
  final int value; // 1 male, 0 female
  final ValueChanged<int> onChanged;
  final bool isDark;
  final ThemeData theme;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ChoiceChip(
            label: Text(
              Locales.string(context, 'male'),
              style: TextStyle(
                color: value == 1 && isDark
                    ? kWhiteColor
                    : value == 1
                        ? kWhiteColor
                        : isDark
                            ? theme.textTheme.bodyLarge?.color
                            : kBlackColor,
              ),
            ),
            selected: value == 1,
            onSelected: (_) => onChanged(1),
            selectedColor: kPrimaryColor,
            backgroundColor: isDark
                ? theme.scaffoldBackgroundColor.withValues(alpha: 0.5)
                : kGreyColor.withValues(alpha: 0.2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ChoiceChip(
            label: Text(
              Locales.string(context, 'female'),
              style: TextStyle(
                color: value == 0 && isDark
                    ? kWhiteColor
                    : value == 0
                        ? kWhiteColor
                        : isDark
                            ? theme.textTheme.bodyLarge?.color
                            : kBlackColor,
              ),
            ),
            selected: value == 0,
            onSelected: (_) => onChanged(0),
            selectedColor: kPrimaryColor,
            backgroundColor: isDark
                ? theme.scaffoldBackgroundColor.withValues(alpha: 0.5)
                : kGreyColor.withValues(alpha: 0.2),
          ),
        ),
      ],
    );
  }
}

class _CompanySwitch extends StatelessWidget {
  const _CompanySwitch({
    required this.value,
    required this.onChanged,
    required this.isDark,
    required this.theme,
  });
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDark;
  final ThemeData theme;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          CupertinoIcons.briefcase_fill,
          size: 18,
          color: isDark
              ? theme.textTheme.bodyMedium?.color
              : const Color(0xFF6A6F7A),
        ),
        const SizedBox(width: 8),
        Text(
          Locales.string(context, 'is_company'),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isDark ? theme.textTheme.bodyLarge?.color : kBlackColor,
          ),
        ),
        const Spacer(),
        Switch.adaptive(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker(
      {required this.onPick, required this.onClear, required this.bytes});
  final VoidCallback onPick;
  final VoidCallback onClear;
  final Uint8List? bytes;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 44,
            backgroundImage: bytes != null ? MemoryImage(bytes!) : null,
            child: bytes == null
                ? const Icon(CupertinoIcons.person_crop_circle_fill, size: 48)
                : null,
          ),
          Positioned(
            bottom: -6,
            right: -6,
            child: Row(
              children: [
                _SmallFab(
                    icon: CupertinoIcons.photo_on_rectangle, onTap: onPick),
                const SizedBox(width: 6),
                if (bytes != null)
                  _SmallFab(icon: CupertinoIcons.delete, onTap: onClear),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _SmallFab extends StatelessWidget {
  const _SmallFab({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: kBlackColor.withValues(alpha: 0.87),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(kPaddingSmall),
          child: Icon(icon, color: kWhiteColor, size: 18),
        ),
      ),
    );
  }
}
