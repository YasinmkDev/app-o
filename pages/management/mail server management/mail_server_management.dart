import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/repositories/mail_server/mail_server_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../management_responsive.dart';
import 'add_or_edit_mail_server.dart';

class MailServerManagementPage extends ConsumerStatefulWidget {
  const MailServerManagementPage({Key? key}) : super(key: key);

  @override
  ConsumerState<MailServerManagementPage> createState() =>
      _MailServerManagementPageState();
}

class _MailServerManagementPageState
    extends ConsumerState<MailServerManagementPage> {
  bool _isLoading = false;
  final MailServerRepository _repository = MailServerRepository();
  List<Map<String, dynamic>> _mailServers = [];

  @override
  void initState() {
    super.initState();
    _loadMailServers();
  }

  Future<void> _loadMailServers() async {
    setState(() => _isLoading = true);
    try {
      final branchIdValue = signedBranch?['branchId'] ?? branchId;
      if (branchIdValue == null || branchIdValue.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('please_select_a_branch'),
              backgroundColor: kRedColor,
            ),
          );
        }
        return;
      }

      final result = await _repository.getAllByBranchId(
        branchId: branchIdValue.toString(),
      );
      setState(() {
        _mailServers = List<Map<String, dynamic>>.from(result);
      });
    } catch (e) {
      await LogService()
          .log('ERROR', 'Load mail servers', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_loading_mail_servers'),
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

  Future<void> _deleteMailServer(Map<String, dynamic> mailServer) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('delete_mail_server'),
        content: Text(
            '${Locales.string(context, 'are_you_sure_you_want_to_delete_this_mail_server')} ${mailServer['mailServerName'] ?? Locales.string(context, 'this_mail_server')}?'),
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
      final mailServerId = mailServer['mailServerId'];
      if (mailServerId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('invalid_mail_server_id'),
              backgroundColor: kRedColor,
            ),
          );
        }
        return;
      }
      final result = await _repository.delete(mailServerId.toString());
      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('mail_server_deleted_successfully'),
              backgroundColor: kGreenColor,
            ),
          );
          _loadMailServers();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(
                  result['message'] ?? 'failed_to_delete_mail_server'),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Delete mail server', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_deleting_mail_server'),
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

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          //  Custom App Bar
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: kTransparentColor,
            leading: Container(
              margin: EdgeInsets.all(kPaddingSmall),
              decoration: BoxDecoration(
                color: isDark
                    ? kGreyColor.withValues(alpha: 0.8).withValues(alpha: 0.8)
                    : kWhiteColor.withValues(alpha: 0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: isDark ? kWhiteColor : kTextColor,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Container(
                margin: EdgeInsets.all(kPaddingSmall),
                decoration: BoxDecoration(
                  color: isDark
                      ? kGreyColor.withValues(alpha: 0.8).withValues(alpha: 0.8)
                      : kWhiteColor.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: kBlackColor.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.refresh,
                    color: isDark ? kWhiteColor : kTextColor,
                  ),
                  onPressed: _loadMailServers,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                      Theme.of(context).colorScheme.surface,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Decorative circles
                    Positioned(
                      top: -50,
                      right: -50,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kPrimaryColor.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -30,
                      left: -30,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kPrimaryColor.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    // Content
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(kPaddingMedium),
                            decoration: BoxDecoration(
                              color: kPrimaryColor.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.email_outlined,
                              size: 48,
                              color: kPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: LocaleText(
                              'mail_server_management',
                              style: TextStyle(
                                fontSize:
                                    managementHeroTitleFontSize(context),
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Content
          SliverToBoxAdapter(
            child: _isLoading
                ? const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(child: CupertinoActivityIndicator()),
                  )
                : _mailServers.isEmpty
                    ? Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.email_outlined,
                                size: 64,
                                color: kGreyColor.withValues(alpha: 0.4),
                              ),
                              const SizedBox(height: 16),
                              const LocaleText(
                                'no_mail_servers_found',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: kGreyColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadMailServers,
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.all(kPaddingMedium),
                          itemCount: _mailServers.length,
                          itemBuilder: (context, index) {
                            final mailServer = _mailServers[index];
                            return _MailServerCard(
                              mailServer: mailServer,
                              onEdit: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddOrEditMailServerPage(
                                        mailServer: mailServer),
                                  ),
                                );
                                if (result == true) {
                                  _loadMailServers();
                                }
                              },
                              onDelete: () => _deleteMailServer(mailServer),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: managementIsCompactLayout(context)
          ? FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddOrEditMailServerPage(),
                  ),
                );
                if (result == true) {
                  _loadMailServers();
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
                    builder: (_) => const AddOrEditMailServerPage(),
                  ),
                );
                if (result == true) {
                  _loadMailServers();
                }
              },
              icon: const Icon(Icons.add),
              label: const LocaleText('create_mail_server'),
              backgroundColor: kPrimaryColor,
            ),
    );
  }
}

class _MailServerCard extends StatelessWidget {
  final Map<String, dynamic> mailServer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MailServerCard({
    required this.mailServer,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withValues(alpha: 0.1),
                      borderRadius: appSurfaceRadius,
                    ),
                    child: Icon(
                      Icons.email,
                      color: kPrimaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                mailServer['mailServerName'] ?? '',
                                style: TextStyle(
                                  fontSize: managementCardTitleFontSize(
                                      context),
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? theme.textTheme.titleLarge?.color
                                      : kTextColor,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (mailServer['defaultAccount'] == true) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: kPaddingSmall, vertical: 4),
                                decoration: BoxDecoration(
                                  color: kGreenColor.withValues(alpha: 0.2),
                                  borderRadius: appSurfaceRadius,
                                  border: Border.all(
                                      color: kGreenColor, width: 1),
                                ),
                                child: Text(
                                  'Default',
                                  style: TextStyle(
                                    fontSize: textSmallStyle.fontSize,
                                    fontWeight: FontWeight.bold,
                                    color: kGreenColor,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (mailServer['emailServer'] != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            mailServer['emailServer'],
                            style: TextStyle(
                              fontSize: 14,
                              color: kGreyColor.withValues(alpha: 0.6),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (mailServer['emailSender'] != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            mailServer['emailSender'],
                            style: TextStyle(
                              fontSize: 12,
                              color: kGreyColor.withValues(alpha: 0.5),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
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
