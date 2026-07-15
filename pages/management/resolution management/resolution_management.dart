import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/repositories/resolution/resolution_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../management_responsive.dart';
import 'add_or_edit_resolution.dart';

class ResolutionManagementPage extends ConsumerStatefulWidget {
  const ResolutionManagementPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ResolutionManagementPage> createState() =>
      _ResolutionManagementPageState();
}

class _ResolutionManagementPageState
    extends ConsumerState<ResolutionManagementPage> {
  bool _isLoading = false;
  final ResolutionRepository _repository = ResolutionRepository();
  List<Map<String, dynamic>> _resolutions = [];

  @override
  void initState() {
    super.initState();
    _loadResolutions();
  }

  Future<void> _loadResolutions() async {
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

      final result = await _repository.getAllByBranch(
        branchId: branchIdValue.toString(),
      );
      setState(() {
        _resolutions = List<Map<String, dynamic>>.from(result);
      });
    } catch (e) {
      await LogService()
          .log('ERROR', 'Load resolutions', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_loading_resolutions'),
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

  Future<void> _deleteResolution(Map<String, dynamic> resolution) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('delete_resolution'),
        content: Text(
            '${Locales.string(context, 'are_you_sure_you_want_to_delete_this_resolution')} ${resolution['resolutionName'] ?? Locales.string(context, 'this_resolution')}?'),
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
      final resolutionId = resolution['resolutionId'];
      if (resolutionId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('invalid_resolution_id'),
              backgroundColor: kRedColor,
            ),
          );
        }
        return;
      }
      final result = await _repository.delete(resolutionId.toString());
      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('resolution_deleted_successfully'),
              backgroundColor: kGreenColor,
            ),
          );
          _loadResolutions();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(
                  result['message'] ?? 'failed_to_delete_resolution'),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Delete resolution', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_deleting_resolution'),
            backgroundColor: kRedColor,
          ),
        );
      }
    }
  }

  String _getResolutionTypeText(int? type) {
    switch (type) {
      case 0:
        return Locales.string(context, 'invoice');
      case 1:
        return Locales.string(context, 'credit_note');
      default:
        return '-';
    }
  }

  String _getApplicabilityText(int? applicability) {
    switch (applicability) {
      case 0:
        return Locales.string(context, 'paper');
      case 1:
        return Locales.string(context, 'electronic');
      case 2:
        return Locales.string(context, 'paper_and_electronic');
      default:
        return '-';
    }
  }

  String _getRequestTypeText(int? requestType) {
    switch (requestType) {
      case 0:
        return Locales.string(context, 'disabled');
      case 1:
        return Locales.string(context, 'authorized');
      default:
        return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      floatingActionButton: managementIsCompactLayout(context)
          ? FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddOrEditResolutionPage(),
                  ),
                );
                if (result == true) {
                  _loadResolutions();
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
                    builder: (_) => const AddOrEditResolutionPage(),
                  ),
                );
                if (result == true) {
                  _loadResolutions();
                }
              },
              icon: const Icon(Icons.add),
              label: const LocaleText('add_resolution'),
              backgroundColor: kPrimaryColor,
            ),
      body: CustomScrollView(
        slivers: [
          // Custom App Bar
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
                  onPressed: _loadResolutions,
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
                              Icons.description_outlined,
                              size: 48,
                              color: kPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: LocaleText(
                              'resolution_management',
                              style: TextStyle(
                                fontSize:
                                    managementHeroTitleFontSize(context),
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                                shadows: [
                                  Shadow(
                                    offset: Offset(0, 2),
                                    blurRadius: 4,
                                    color: kTransparentColor,
                                  ),
                                ],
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
                : _resolutions.isEmpty
                    ? Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.description_outlined,
                                size: 64,
                                color: kGreyColor.withValues(alpha: 0.4),
                              ),
                              const SizedBox(height: 16),
                              LocaleText(
                                'no_resolutions_found',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: kGreyColor.withValues(alpha: 0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadResolutions,
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.all(kPaddingMedium),
                          itemCount: _resolutions.length,
                          itemBuilder: (context, index) {
                            final resolution = _resolutions[index];
                            return Card(
                              margin: EdgeInsets.only(bottom: 16),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: appSurfaceRadius,
                              ),
                              child: InkWell(
                                onTap: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddOrEditResolutionPage(
                                        resolution: resolution,
                                      ),
                                    ),
                                  );
                                  if (result == true) {
                                    _loadResolutions();
                                  }
                                },
                                borderRadius: appSurfaceRadius,
                                child: Padding(
                                  padding: EdgeInsets.all(kPaddingMedium),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  resolution[
                                                          'resolutionName'] ??
                                                      '-',
                                                  style: TextStyle(
                                                    fontSize:
                                                        managementCardTitleFontSize(
                                                            context),
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '${Locales.string(context, 'resolution_number')}: ${resolution['resolutionNumber'] ?? '-'}',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: kGreyColor.withValues(alpha: 0.6),
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Material(
                                            color: kTransparentColor,
                                            child: InkWell(
                                              onTap: () async {
                                                final result =
                                                    await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        AddOrEditResolutionPage(
                                                      resolution: resolution,
                                                    ),
                                                  ),
                                                );
                                                if (result == true) {
                                                  _loadResolutions();
                                                }
                                              },
                                              borderRadius:
                                                  appSurfaceRadius,
                                              child: Container(
                                                padding:
                                                    EdgeInsets.all(kPaddingSmall),
                                                child: Icon(
                                                  Icons.edit,
                                                  color: kBlueColor,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Material(
                                            color: kTransparentColor,
                                            child: InkWell(
                                              onTap: () =>
                                                  _deleteResolution(resolution),
                                              borderRadius:
                                                  appSurfaceRadius,
                                              child: Container(
                                                padding:
                                                    EdgeInsets.all(kPaddingSmall),
                                                child: Icon(
                                                  Icons.delete,
                                                  color: kRedColor,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 16,
                                        runSpacing: 8,
                                        children: [
                                          _buildInfoChip(
                                            context,
                                            Locales.string(
                                                context, 'resolution_type'),
                                            _getResolutionTypeText(
                                                resolution['resolutionType']),
                                            kBlueColor,
                                          ),
                                          _buildInfoChip(
                                            context,
                                            Locales.string(
                                                context, 'applicability'),
                                            _getApplicabilityText(resolution[
                                                'resolutionApplicability']),
                                            kGreenColor,
                                          ),
                                          _buildInfoChip(
                                            context,
                                            Locales.string(
                                                context, 'request_type'),
                                            _getRequestTypeText(
                                                resolution['requestType']),
                                            resolution['requestType'] == 1
                                                ? kGreenColor
                                                : kOrangeColor,
                                          ),
                                          if (resolution['receiptSeries'] !=
                                              null)
                                            _buildInfoChip(
                                              context,
                                              Locales.string(context, 'series'),
                                              resolution['receiptSeries']
                                                  .toString(),
                                              kPrimaryColor,
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${Locales.string(context, 'start_number')}: ${resolution['startNo'] ?? '-'}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: kGreyColor.withValues(alpha: 0.7),
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              '${Locales.string(context, 'end_number')}: ${resolution['endNo'] ?? '-'}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: kGreyColor.withValues(alpha: 0.7),
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (resolution['startDate'] != null ||
                                          resolution['endDate'] != null)
                                        const SizedBox(height: 8),
                                      if (resolution['startDate'] != null ||
                                          resolution['endDate'] != null)
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${Locales.string(context, 'start_date')}: ${_formatDate(resolution['startDate'])}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: kGreyColor.withValues(alpha: 0.7),
                                                ),
                                                maxLines: 2,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                '${Locales.string(context, 'end_date')}: ${_formatDate(resolution['endDate'])}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: kGreyColor.withValues(alpha: 0.7),
                                                ),
                                                maxLines: 2,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    final maxW = MediaQuery.sizeOf(context).width - 48;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxW.clamp(120, 560)),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: appSurfaceRadius,
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(
          '$label: $value',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      final dateTime =
          date is DateTime ? date : DateTime.tryParse(date.toString());
      if (dateTime == null) return '-';
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } catch (e) {
      return '-';
    }
  }
}
