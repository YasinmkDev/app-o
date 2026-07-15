import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/branch_repository.dart';
import 'package:resturantpos/services/log_service.dart';

import '../management_responsive.dart';
import 'add_or_edit_branch.dart';

class BranchManagementPage extends ConsumerStatefulWidget {
  const BranchManagementPage({Key? key}) : super(key: key);

  @override
  ConsumerState<BranchManagementPage> createState() =>
      _BranchManagementPageState();
}

class _BranchManagementPageState extends ConsumerState<BranchManagementPage> {
  bool _isLoading = false;
  final BranchRepository _repository = BranchRepository();

  @override
  void initState() {
    super.initState();
    _loadBranches();
  }

  Future<void> _loadBranches() async {
    setState(() => _isLoading = true);
    try {
      final result = await _repository.getAllBranches();
      if (result != null) {
        branches.clear();
        branches.addAll(result);
        setState(() {});
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Load branches', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText('error_loading_branches'),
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

  Future<void> _deleteBranch(Map<String, dynamic> branch) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('delete_branch'),
        content: Text(
            '${Locales.string(context, 'do_you_want_to_delete_this_branch')} ${branch['name'] ?? Locales.string(context, 'this_branch')}?'),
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
      final result = await _repository.deleteBranch(branch['branchId']);
      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('branch_deleted_successfully'),
              backgroundColor: kGreenColor,
            ),
          );
          _loadBranches();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  LocaleText(result['message'] ?? 'failed_to_delete_branch'),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Delete branch', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error_deleting_branch'),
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
          'branch_management',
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
            onPressed: _loadBranches,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : branches.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.store_outlined,
                        size: 64,
                        color: kGreyColor.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 16),
                      LocaleText(
                        'no_branches_found',
                        style: TextStyle(
                          fontSize: 18,
                          color: kGreyColor.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadBranches,
                  child: ListView.builder(
                    padding: EdgeInsets.all(kPaddingMedium),
                    itemCount: branches.length,
                    itemBuilder: (context, index) {
                      final branch = branches[index] as Map<String, dynamic>;
                      return _BranchCard(
                        branch: branch,
                        onEdit: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AddOrEditBranchPage(branch: branch),
                            ),
                          );
                          if (result == true) {
                            _loadBranches();
                          }
                        },
                        onDelete: () => _deleteBranch(branch),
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
                    builder: (_) => const AddOrEditBranchPage(),
                  ),
                );
                if (result == true) {
                  _loadBranches();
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
                    builder: (_) => const AddOrEditBranchPage(),
                  ),
                );
                if (result == true) {
                  _loadBranches();
                }
              },
              icon: const Icon(Icons.add),
              label: const LocaleText('create_branch'),
              backgroundColor: kPrimaryColor,
            ),
    );
  }
}

class _BranchCard extends StatelessWidget {
  final Map<String, dynamic> branch;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BranchCard({
    required this.branch,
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
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withValues(alpha: 0.1),
                      borderRadius: appSurfaceRadius,
                    ),
                    child: Icon(
                      Icons.store,
                      color: kPrimaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          branch['name'] ?? '',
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
                        if (branch['branchPhone'] != null) ...[
                          const SizedBox(height: 4),
                          managementLabeledIconLine(
                            icon: Icons.phone,
                            text: branch['branchPhone'].toString(),
                            textStyle: TextStyle(
                              fontSize: 14,
                              color: kGreyColor.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                        if (branch['branchEmail'] != null) ...[
                          const SizedBox(height: 4),
                          managementLabeledIconLine(
                            icon: Icons.email,
                            text: branch['branchEmail'].toString(),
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
