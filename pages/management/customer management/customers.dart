import 'dart:convert';
import 'package:resturantpos/constants.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/customer.dart';
import 'package:resturantpos/pages/management/customer%20management/add_or_edit_customer.dart';
import 'package:resturantpos/repositories/customer_repository.dart';

import '../../../constants.dart';
import '../../../global/global_data.dart';

class CustomersPage extends ConsumerStatefulWidget {
  const CustomersPage({Key? key}) : super(key: key);

  @override
  ConsumerState<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends ConsumerState<CustomersPage> {
  String branchId = "00000000-0000-0000-0000-000000000000";
  String searchQuery = '';
  List<Map<String, dynamic>> filteredCustomers = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    branchId = provider.Provider.of<GlobalData>(context, listen: false)
        .branch["branchId"];
    // Only active customers at page start (isActive == true)
    filteredCustomers = customers
        .where((c) => c['isActive'] == true || c['is_active'] == true)
        .cast<Map<String, dynamic>>()
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCustomers() {
    // Only active customers (isActive == true), then apply search
    final allCustomers = customers
        .where((c) => c['isActive'] == true || c['is_active'] == true)
        .cast<Map<String, dynamic>>()
        .toList();
    if (searchQuery.trim().isEmpty) {
      filteredCustomers = allCustomers;
      return;
    }
    final q = searchQuery.trim().toLowerCase();
    filteredCustomers = allCustomers.where((c) {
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final totalCount = filteredCustomers.length;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              stretch: true,
              elevation: 0,
              backgroundColor: colorScheme.surface,
              surfaceTintColor: kTransparentColor,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded,
                    color: colorScheme.onSurface, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
              actions: [
                IconButton(
                  onPressed: _isRefreshing ? null : () => _refreshCustomers(),
                  icon: _isRefreshing
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.onSurface,
                          ),
                        )
                      : Icon(Icons.refresh_rounded,
                          color: colorScheme.onSurface, size: 22),
                ),
                const SizedBox(width: 4),
              ],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: EdgeInsets.zero,
                centerTitle: false,
                title: null,
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              colorScheme.surface,
                              colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                            ]
                          : [
                              colorScheme.surface,
                              colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                            ],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 56, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LocaleText(
                            'customers',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  borderRadius: appSurfaceRadius,
                                  color: colorScheme.primaryContainer
                                      .withValues(alpha: 0.6),
                                  border: Border.all(
                                    color: colorScheme.primary
                                        .withValues(alpha: 0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.people_rounded,
                                        size: 18, color: colorScheme.primary),
                                    const SizedBox(width: 8),
                                    Text(
                                      '$totalCount ${Locales.string(context, totalCount == 1 ? 'customer' : 'customers')}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Material(
                            color: kTransparentColor,
                            child: TextField(
                              controller: _searchController,
                              onChanged: (value) {
                                setState(() {
                                  searchQuery = value;
                                  _filterCustomers();
                                });
                              },
                              style: TextStyle(
                                fontSize: 14,
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: Locales.string(
                                    context, 'search_customers_hint'),
                                hintStyle: TextStyle(
                                  fontSize: 13,
                                  color: colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.8),
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  size: 22,
                                  color: colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.8),
                                ),
                                suffixIcon: searchQuery.isNotEmpty
                                    ? IconButton(
                                        onPressed: () {
                                          setState(() {
                                            searchQuery = '';
                                            _searchController.clear();
                                            _filterCustomers();
                                          });
                                        },
                                        icon: Icon(
                                          Icons.clear_rounded,
                                          size: 20,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      )
                                    : null,
                                filled: true,
                                fillColor: colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.6),
                                border: OutlineInputBorder(
                                  borderRadius: appSurfaceRadius,
                                  borderSide: BorderSide(
                                    color: colorScheme.outline
                                        .withValues(alpha: 0.2),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: appSurfaceRadius,
                                  borderSide: BorderSide(
                                    color: colorScheme.outline
                                        .withValues(alpha: 0.2),
                                  ),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ];
        },
        body: _buildCustomersList(theme, isDark),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            CupertinoPageRoute(builder: (_) => const AddOrEditCustomerPage()),
          ).then((_) => _refreshCustomers());
        },
        backgroundColor: colorScheme.primary,
        icon: Icon(Icons.person_add_rounded, color: colorScheme.onPrimary),
        label: LocaleText(
          'add_customer',
          style: TextStyle(
              color: colorScheme.onPrimary, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildCustomersList(ThemeData theme, bool isDark) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: kPaddingMedium),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : kWhiteColor,
        borderRadius: appSurfaceRadius,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? kBlackColor.withValues(alpha: 0.2)
                : kGreyColor.withValues(alpha: 0.08),
            spreadRadius: 0,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: filteredCustomers.isEmpty
          ? _buildEmptyState(theme, isDark)
          : ListView.builder(
              padding: EdgeInsets.all(kPaddingMedium),
              itemCount: filteredCustomers.length,
              itemBuilder: (context, index) {
                final customer = filteredCustomers[index];
                return _buildCustomerCard(customer, index, theme, isDark);
              },
            ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            searchQuery.isNotEmpty ? Icons.search_off : Icons.people_outline,
            size: 80,
            color:
                isDark ? theme.textTheme.bodyMedium?.color : kGreyColor.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          LocaleText(
            searchQuery.isNotEmpty
                ? 'no_results_found'
                : 'no_customers_found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            Locales.string(
              context,
              searchQuery.isNotEmpty
                  ? 'try_adjusting_your_search_terms'
                  : 'add_your_first_customer_to_get_started',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color:
                  isDark ? theme.textTheme.bodyMedium?.color : kGreyColor.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(
      Map<String, dynamic> customer, int index, ThemeData theme, bool isDark) {
    final firstNameStr =
        (customer['firstName'] ?? customer['firstname'] ?? '').toString();
    final surnameStr = (customer['surname'] ?? '').toString();
    final nameInitials =
        '${firstNameStr.isNotEmpty ? firstNameStr[0] : ''}${surnameStr.isNotEmpty ? surnameStr[0] : ''}';

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? theme.scaffoldBackgroundColor : kGreyColor.withValues(alpha: 0.05),
        borderRadius: appSurfaceRadius,
        border:
            Border.all(color: isDark ? theme.dividerColor : kGreyColor.withValues(alpha: 0.2)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: () => _showCustomerDetails(customer),
          child: Padding(
            padding: EdgeInsets.all(kPaddingMedium),
            child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
            backgroundImage:
                customer['photo'] != null && customer['photo'].isNotEmpty
                    ? MemoryImage(base64Decode(customer['photo']))
                    : null,
            child: customer['photo'] == null || customer['photo'].isEmpty
                ? Text(
                    nameInitials,
                    style: TextStyle(
                      color: kPrimaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$firstNameStr $surnameStr'.trim(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color:
                        isDark ? theme.textTheme.titleLarge?.color : kTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                if (customer['email'] != null && customer['email'].isNotEmpty)
                  Text(
                    customer['email'],
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark
                          ? theme.textTheme.bodyMedium?.color
                          : kGreyColor.withValues(alpha: 0.6),
                    ),
                  ),
                if (customer['contact_mobilephone'] != null &&
                    customer['contact_mobilephone'].isNotEmpty)
                  Text(
                    customer['contact_mobilephone'],
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark
                          ? theme.textTheme.bodyMedium?.color
                          : kGreyColor.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: kTransparentColor,
                child: InkWell(
                  onTap: () => _editCustomer(customer),
                  borderRadius: appSurfaceRadius,
                  child: Container(
                    padding: EdgeInsets.all(kPaddingSmall),
                    child: Icon(Icons.edit, color: kBlueColor, size: 20),
                  ),
                ),
              ),
              Material(
                color: kTransparentColor,
                child: InkWell(
                  onTap: () => _deleteCustomer(customer, index),
                  borderRadius: appSurfaceRadius,
                  child: Container(
                    padding: EdgeInsets.all(kPaddingSmall),
                    child: Icon(Icons.delete, color: kRedColor, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCustomerDetails(Map<String, dynamic> customer) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    final firstNameStr =
        (customer['firstName'] ?? customer['firstname'] ?? '').toString();
    final surnameStr = (customer['surname'] ?? '').toString();
    final fullName = '$firstNameStr $surnameStr'.trim();
    final nameInitials =
        '${firstNameStr.isNotEmpty ? firstNameStr[0] : ''}${surnameStr.isNotEmpty ? surnameStr[0] : ''}';

    String _val(List<String> keys) {
      for (final key in keys) {
        final v = customer[key];
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString().trim();
        }
      }
      return '';
    }

    final email = _val(['email', 'Email']);
    final mobile =
        _val(['contactMobilePhone', 'contact_mobilephone', 'mobile', 'phone']);
    final homePhone =
        _val(['contactHomePhone', 'contact_homephone', 'homePhone']);
    final address = _val(['address', 'Address']);
    final company =
        _val(['company', 'companyName', 'company_name', 'businessName']);
    final birthDay = _val(['birthDay', 'birth_day', 'dob']);
    final username = _val(['username', 'userName']);
    final customerNo = _val(['customerNo', 'customer_no']);

    final photo = customer['photo'];
    final hasPhoto = photo != null && photo.toString().isNotEmpty;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kTransparentColor,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: isDark ? theme.cardColor : kWhiteColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: EdgeInsets.fromLTRB(20, 20, 20, 24),
                      children: [
                        Center(
                          child: CircleAvatar(
                            radius: 44,
                            backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
                            backgroundImage: hasPhoto
                                ? MemoryImage(base64Decode(photo.toString()))
                                : null,
                            child: !hasPhoto
                                ? Text(
                                    nameInitials,
                                    style: TextStyle(
                                      color: kPrimaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 28,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          fullName.isEmpty ? '-' : fullName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        if (company.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            company,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        _detailTile(
                            Icons.email_rounded, 'email', email, colorScheme),
                        _detailTile(Icons.phone_iphone_rounded, 'mobile',
                            mobile, colorScheme),
                        _detailTile(Icons.phone_rounded, 'home_phone',
                            homePhone, colorScheme),
                        _detailTile(Icons.location_on_rounded, 'address',
                            address, colorScheme),
                        _detailTile(Icons.cake_rounded, 'birthday', birthDay,
                            colorScheme),
                        _detailTile(Icons.badge_rounded, 'customer_no',
                            customerNo, colorScheme),
                        _detailTile(Icons.person_rounded, 'username', username,
                            colorScheme),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(sheetContext);
                                  _editCustomer(customer);
                                },
                                icon: const Icon(Icons.edit, size: 18),
                                label: LocaleText('edit'),
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: appSurfaceRadius),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailTile(
      IconData icon, String labelKey, String value, ColorScheme colorScheme) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(kPaddingSmall),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: colorScheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocaleText(
                  labelKey,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshCustomers() async {
    setState(() {
      _isRefreshing = true;
      searchQuery = '';
      _searchController.clear();
    });
    try {
      final data =
          await CustomerRepository().getAllCustomersByBranch(branchId);
      if (!mounted) return;
      customers
        ..clear()
        ..addAll(data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Locales.string(context, 'failed_to_refresh_customers')),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      _isRefreshing = false;
      if (mounted) {
        setState(_filterCustomers);
      }
    }
  }

  String? _customerIdFromMap(Map<String, dynamic> c) {
    final v = c['customerId'] ??
        c['customer_id'] ??
        c['CustomerId'] ??
        c['id'];
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  Future<bool> _deactivateCustomerOnServer(Map<String, dynamic> raw) async {
    final id = _customerIdFromMap(raw);
    if (id == null) return false;
    try {
      final model = Customer.fromJson(Map<String, dynamic>.from(raw));
      if (model.customerId.isEmpty) return false;
      final employeeId =
          signedUser?.employeeId ?? '00000000-0000-0000-0000-000000000000';
      final branch = branchId.isNotEmpty
          ? branchId
          : '00000000-0000-0000-0000-000000000000';
      final photoStr = model.photo is String
          ? model.photo as String
          : (model.photo?.toString() ?? '');
      final toUpdate = Customer(
        customerId: model.customerId,
        firstname: model.firstname,
        surname: model.surname,
        company: model.company,
        address: model.address,
        isCompany: model.isCompany,
        email: model.email,
        contactHomePhone: model.contactHomePhone,
        contactMobilePhone: model.contactMobilePhone,
        birthDay: model.birthDay,
        gender: model.gender,
        isActive: false,
        photo: photoStr,
        username: model.username,
        updatedBy: employeeId,
        updatedBranchId: branch,
        updatedOn: DateTime.now().toIso8601String(),
      );
      final response = await CustomerRepository().updateCustomer(toUpdate);
      if (response['isSuccessful'] == true) {
        customers.removeWhere((c) {
          if (c is! Map) return false;
          final m = Map<String, dynamic>.from(c);
          return _customerIdFromMap(m) == id;
        });
        return true;
      }
    } catch (_) {}
    return false;
  }

  void _editCustomer(Map<String, dynamic> customer) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => AddOrEditCustomerPage(customer: customer),
      ),
    ).then((_) => _refreshCustomers());
  }

  void _deleteCustomer(Map<String, dynamic> customer, int index) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? theme.dialogBackgroundColor : kWhiteColor,
        title: LocaleText(
          'delete_customer',
          style: TextStyle(
              color: isDark ? theme.textTheme.titleLarge?.color : kTextColor),
        ),
        content: LocaleText(
          'are_you_sure_you_want_to_delete_this_customer',
          style: TextStyle(
              color: isDark ? theme.textTheme.bodyLarge?.color : kTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: LocaleText('cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final messenger = ScaffoldMessenger.of(context);
              final ok = await _deactivateCustomerOnServer(customer);
              if (!mounted) return;
              setState(_filterCustomers);
              if (ok) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      Locales.string(
                          context, 'customer_deleted_successfully'),
                    ),
                    backgroundColor: kGreenColor,
                  ),
                );
              } else {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      Locales.string(context, 'failed_to_delete_customer'),
                    ),
                    backgroundColor: kRedColor,
                  ),
                );
              }
            },
            child: LocaleText('delete', style: TextStyle(color: kRedColor)),
          ),
        ],
      ),
    );
  }
}
