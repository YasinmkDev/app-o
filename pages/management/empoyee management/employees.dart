import 'dart:convert';
import 'package:resturantpos/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/management/empoyee%20management/add_or_edit_employee.dart';
import 'package:resturantpos/providers/employee_providers.dart';

import '../../../constants.dart';
import '../../../global/global_data.dart';

class EmployeesPage extends ConsumerStatefulWidget {
  const EmployeesPage({Key? key}) : super(key: key);

  @override
  ConsumerState<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends ConsumerState<EmployeesPage> {
  String branchId = "00000000-0000-0000-0000-000000000000";
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    branchId = provider.Provider.of<GlobalData>(context, listen: false)
        .branch["branchId"];
    // Load employees when the page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(employeesProvider.notifier).loadEmployees(branchId, context);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,

        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          'employees',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              _refreshEmployees();
            },
            icon: Icon(Icons.refresh,
                color: isDark ? theme.textTheme.titleLarge?.color : kTextColor),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatsCards(theme, isDark),
          Expanded(
            child: _buildEmployeesList(theme, isDark),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            CupertinoPageRoute(builder: (_) => const AddOrEditEmployee()),
          ).then((value) {
            _refreshEmployees();
          });
        },
        backgroundColor: kPrimaryColor,
        icon: const Icon(Icons.person_add, color: kWhiteColor),
        label: LocaleText(
          'add_employee',
          style:
              const TextStyle(color: kWhiteColor, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredEmployees {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return employees.cast<Map<String, dynamic>>();
    return employees.cast<Map<String, dynamic>>().where((e) {
      final name =
          ('${e['firstName'] ?? ''} ${e['surName'] ?? ''}').toLowerCase();
      final email = (e['email'] ?? '').toString().toLowerCase();
      final phone = (e['contactMobilePhone'] ?? '').toString().toLowerCase();
      return name.contains(q) || email.contains(q) || phone.contains(q);
    }).toList();
  }

  Widget _buildStatsCards(ThemeData theme, bool isDark) {
    return Container(
      padding: EdgeInsets.all(kPaddingMedium),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              Locales.string(context, 'total_employees'),
              employees.length.toString(),
              Icons.people,
              kPrimaryColor,
              theme,
              isDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              Locales.string(context, 'active'),
              employees.length.toString(),
              Icons.person,
              kGreenColor,
              theme,
              isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color,
      ThemeData theme, bool isDark) {
    return Container(
      padding: EdgeInsets.all(kPaddingMedium),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : kWhiteColor,
        borderRadius: appSurfaceRadius,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? kBlackColor.withValues(alpha: 0.3)
                : kGreyColor.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color:
                      isDark ? theme.textTheme.titleLarge?.color : kTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color:
                  isDark ? theme.textTheme.bodyMedium?.color : kGreyColor.withValues(alpha: 0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeesList(ThemeData theme, bool isDark) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: kPaddingMedium),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : kWhiteColor,
        borderRadius: appSurfaceRadius,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? kBlackColor.withValues(alpha: 0.3)
                : kGreyColor.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                color: isDark ? theme.textTheme.bodyLarge?.color : kTextColor,
              ),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: Locales.string(context, 'search_employees'),
                border: OutlineInputBorder(borderRadius: appSurfaceRadius),
                filled: true,
                fillColor: isDark
                    ? theme.scaffoldBackgroundColor.withValues(alpha: 0.35)
                    : const Color(0xFFF4F6FA),
                suffixIcon: searchQuery.trim().isEmpty
                    ? null
                    : IconButton(
                        tooltip: Locales.string(context, 'clear'),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => searchQuery = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
              onChanged: (value) => setState(() => searchQuery = value),
            ),
          ),
          Expanded(
            child: employees.isEmpty
                ? _buildEmptyState(theme, isDark)
                : _filteredEmployees.isEmpty
                    ? _buildNoResults(theme, isDark)
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: _filteredEmployees.length,
                        itemBuilder: (context, index) {
                          final employee = _filteredEmployees[index];
                          return _buildEmployeeCard(
                              employee, index, theme, isDark);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults(ThemeData theme, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color:
                isDark ? theme.textTheme.bodyMedium?.color : kGreyColor.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 12),
          const LocaleText(
            'no_results_found',
            style: TextStyle(fontSize: 16, color: kGreyColor),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color:
                isDark ? theme.textTheme.bodyMedium?.color : kGreyColor.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          LocaleText(
            'no_employees_found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            ),
          ),
          const SizedBox(height: 8),
          LocaleText(
            'add_your_first_employee_to_get_started',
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

  Widget _buildEmployeeCard(
      Map<String, dynamic> employee, int index, ThemeData theme, bool isDark) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(kPaddingMedium),
      decoration: BoxDecoration(
        color: isDark ? theme.scaffoldBackgroundColor : kGreyColor.withValues(alpha: 0.05),
        borderRadius: appSurfaceRadius,
        border:
            Border.all(color: isDark ? theme.dividerColor : kGreyColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
            backgroundImage:
                employee['photo'] != null && employee['photo'].isNotEmpty
                    ? MemoryImage(base64Decode(employee['photo']))
                    : null,
            child: employee['photo'] == null || employee['photo'].isEmpty
                ? Text(
                    '${employee['firstName']?[0] ?? ''}${employee['surName']?[0] ?? ''}',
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
                  '${employee['firstName'] ?? ''} ${employee['surName'] ?? ''}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color:
                        isDark ? theme.textTheme.titleLarge?.color : kTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                if (employee['email'] != null && employee['email'].isNotEmpty)
                  Text(
                    employee['email'],
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark
                          ? theme.textTheme.bodyMedium?.color
                          : kGreyColor.withValues(alpha: 0.6),
                    ),
                  ),
                if (employee['contactMobilePhone'] != null &&
                    employee['contactMobilePhone'].isNotEmpty)
                  Text(
                    employee['contactMobilePhone'],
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
              IconButton(
                onPressed: () => _editEmployee(employee),
                icon: Icon(Icons.edit, color: kBlueColor),
                tooltip: Locales.string(context, 'edit_employee'),
              ),
              IconButton(
                onPressed: () => _deleteEmployee(employee, index),
                icon: Icon(Icons.delete, color: kRedColor),
                tooltip: Locales.string(context, 'delete_employee'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _refreshEmployees() {
    ref.read(employeesProvider.notifier).refreshEmployees(branchId, context);
  }

  void _editEmployee(Map<String, dynamic> employee) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => AddOrEditEmployee(employee: employee),
      ),
    ).then((value) {
      _refreshEmployees();
    });
  }

  void _deleteEmployee(Map<String, dynamic> employee, int index) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? theme.dialogBackgroundColor : kWhiteColor,
        title: LocaleText(
          'delete_employee',
          style: TextStyle(
              color: isDark ? theme.textTheme.titleLarge?.color : kTextColor),
        ),
        content: LocaleText(
          'are_you_sure_you_want_to_delete_this_employee',
          style: TextStyle(
              color: isDark ? theme.textTheme.bodyLarge?.color : kTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const LocaleText('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                employees.removeAt(index);
              });
              Navigator.pop(context);
            },
            child: const LocaleText('Delete',
                style: TextStyle(color: kRedColor)),
          ),
        ],
      ),
    );
  }
}
