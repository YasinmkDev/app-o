import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/repositories/company_repository.dart';
import 'package:resturantpos/services/log_service.dart';

import '../management_responsive.dart';
import 'add_or_edit_company.dart';

Uint8List? _decodeCompanyLogoBytes(dynamic raw) {
  if (raw == null) return null;
  final s = raw.toString().trim();
  if (s.isEmpty) return null;
  try {
    final cleaned = s.contains(',') ? s.split(',').last.trim() : s;
    if (cleaned.isEmpty) return null;
    return base64Decode(cleaned);
  } catch (_) {
    return null;
  }
}

class CompanyManagementPage extends ConsumerStatefulWidget {
  const CompanyManagementPage({Key? key}) : super(key: key);

  @override
  ConsumerState<CompanyManagementPage> createState() =>
      _CompanyManagementPageState();
}

class _CompanyManagementPageState extends ConsumerState<CompanyManagementPage> {
  bool _isLoading = false;
  final CompanyRepository _repository = CompanyRepository();
  List<Map<String, dynamic>> _companies = [];

  @override
  void initState() {
    super.initState();
    _loadCompanies();
  }

  Future<void> _loadCompanies() async {
    setState(() => _isLoading = true);
    try {
      final result = await _repository.getAllCompanies();
      if (result != null) {
        _companies = List<Map<String, dynamic>>.from(result);
        setState(() {});
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Load companies', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error_loading_companies'),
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

  Future<void> _deleteCompany(Map<String, dynamic> company) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('delete_company'),
        content: Text(
            '${Locales.string(context, 'are_you_sure_you_want_to_delete_this_company')} ${company['companyName'] ?? Locales.string(context, 'this_company')}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const LocaleText('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: kRedColor),
            child: const LocaleText('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final companyId = company['companyId'];
      if (companyId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('invalid_company_id'),
              backgroundColor: kRedColor,
            ),
          );
        }
        return;
      }
      final result = await _repository.deleteCompany(companyId.toString());
      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('company_deleted_successfully'),
              backgroundColor: kGreenColor,
            ),
          );
          _loadCompanies();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  LocaleText(result['message'] ?? 'failed_to_delete_company'),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Delete company', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error_deleting_company'),
            backgroundColor: kRedColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor =
        isDark ? theme.textTheme.titleLarge?.color : kTextColor;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          'company_management',
          style: managementAppBarTitleStyle(context, color: titleColor),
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
        actions: [
          IconButton(
            icon: Icon(
              Icons.refresh,
              color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            ),
            onPressed: _loadCompanies,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : _companies.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.business_outlined,
                        size: 64,
                        color: kGreyColor.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 16),
                      const LocaleText(
                        'no_companies_found',
                        style: TextStyle(
                          fontSize: 18,
                          color: kGreyColor,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadCompanies,
                  child: ListView.builder(
                    padding: EdgeInsets.all(kPaddingMedium),
                    itemCount: _companies.length,
                    itemBuilder: (context, index) {
                      final company = _companies[index];
                      return _CompanyCard(
                        company: company,
                        onEdit: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AddOrEditCompanyPage(company: company),
                            ),
                          );
                          if (result == true) {
                            _loadCompanies();
                          }
                        },
                        onDelete: () => _deleteCompany(company),
                      );
                    },
                  ),
                ),
      floatingActionButton: managementIsCompactLayout(context)
          ? FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddOrEditCompanyPage(),
                  ),
                );
                if (result == true) {
                  _loadCompanies();
                }
              },
              backgroundColor: kPrimaryColor,
              child: const Icon(Icons.add, color: kWhiteColor),
            )
          : FloatingActionButton.extended(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddOrEditCompanyPage(),
                  ),
                );
                if (result == true) {
                  _loadCompanies();
                }
              },
              icon: const Icon(Icons.add),
              label: const LocaleText('create_company'),
              backgroundColor: kPrimaryColor,
            ),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  final Map<String, dynamic> company;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CompanyCard({
    required this.company,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: appSurfaceRadius,
      ),
      child: InkWell(
        onTap: onEdit,
        borderRadius: appSurfaceRadius,
        child: Padding(
          padding: EdgeInsets.all(kPaddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _CompanyLogoAvatar(company: company),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          company['companyName'] ?? '',
                          style: TextStyle(
                            fontSize:
                                managementCardTitleFontSize(context),
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? theme.textTheme.titleLarge?.color
                                : kTextColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (company['companyPhone'] != null) ...[
                          const SizedBox(height: 4),
                          managementLabeledIconLine(
                            icon: Icons.phone,
                            text: company['companyPhone'].toString(),
                            textStyle: TextStyle(
                              fontSize: 14,
                              color: kGreyColor.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                        if (company['companyEmail'] != null) ...[
                          const SizedBox(height: 4),
                          managementLabeledIconLine(
                            icon: Icons.email,
                            text: company['companyEmail'].toString(),
                            textStyle: TextStyle(
                              fontSize: 14,
                              color: kGreyColor.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: isDark
                          ? theme.textTheme.titleLarge?.color
                          : kTextColor,
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEdit();
                      } else if (value == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit, size: 20),
                            const SizedBox(width: 8),
                            LocaleText('edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete,
                                size: 20, color: kRedColor),
                            const SizedBox(width: 8),
                            LocaleText('delete',
                                style: const TextStyle(color: kRedColor)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompanyLogoAvatar extends StatelessWidget {
  const _CompanyLogoAvatar({required this.company});

  final Map<String, dynamic> company;

  static const double _size = 48;

  @override
  Widget build(BuildContext context) {
    final bytes = _decodeCompanyLogoBytes(company['logo']);

    return ClipRRect(
      borderRadius: appSurfaceRadius,
      child: Container(
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          color: kPrimaryColor.withValues(alpha: 0.12),
          borderRadius: appSurfaceRadius,
        ),
        child: bytes != null && bytes.isNotEmpty
            ? Image.memory(
                bytes,
                fit: BoxFit.cover,
                width: _size,
                height: _size,
                gaplessPlayback: true,
                errorBuilder: (_, __, ___) => _fallbackIcon(),
              )
            : _fallbackIcon(),
      ),
    );
  }

  Widget _fallbackIcon() {
    return Center(
      child: Icon(
        Icons.business,
        color: kPrimaryColor,
        size: 26,
      ),
    );
  }
}
