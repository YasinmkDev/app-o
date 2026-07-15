import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/cashtrays/cashtray_repository.dart';
import 'package:resturantpos/services/log_service.dart';

import '../management_responsive.dart';
import 'add_or_edit_cash_tray.dart';

class CashTrayManagementPage extends ConsumerStatefulWidget {
  const CashTrayManagementPage({Key? key}) : super(key: key);

  @override
  ConsumerState<CashTrayManagementPage> createState() =>
      _CashTrayManagementPageState();
}

class _CashTrayManagementPageState
    extends ConsumerState<CashTrayManagementPage> {
  bool _isLoading = false;
  final CashTrayRepository _repository = CashTrayRepository();

  @override
  void initState() {
    super.initState();
    _loadCashTrays();
  }

  Future<void> _loadCashTrays() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final result = await _repository.getAllCashTray();
      print(result);
      print("is the result from management");
      if (!mounted) return;
      cashTrays.clear();
      // Ensure proper type casting - filter out invalid items
      if (result.isNotEmpty) {
        final validCashTrays = result
            .where((item) => item is Map<String, dynamic>)
            .map((item) => item as Map<String, dynamic>)
            .toList();
        cashTrays.addAll(validCashTrays);
      }
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Load cash trays', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error_loading_cash_trays'),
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

  Future<void> _deleteCashTray(Map<String, dynamic> cashTray) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('delete_cash_tray'),
        content: Text(
            '${Locales.string(context, 'are_you_sure_you_want_to_delete_this_cash_tray')} ${cashTray['name'] ?? Locales.string(context, 'this_cash_tray')}?'),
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
      final cashTrayId = cashTray['cashTrayId']?.toString();
      if (cashTrayId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('invalid_cash_tray_id'),
              backgroundColor: kRedColor,
            ),
          );
        }
        return;
      }
      final result = await _repository.deleteCashTray(cashTrayId);
      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('cash_tray_deleted_successfully'),
              backgroundColor: kGreenColor,
            ),
          );
          _loadCashTrays();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  LocaleText(result['message'] ?? 'failed_to_delete_cash_tray'),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Delete cash tray', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const LocaleText('error_deleting_cash_tray'),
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
          'cash_tray_management',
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
            onPressed: _loadCashTrays,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : RefreshIndicator(
              onRefresh: _loadCashTrays,
              child: cashTrays.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.point_of_sale,
                            size: 64,
                            color: kGreyColor.withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: 16),
                          LocaleText(
                            'no_cash_trays_found',
                            style: TextStyle(
                              fontSize: 18,
                              color: kGreyColor.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(kPaddingMedium),
                      itemCount: cashTrays.length,
                      itemBuilder: (context, index) {
                        final cashTray =
                            cashTrays[index] as Map<String, dynamic>;
                        return Card(
                          elevation: 2,
                          margin: EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: appSurfaceRadius,
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: kPaddingMedium, vertical: kPaddingSmall),
                            title: Text(
                              cashTray['name'] ?? 'Unnamed Cash Tray',
                              style: TextStyle(
                                fontSize:
                                    managementCardTitleFontSize(context),
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (cashTray['serialNumber'] != null)
                                  Text(
                                    '${Locales.string(context, 'serial_number')}: ${cashTray['serialNumber']}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: kGreyColor.withValues(alpha: 0.6),
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: kPaddingSmall, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: (cashTray['isActive'] == true)
                                            ? kGreenColor
                                            : kRedColor,
                                        borderRadius: appSurfaceRadius,
                                      ),
                                      child: Text(
                                        (cashTray['isActive'] == true)
                                            ? Locales.string(context, 'active')
                                            : Locales.string(
                                                context, 'inactive'),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: (cashTray['isActive'] == true)
                                              ? kGreenColor
                                              : kRedColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  color: kPrimaryColor,
                                  onPressed: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddOrEditCashTrayPage(
                                          cashTray: cashTray,
                                        ),
                                      ),
                                    );
                                    if (result == true) {
                                      _loadCashTrays();
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  color: kRedColor,
                                  onPressed: () => _deleteCashTray(cashTray),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddOrEditCashTrayPage(),
            ),
          );
          if (result == true) {
            _loadCashTrays();
          }
        },
        backgroundColor: kPrimaryColor,
        child: const Icon(Icons.add, color: kWhiteColor),
      ),
    );
  }
}
