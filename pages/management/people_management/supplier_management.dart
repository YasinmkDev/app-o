import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../models/supplier.dart';
import '../../../repositories/supplier_repository.dart';
import '../../../services/log_service.dart';
import '../management_responsive.dart';
import 'add_or_edit_supplier.dart';

class SupplierManagementPage extends StatefulWidget {
  const SupplierManagementPage({super.key});

  @override
  State<SupplierManagementPage> createState() => _SupplierManagementPageState();
}

class _SupplierManagementPageState extends State<SupplierManagementPage> {
  final SupplierRepository _repository = SupplierRepository();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  bool _isDeleting = false;
  List<Supplier> _suppliers = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
    _searchController.addListener(() {
      final next = _searchController.text.trim();
      if (next == _query) return;
      setState(() => _query = next);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSuppliers() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final list = await _repository.getAllByBranch();
      final mapped = <Supplier>[];
      for (final e in list) {
        if (e is Map) {
          mapped.add(Supplier.fromMap(Map<String, dynamic>.from(e)));
        }
      }
      if (!mounted) return;
      setState(() => _suppliers = mapped);
    } catch (e) {
      await LogService()
          .log('ERROR', 'Load suppliers', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_loading_suppliers'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Supplier> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _suppliers;
    return _suppliers.where((s) {
      return (s.name ?? '').toLowerCase().contains(q) ||
          (s.contactPerson ?? '').toLowerCase().contains(q) ||
          (s.email ?? '').toLowerCase().contains(q) ||
          (s.contactMobilephone ?? '').toLowerCase().contains(q) ||
          (s.title ?? '').toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _openCreate() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddOrEditSupplierPage()),
    );
    if (ok == true) _loadSuppliers();
  }

  Future<void> _openEdit(Supplier s) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddOrEditSupplierPage(supplier: s)),
    );
    if (ok == true) _loadSuppliers();
  }

  Future<void> _deleteSupplier(Supplier s) async {
    if (_isDeleting) return;
    final id = s.contactId?.toString().trim() ?? '';
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocaleText('invalid_supplier_id'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    final name = (s.name ?? '').trim();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('delete_supplier'),
        content: Text(
          '${Locales.string(context, 'are_you_sure_you_want_to_delete_this_supplier')} ${name.isEmpty ? Locales.string(context, 'this_supplier') : name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const LocaleText('cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: kRedColor),
            child: const LocaleText('delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isDeleting = true);
    try {
      final res = await _repository.delete(id);
      final ok = res['isSuccessful'] == true;
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('supplier_deleted_successfully'),
            backgroundColor: kGreenColor,
          ),
        );
        _loadSuppliers();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(res['message'] ?? 'failed_to_delete_supplier'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Delete supplier', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error_deleting_supplier'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final compact = managementIsCompactLayout(context);
    final titleColor = isDark ? theme.textTheme.titleLarge?.color : kTextColor;

    final list = _filtered;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          'supplier_management',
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
            tooltip: Locales.string(context, 'refresh'),
            icon: Icon(
              Icons.refresh,
              color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            ),
            onPressed: _loadSuppliers,
          ),
          if (!compact) ...[
            const SizedBox(width: 8),
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: ElevatedButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const LocaleText('create_supplier'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: kWhiteColor,
                  padding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      floatingActionButton: compact
          ? FloatingActionButton.extended(
              heroTag: 'supplier_create',
              backgroundColor: kPrimaryColor,
              foregroundColor: kWhiteColor,
              onPressed: _openCreate,
              icon: const Icon(Icons.add),
              label: const LocaleText('create_supplier'),
            )
              .animate()
              .fadeIn(duration: 320.ms, curve: Curves.easeOutCubic)
              .slideY(
                  begin: 0.22,
                  end: 0,
                  duration: 420.ms,
                  curve: Curves.easeOutCubic)
              .scale(
                  duration: 420.ms,
                  begin: const Offset(0.9, 0.9),
                  curve: Curves.easeOutBack)
          : null,
      body: _isLoading
          ? const Center(child: CupertinoActivityIndicator())
          : RefreshIndicator(
              onRefresh: _loadSuppliers,
              child: ListView(
                padding: EdgeInsets.all(kPaddingMedium),
                children: [
                  _SupplierSearchBar(
                    controller: _searchController,
                    onClear: () => _searchController.clear(),
                  ),
                  const SizedBox(height: 12),
                  if (list.isEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 58,
                              color: theme.hintColor.withValues(alpha: 0.7),
                            ),
                            const SizedBox(height: 10),
                            const LocaleText(
                              'no_suppliers_found',
                              style:
                                  TextStyle(fontSize: 16, color: kGreyColor),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...list.map(
                      (s) => Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: _SupplierCard(
                          supplier: s,
                          onEdit: () => _openEdit(s),
                          onDelete: () => _deleteSupplier(s),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _SupplierSearchBar extends StatelessWidget {
  const _SupplierSearchBar({
    required this.controller,
    required this.onClear,
  });

  final TextEditingController controller;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: Locales.string(context, 'search'),
          prefixIcon: const Icon(Icons.search),
          suffixIcon: controller.text.trim().isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: onClear,
                ),
          filled: true,
          fillColor: kWhiteColor.withValues(alpha: 0.06),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: kGreyColor.withValues(alpha: 0.4)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: kGreyColor.withValues(alpha: 0.4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: kPrimaryColor, width: 1.2),
          ),
        ),
      ),
    );
  }
}

class _SupplierCard extends StatelessWidget {
  const _SupplierCard({
    required this.supplier,
    required this.onEdit,
    required this.onDelete,
  });

  final Supplier supplier;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final name = (supplier.name ?? '').trim();
    final person = (supplier.contactPerson ?? '').trim();
    final email = (supplier.email ?? '').trim();
    final mobile = (supplier.contactMobilephone ?? '').trim();

    Widget kv(String labelKey, String value) {
      if (value.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: Text(
                Locales.string(context, labelKey),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              flex: 7,
              child: Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: cs.primary.withValues(alpha: 0.12),
                    ),
                    child:
                        Icon(Icons.storefront_outlined, color: cs.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name.isEmpty
                          ? Locales.string(context, 'this_supplier')
                          : name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: Locales.string(context, 'edit'),
                        onPressed: onEdit,
                        icon: Icon(Icons.edit, color: cs.primary, size: 20),
                      ),
                      IconButton(
                        tooltip: Locales.string(context, 'delete'),
                        onPressed: onDelete,
                        icon:
                            const Icon(Icons.delete, color: kRedColor, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
              kv('contact_person', person),
              kv('email', email),
              kv('phone', mobile),
            ],
          ),
        ),
      ),
    );
  }
}
