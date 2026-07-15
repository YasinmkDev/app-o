import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:uuid/uuid.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../repositories/supplier_repository.dart';
import '../../services/purchase_order_service.dart';
import '../../services/log_service.dart';
import '../../utils.dart';
import 'item_purchase_page.dart';

class AddPurchaseOrderPage extends StatefulWidget {
  const AddPurchaseOrderPage({super.key});

  @override
  State<AddPurchaseOrderPage> createState() => _AddPurchaseOrderPageState();
}

class _AddPurchaseOrderPageState extends State<AddPurchaseOrderPage> {
  final _series = TextEditingController();
  final _externalNo = TextEditingController();
  final _quoteNo = TextEditingController();
  final _paidAmount = TextEditingController();
  final _comments = TextEditingController();

  final _supplierRepo = SupplierRepository();
  final _poService = PurchaseOrderService();

  List<Map<String, dynamic>> _suppliers = [];
  Map<String, dynamic>? _supplier;
  DateTime _date = DateTime.now();
  DateTime _due = DateTime.now().add(const Duration(days: 7));
  bool _isPaid = false;
  bool _isOpen = true;
  bool _loadingSuppliers = true;
  bool _saving = false;

  /// Field key → localized error (shown under inputs after failed submit).
  final Map<String, String> _fieldErrors = {};

  String _formatPoDateTime(DateTime d) {
    final day = Utils.formatDate(d);
    final t = TimeOfDay.fromDateTime(d).format(context);
    return '$day · $t';
  }

  InputDecoration _fieldDecoration(
    BuildContext context, {
    required String labelKey,
    String? errorKey,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final err = errorKey != null ? _fieldErrors[errorKey] : null;
    return InputDecoration(
      labelText: Locales.string(context, labelKey),
      errorText: err,
      border: OutlineInputBorder(borderRadius: appSurfaceRadius),
      enabledBorder: OutlineInputBorder(
        borderRadius: appSurfaceRadius,
        borderSide: BorderSide(
          color: err != null ? scheme.error : scheme.outline.withValues(alpha: 0.6),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: appSurfaceRadius,
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: appSurfaceRadius,
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: appSurfaceRadius,
        borderSide: BorderSide(color: scheme.error, width: 1.5),
      ),
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
    );
  }

  @override
  void initState() {
    super.initState();
    _paidAmount.text = '0';
    _series.addListener(() => setState(() => _fieldErrors.remove('series')));
    _externalNo.addListener(() => setState(() => _fieldErrors.remove('external')));
    _quoteNo.addListener(() => setState(() => _fieldErrors.remove('quote')));
    _paidAmount.addListener(() => setState(() => _fieldErrors.remove('paid')));
    _comments.addListener(() => setState(() {}));
    _loadSuppliers();
  }

  Future<void> _loadSuppliers() async {
    setState(() => _loadingSuppliers = true);
    try {
      final list = await _supplierRepo.getAll();
      if (!mounted) return;
      final maps = <Map<String, dynamic>>[];
      for (final e in list) {
        if (e is Map) maps.add(Map<String, dynamic>.from(e));
      }
      setState(() => _suppliers = maps);
    } catch (e) {
      await LogService()
          .log('ERROR', 'PO load suppliers', stackTrace: e.toString());
      if (mounted) showErrorSnackBar(context, e.toString());
    } finally {
      if (mounted) setState(() => _loadingSuppliers = false);
    }
  }

  @override
  void dispose() {
    _series.dispose();
    _externalNo.dispose();
    _quoteNo.dispose();
    _paidAmount.dispose();
    _comments.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool due}) async {
    setState(() {
      _fieldErrors.remove('date');
      _fieldErrors.remove('due');
    });
    final initial = due ? _due : _date;
    final d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    if (!mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (t == null) return;
    final next = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    setState(() {
      if (due) {
        _due = next;
      } else {
        _date = next;
      }
    });
  }

  bool _validate() {
    _fieldErrors.clear();
    final loc = (String key) => Locales.string(context, key);

    if (_supplier == null) {
      _fieldErrors['supplier'] = loc('select_supplier');
    }
    if (_series.text.trim().isEmpty) {
      _fieldErrors['series'] = loc('po_order_series_required');
    }
    if (_due.isBefore(_date)) {
      _fieldErrors['due'] = loc('po_due_before_order');
    }

    final ext = _externalNo.text.trim();
    if (ext.isNotEmpty && int.tryParse(ext) == null) {
      _fieldErrors['external'] = loc('po_invalid_integer');
    }
    final q = _quoteNo.text.trim();
    if (q.isNotEmpty && int.tryParse(q) == null) {
      _fieldErrors['quote'] = loc('po_invalid_integer');
    }
    final paid = _paidAmount.text.trim();
    if (paid.isNotEmpty) {
      final p = double.tryParse(paid);
      if (p == null) {
        _fieldErrors['paid'] = loc('po_invalid_amount');
      } else if (p < 0) {
        _fieldErrors['paid'] = loc('po_invalid_amount');
      }
    }

    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    if (branchIdValue == null || branchIdValue.toString().isEmpty) {
      _fieldErrors['branch'] = loc('please_select_a_branch');
    }

    return _fieldErrors.isEmpty;
  }

  Future<void> _submit() async {
    if (!_validate()) {
      setState(() {});
      return;
    }

    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    final companyId =
        signedBranch?['companyId'] ?? defaultCompany?['companyId'] ?? nullId;
    final contactId = (_supplier!['contactId'] ?? _supplier!['contact_id'])
            ?.toString() ??
        nullId;

    setState(() => _saving = true);
    try {
      final id = const Uuid().v4();
      final payload = <String, dynamic>{
        'purchaseOrderId': id,
        'contactId': contactId,
        'date': Utils.formatDateTimeToISO8601(_date),
        'dueDate': Utils.formatDateTimeToISO8601(_due),
        'isPaid': _isPaid,
        'isOpen': _isOpen,
        'isCancelled': false,
        'modifyByOtherUser': true,
        'totalOrder': 0,
        'discounts': 0,
        'extendedPrice': 0,
        'totalInWarehouse': 0,
        'totalOnRoad': 0,
        'tax': 0,
        'branchId': branchIdValue.toString(),
        'orderSeries': _series.text.trim(),
        'orderExternalNo': int.tryParse(_externalNo.text.trim()) ?? 0,
        'orderNo': 0,
        'poOrderBranchNo': 0,
        'orderStatusId': 0,
        'accountId': nullId,
        'quoteNo': int.tryParse(_quoteNo.text.trim()) ?? 0,
        'comments': _comments.text.trim(),
        'paidAmount': double.tryParse(_paidAmount.text.trim()) ?? 0,
        'createdCompanyId': companyId.toString(),
        'exchangeRate': 0,
        'changeMainPrice': false,
        'totalOrder2': 0,
        'extendedPrice2': 0,
        'tax2': 0,
        'recordNo': 0,
      };

      final res = await _poService.create(payload);
      if (!mounted) return;
      if (res['isSuccessful'] == true) {
        Map<String, dynamic> po = payload;
        final data = res['data'];
        if (data is Map) {
          po = Map<String, dynamic>.from(data);
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ItemPurchasePage(purchaseOrder: po),
          ),
        );
      } else {
        showErrorSnackBar(
            context, res['message']?.toString() ?? 'save_failed');
      }
    } catch (e) {
      await LogService().log('ERROR', 'PO create', stackTrace: e.toString());
      if (mounted) showErrorSnackBar(context, e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        backgroundColor: scheme.surface,
        surfaceTintColor: scheme.surfaceTint,
        foregroundColor: scheme.onSurface,
        iconTheme: IconThemeData(color: scheme.onSurface),
        title: Text(
          Locales.string(context, 'add_new_purchase_order'),
          style: theme.textTheme.titleLarge?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
        centerTitle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(appSurfaceRadiusValue + 4),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      body: _saving
          ? Center(
              child: CupertinoActivityIndicator(
                color: scheme.primary,
              ),
            )
          : Column(
              children: [
                if (_fieldErrors.containsKey('branch'))
                  MaterialBanner(
                    content: Text(
                      _fieldErrors['branch']!,
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                    backgroundColor: scheme.errorContainer,
                    actions: [
                      TextButton(
                        onPressed: () =>
                            setState(() => _fieldErrors.remove('branch')),
                        child: Text(Locales.string(context, 'ok')),
                      ),
                    ],
                  ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 32),
                    children: [
                      Text(
                        Locales.string(context, 'supplier_and_dates'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_loadingSuppliers)
                        Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CupertinoActivityIndicator(color: scheme.primary),
                          ),
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DropdownButtonFormField<String>(
                              decoration: _fieldDecoration(
                                context,
                                labelKey: 'select_supplier',
                                errorKey: 'supplier',
                              ),
                              items: _suppliers.map((s) {
                                final id = (s['contactId'] ?? s['contact_id'] ?? '')
                                    .toString();
                                final name =
                                    (s['name'] ?? s['contactPerson'] ?? id)
                                        .toString();
                                return DropdownMenuItem(value: id, child: Text(name));
                              }).toList(),
                              onChanged: (v) {
                                setState(() {
                                  _fieldErrors.remove('supplier');
                                  _supplier = null;
                                  if (v == null) return;
                                  for (final s in _suppliers) {
                                    if ((s['contactId'] ?? s['contact_id'])
                                            ?.toString() ==
                                        v) {
                                      _supplier = s;
                                      break;
                                    }
                                  }
                                });
                              },
                              initialValue: _supplier == null
                                  ? null
                                  : (_supplier!['contactId'] ??
                                          _supplier!['contact_id'])
                                      ?.toString(),
                            ),
                          ],
                        ),
                      const SizedBox(height: 8),
                      _DatePickRow(
                        label: Locales.string(context, 'please_select_date'),
                        value: _formatPoDateTime(_date),
                        icon: Icons.calendar_today_outlined,
                        onTap: () => _pickDate(due: false),
                      ),
                      const SizedBox(height: 8),
                      _DatePickRow(
                        label: Locales.string(context, 'please_select_due_date'),
                        value: _formatPoDateTime(_due),
                        icon: Icons.event_outlined,
                        hasError: _fieldErrors.containsKey('due'),
                        errorText: _fieldErrors['due'],
                        onTap: () => _pickDate(due: true),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        Locales.string(context, 'order_series'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _series,
                        textCapitalization: TextCapitalization.characters,
                        decoration: _fieldDecoration(
                          context,
                          labelKey: 'order_series',
                          errorKey: 'series',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _externalNo,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        decoration: _fieldDecoration(
                          context,
                          labelKey: 'order_external_no',
                          errorKey: 'external',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _quoteNo,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        decoration: _fieldDecoration(
                          context,
                          labelKey: 'quote_no',
                          errorKey: 'quote',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _paidAmount,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _fieldDecoration(
                          context,
                          labelKey: 'paid_amount',
                          errorKey: 'paid',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _comments,
                        minLines: 2,
                        maxLines: 4,
                        decoration: _fieldDecoration(
                          context,
                          labelKey: 'comments',
                          errorKey: null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(Locales.string(context, 'is_paid')),
                        value: _isPaid,
                        activeTrackColor: scheme.primary.withValues(alpha: 0.45),
                        thumbIcon: WidgetStateProperty.resolveWith(
                          (states) => Icon(
                            states.contains(WidgetState.selected)
                                ? Icons.check
                                : Icons.close,
                            size: 16,
                          ),
                        ),
                        onChanged: (v) => setState(() => _isPaid = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(Locales.string(context, 'is_open')),
                        value: _isOpen,
                        activeTrackColor: scheme.primary.withValues(alpha: 0.45),
                        thumbIcon: WidgetStateProperty.resolveWith(
                          (states) => Icon(
                            states.contains(WidgetState.selected)
                                ? Icons.check
                                : Icons.close,
                            size: 16,
                          ),
                        ),
                        onChanged: (v) => setState(() => _isOpen = v),
                      ),
                    ],
                  ),
                ),
                SafeArea(
                  minimum: EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: kPaddingMedium),
                        shape: RoundedRectangleBorder(
                          borderRadius: appButtonRadius,
                        ),
                      ),
                      onPressed: _submit,
                      child: const LocaleText('save'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _DatePickRow extends StatelessWidget {
  const _DatePickRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.hasError = false,
    this.errorText,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final bool hasError;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final borderColor =
        hasError ? scheme.error : scheme.outline.withValues(alpha: 0.55);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: scheme.surfaceContainerHighest,
          borderRadius: appSurfaceRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: appSurfaceRadius,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: appSurfaceRadius,
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          value,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Icon(icon, color: scheme.primary, size: 22),
                ],
              ),
            ),
          ),
        ),
        if (errorText != null && errorText!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(left: 12, top: 6),
            child: Text(
              errorText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
            ),
          ),
      ],
    );
  }
}
