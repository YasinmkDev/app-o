import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/customer.dart';
import 'package:resturantpos/repositories/customer_repository.dart' as repo;
import 'package:uuid/uuid.dart';

class CustomerInfoPage extends StatefulWidget {
  const CustomerInfoPage({super.key});

  @override
  State<CustomerInfoPage> createState() => _CustomerInfoPageState();
}

class _CustomerInfoPageState extends State<CustomerInfoPage> {
  final TextEditingController txtFirstName = TextEditingController();
  final TextEditingController txtSurname = TextEditingController();
  final TextEditingController txtEmail = TextEditingController();
  final TextEditingController txtMobilePhone = TextEditingController();
  final TextEditingController txtHomePhone = TextEditingController();
  final TextEditingController txtAddress = TextEditingController();
  final TextEditingController txtSearch = TextEditingController();
  bool isSaving = false;
  bool isMoreOpen = false;
  int gender = 1; // 1 male, 0 female
  bool isCompany = false;
  DateTime? birthday;
  List<Map<String, dynamic>> filteredCustomers = [];

  bool _shouldDisableWalkingCustomer() {
    final showCustomerSelectionMethode =
        getLocalAdministrationByName(showCustomerSelectionMethodeKey);
    final noRetailCustomerSale =
        getLocalAdministrationByName(noRetailCustomerSaleKey);

    // If ShowCustomerSelectionMethode is 3 and NoRetailCustomerSale is true,
    // disable walking customer option
    if (showCustomerSelectionMethode != null &&
        showCustomerSelectionMethode["administrationValue"] == "3" &&
        noRetailCustomerSale != null &&
        noRetailCustomerSale["administrationValue"] == "true") {
      return true;
    }
    return false;
  }

  bool _isCustomerSelectionRequired() {
    final showCustomerSelectionMethode =
        getLocalAdministrationByName(showCustomerSelectionMethodeKey);
    final noRetailCustomerSale =
        getLocalAdministrationByName(noRetailCustomerSaleKey);

    // If ShowCustomerSelectionMethode is 3 and NoRetailCustomerSale is true,
    // customer selection is required
    if (showCustomerSelectionMethode != null &&
        showCustomerSelectionMethode["administrationValue"] == "3" &&
        noRetailCustomerSale != null &&
        noRetailCustomerSale["administrationValue"] == "true") {
      return true;
    }
    return false;
  }

  Customer _buildCustomerFromMap(Map<String, dynamic> source) {
    final normalized = Map<String, dynamic>.from(source);
    normalized['customerId'] = normalized['customerId'] ??
        normalized['customer_id'] ??
        const Uuid().v4();
    return Customer.fromJson(normalized);
  }

  @override
  void initState() {
    super.initState();
    // Only active customers at page start (isActive == true)
    filteredCustomers = customers
        .where((c) => c['isActive'] == true || c['is_active'] == true)
        .cast<Map<String, dynamic>>()
        .toList();
    txtSearch.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    txtFirstName.dispose();
    txtSurname.dispose();
    txtEmail.dispose();
    txtMobilePhone.dispose();
    txtHomePhone.dispose();
    txtAddress.dispose();
    txtSearch.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final q = txtSearch.text.trim().toLowerCase();
    final activeCustomers = customers
        .where((c) => c['isActive'] == true || c['is_active'] == true)
        .cast<Map<String, dynamic>>()
        .toList();
    if (q.isEmpty) {
      setState(() => filteredCustomers = activeCustomers);
      return;
    }
    final list = activeCustomers.where((c) {
      final firstName = (c['firstName'] ??
              c['firstname'] ??
              c['customerName'] ??
              c['name'] ??
              '')
          .toString()
          .toLowerCase();
      final surname =
          (c['surname'] ?? c['lastName'] ?? '').toString().toLowerCase();
      final fullName =
          [firstName, surname].where((e) => e.isNotEmpty).join(' ');
      final p = (c['phone'] ?? '').toString().toLowerCase();
      final e = (c['email'] ?? '').toString().toLowerCase();
      final mobile = (c['contactMobilePhone'] ?? c['contact_mobilephone'] ?? '')
          .toString()
          .toLowerCase();
      final code = (c['customerNo'] ?? '').toString().toLowerCase();
      return fullName.contains(q) ||
          firstName.contains(q) ||
          surname.contains(q) ||
          p.contains(q) ||
          e.contains(q) ||
          mobile.contains(q) ||
          code.contains(q);
    }).toList();
    setState(() => filteredCustomers = list);
  }

  Future<void> _useWalkingCustomer() async {
    Map<String, dynamic>? walking = customers
        .cast<Map<String, dynamic>>()
        .firstWhere(
            (c) =>
                (c['customerId'] ?? c['customer_id'] ?? '').toString() ==
                walkingCustomerId,
            orElse: () => <String, dynamic>{});
    if (walking.isEmpty) {
      walking = {
        'customerId': walkingCustomerId,
        'firstName': walkingCustomerName,
        'surname': '',
        'email': '',
        'contactMobilePhone': '',
        'contactHomePhone': '',
        'isCompany': false,
        'isActive': true,
      };
    }
    selectedCustomerForNewOrder = walking;
    selectedCustomer = _buildCustomerFromMap(walking);
    if (!mounted) return;
    Navigator.pop(context, selectedCustomerForNewOrder);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => birthday = picked);
  }

  Future<void> _saveCustomer() async {
    if (isSaving) return;
    final firstName = txtFirstName.text.trim();
    final surname = txtSurname.text.trim();
    final email = txtEmail.text.trim();

    if (firstName.isEmpty) {
      showErrorSnackBar(
          context, Locales.string(context, 'please_enter_customer_name'));
      return;
    }

    setState(() => isSaving = true);
    try {
      final uuid = const Uuid().v4();
      final currentTimestamp = DateTime.now().toIso8601String();
      final employeeId =
          signedUser?.employeeId ?? "00000000-0000-0000-0000-000000000000";
      final branchIdValue = branchId.isNotEmpty
          ? branchId
          : "00000000-0000-0000-0000-000000000000";
      final companyId =
          signedBranch?["companyId"] ?? "00000000-0000-0000-0000-000000000000";

      final newCustomerPayload = {
        'customerId': uuid,
        'employeeId': employeeId,
        'companyId': companyId,
        'branchId': branchIdValue,
        'customerType': "00000000-0000-0000-0000-000000000000",
        'birthDay': birthday != null ? birthday!.toIso8601String() : null,
        'customerNo': null,
        'title': null,
        'bankName': null,
        'bankAccount': null,
        'firstName': firstName,
        'surname': surname,
        'address':
            txtAddress.text.trim().isEmpty ? null : txtAddress.text.trim(),
        'stateAddress': null,
        'cityAddress': null,
        'isCompany': isCompany,
        'isActive': true,
        'postalCodeAddress': null,
        'email': email.isEmpty ? null : email,
        'profession': null,
        'contactHomePhone':
            txtHomePhone.text.trim().isEmpty ? null : txtHomePhone.text.trim(),
        'contactOfficePhone': null,
        'contactMobilePhone': txtMobilePhone.text.trim().isEmpty
            ? null
            : txtMobilePhone.text.trim(),
        'contactFaxPhone': null,
        'remark': null,
        'homeAddress': null,
        'nationality': null,
        'gender': gender,
        'photo': null,
        'username': null,
        'password': null,
        'createdBy': employeeId,
        'createdBranchId': branchIdValue,
        'createdCompanyId': companyId,
        'createdOn': currentTimestamp,
        'updatedBy': employeeId,
        'updatedBranchId': branchIdValue,
        'updatedOn': currentTimestamp,
        'customFields': {},
      };
      final result =
          await repo.CustomerRepository().addCustomer(newCustomerPayload);

      Map<String, dynamic>? created;
      bool ok = false;

      if (result is Map<String, dynamic>) {
        ok = result['isSuccessful'] == true;
        if (ok && result['data'] is Map) {
          // Get customer data from API response
          created = Map<String, dynamic>.from(
              result['data'] as Map<dynamic, dynamic>);
        }
      } else if (result is int) {
        ok = result == 200 || result == 201;
      }

      if (ok && created != null) {
        // Use the customer data from API response
        final customerData = created;
        // Check if customer already exists in the list
        final existingIndex = customers.indexWhere(
          (c) => c['customerId'] == customerData['customerId'],
        );
        if (existingIndex >= 0) {
          // Update existing customer
          customers[existingIndex] = customerData;
        } else {
          // Add new customer
          customers.add(customerData);
        }

        // Set selected customer from API response data
        selectedCustomerForNewOrder = customerData;
        selectedCustomer = _buildCustomerFromMap(customerData);

        setState(() {
          filteredCustomers = customers
              .where((c) => c['isActive'] == true || c['is_active'] == true)
              .cast<Map<String, dynamic>>()
              .toList();
        });

        if (!mounted) return;

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result is Map<String, dynamic> && result['message'] != null
                  ? result['message'].toString()
                  : Locales.string(context, 'customer_saved_successfully'),
            ),
            backgroundColor: kGreenColor,
          ),
        );

        Navigator.pop(context, selectedCustomerForNewOrder);
      } else {
        final errorMsg =
            (result is Map<String, dynamic> && result['message'] != null)
                ? result['message'].toString()
                : Locales.string(context, 'customer_not_saved');
        showErrorSnackBar(context, errorMsg);
      }
    } catch (e) {
      showErrorSnackBar(context, 'customer_not_saved');
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPhone = MediaQuery.of(context).size.width < 600;
    final disableWalking = _shouldDisableWalkingCustomer();
    final isRequired = _isCustomerSelectionRequired();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? Colors.white : kPrimaryColor;

    return WillPopScope(
      onWillPop: () async {
        // If customer selection is required, prevent going back without selecting
        if (isRequired) {
          showErrorSnackBar(
              context, Locales.string(context, 'please_select_a_customer'));
          return false;
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const LocaleText('customer_info'),
          automaticallyImplyLeading:
              !isRequired, // Hide back button if required
          actions: [
            if (!disableWalking)
              TextButton.icon(
                onPressed: _useWalkingCustomer,
                icon: Icon(Icons.directions_walk, color: accentColor),
                label: Text(Locales.string(context, 'use_walking'),
                    style: TextStyle(color: accentColor)),
              )
          ],
        ),
        body: Padding(
          padding: EdgeInsets.all(kPaddingMedium),
          child: LayoutBuilder(builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;
            // On wide layout the list fills the available card height; on narrow
            // it falls back to a fixed, scroll-friendly height.
            final listHeight = isWide
                ? (constraints.maxHeight - 150).clamp(280.0, 900.0)
                : 360.0;
            final form = _buildForm(context, isPhone);
            final search = _buildSearch(context, isPhone, listHeight);
            return isWide
                ? IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: search),
                        const SizedBox(width: 16),
                        Expanded(child: form),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                        children: [search, const SizedBox(height: 16), form]));
          }),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, bool isPhone) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fillColor = colorScheme.surfaceContainerHighest;
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      color: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: appSurfaceRadius),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LocaleText('create_customer',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface)),
              const SizedBox(height: 12),
              // Basic Info Section
              _buildSection(
                context,
                title: Locales.string(context, 'basic_information'),
                children: [
                  TextField(
                    controller: txtFirstName,
                    decoration: InputDecoration(
                      labelText: Locales.string(context, 'first_name'),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: colorScheme.outline),
                      ),
                      prefixIcon: Icon(Icons.person_outline,
                          color: colorScheme.onSurfaceVariant),
                      filled: true,
                      fillColor: fillColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: txtSurname,
                    decoration: InputDecoration(
                      labelText: Locales.string(context, 'surname'),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: colorScheme.outline),
                      ),
                      prefixIcon: Icon(Icons.person,
                          color: colorScheme.onSurfaceVariant),
                      filled: true,
                      fillColor: fillColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: txtEmail,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: Locales.string(context, 'email'),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: colorScheme.outline),
                      ),
                      prefixIcon: Icon(Icons.alternate_email,
                          color: colorScheme.onSurfaceVariant),
                      filled: true,
                      fillColor: fillColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // More info toggle
              OutlinedButton.icon(
                onPressed: () => setState(() => isMoreOpen = !isMoreOpen),
                icon: Icon(
                  isMoreOpen
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: isDark ? Colors.white : colorScheme.primary,
                ),
                label: Text(
                  Locales.string(
                    context,
                    isMoreOpen ? 'less_info' : 'more_info',
                  ),
                  style: TextStyle(
                      color: isDark ? Colors.white : colorScheme.primary),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.5)
                          : colorScheme.primary.withValues(alpha: 0.5)),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: !isMoreOpen
                    ? const SizedBox.shrink()
                    : Column(
                        key: const ValueKey('more'),
                        children: [
                          const SizedBox(height: 12),
                          _buildSection(
                            context,
                            title: Locales.string(
                                context, 'additional_information'),
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: txtMobilePhone,
                                      keyboardType: TextInputType.phone,
                                      decoration: InputDecoration(
                                        labelText: Locales.string(
                                            context, 'mobile_phone'),
                                        border: OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: colorScheme.outline)),
                                        prefixIcon: Icon(Icons.phone,
                                            color:
                                                colorScheme.onSurfaceVariant),
                                        filled: true,
                                        fillColor: fillColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: txtHomePhone,
                                      keyboardType: TextInputType.phone,
                                      decoration: InputDecoration(
                                        labelText: Locales.string(
                                            context, 'home_phone'),
                                        border: OutlineInputBorder(
                                            borderSide: BorderSide(
                                                color: colorScheme.outline)),
                                        prefixIcon: Icon(Icons.phone_outlined,
                                            color:
                                                colorScheme.onSurfaceVariant),
                                        filled: true,
                                        fillColor: fillColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: txtAddress,
                                maxLines: 2,
                                decoration: InputDecoration(
                                  labelText: Locales.string(context, 'address'),
                                  border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: colorScheme.outline)),
                                  prefixIcon: Icon(Icons.location_on,
                                      color: colorScheme.onSurfaceVariant),
                                  filled: true,
                                  fillColor: fillColor,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: _pickDate,
                                      borderRadius: appSurfaceRadius,
                                      child: Ink(
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: fillColor,
                                          borderRadius: appSurfaceRadius,
                                        ),
                                        child: Row(
                                          children: [
                                            const SizedBox(width: 12),
                                            Icon(Icons.calendar_today,
                                                color: colorScheme
                                                    .onSurfaceVariant),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                birthday == null
                                                    ? Locales.string(
                                                        context, 'birth_day')
                                                    : birthday!
                                                        .toIso8601String()
                                                        .substring(0, 10),
                                                style: TextStyle(
                                                    color: colorScheme
                                                        .onSurfaceVariant),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: ChoiceChip(
                                            label: Text(Locales.string(
                                                context, 'male')),
                                            selected: gender == 1,
                                            onSelected: (_) =>
                                                setState(() => gender = 1),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ChoiceChip(
                                            label: Text(Locales.string(
                                                context, 'female')),
                                            selected: gender == 0,
                                            onSelected: (_) =>
                                                setState(() => gender = 0),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(Icons.business,
                                      size: 18,
                                      color: colorScheme.onSurfaceVariant),
                                  const SizedBox(width: 8),
                                  Text(Locales.string(context, 'is_company'),
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: colorScheme.onSurface)),
                                  const Spacer(),
                                  Switch.adaptive(
                                    value: isCompany,
                                    onChanged: (v) =>
                                        setState(() => isCompany = v),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : _saveCustomer,
                  icon: isSaving
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: isDark
                                  ? Colors.black
                                  : colorScheme.onPrimary),
                        )
                      : Icon(Icons.save_outlined,
                          color: isDark ? Colors.black : colorScheme.onPrimary),
                  label: Text(
                      isSaving
                          ? Locales.string(context, 'saving')
                          : Locales.string(context, 'save_and_continue'),
                      style: TextStyle(
                          color:
                              isDark ? Colors.black : colorScheme.onPrimary)),
                  style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isDark ? Colors.white : colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context,
      {required String title, required List<Widget> children}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(kPaddingMedium),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: appSurfaceRadius,
        boxShadow: [
          BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurfaceVariant)),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  String _initialsFor(String firstName, String surname) {
    final f = firstName.trim();
    final s = surname.trim();
    final buffer = StringBuffer();
    if (f.isNotEmpty) buffer.write(f[0]);
    if (s.isNotEmpty) buffer.write(s[0]);
    return buffer.toString().toUpperCase();
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasQuery = txtSearch.text.trim().isNotEmpty;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasQuery ? Icons.search_off : Icons.people_outline,
            size: 48,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(height: kPaddingSmall),
          Text(
            Locales.string(
                context, hasQuery ? 'no_customers_found' : 'no_customers'),
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch(BuildContext context, bool isPhone, double listHeight) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      color: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: appSurfaceRadius),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: LocaleText('search_existing_customers',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: kPaddingSmall, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: appSurfaceRadius,
                  ),
                  child: Text(
                    '${filteredCustomers.length}',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: txtSearch,
              decoration: InputDecoration(
                labelText:
                    Locales.string(context, 'search_name_phone_or_email'),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
                prefixIcon:
                    Icon(Icons.search, color: colorScheme.onSurfaceVariant),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: listHeight,
              child: filteredCustomers.isEmpty
                  ? _buildEmptyState(context)
                  : ListView.separated(
                      itemCount: filteredCustomers.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final c = filteredCustomers[i];
                        // Get firstName and surname
                        final firstName = (c['firstName'] ??
                                c['firstname'] ??
                                c['customerName'] ??
                                c['name'] ??
                                '')
                            .toString()
                            .trim();
                        final surname = (c['surname'] ?? c['lastName'] ?? '')
                            .toString()
                            .trim();
                        final fullName = [firstName, surname]
                            .where((e) => e.isNotEmpty)
                            .join(' ');
                        final title = fullName.isNotEmpty
                            ? fullName
                            : (c['customerNo'] ?? '—').toString();

                        // Get phone and email - prioritize phone
                        final phone = (c['contactMobilePhone'] ??
                                c['contact_mobilephone'] ??
                                c['phone'] ??
                                '')
                            .toString()
                            .trim();
                        final email = (c['email'] ?? '').toString().trim();
                        final subtitleParts = <String>[];
                        if (phone.isNotEmpty) subtitleParts.add(phone);
                        if (email.isNotEmpty) subtitleParts.add(email);
                        final subtitle = subtitleParts.join(' • ');

                        final initials = _initialsFor(firstName, surname);
                        return ListTile(
                          leading: CircleAvatar(
                              backgroundColor:
                                  isDark ? Colors.white : colorScheme.primary,
                              foregroundColor:
                                  isDark ? Colors.black : colorScheme.onPrimary,
                              child: initials.isEmpty
                                  ? const Icon(Icons.person)
                                  : Text(initials,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700))),
                          title: Text(title,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(subtitle.isEmpty ? '—' : subtitle,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            selectedCustomerForNewOrder = c;
                            selectedCustomer = _buildCustomerFromMap(c);
                            Navigator.pop(context, c);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
