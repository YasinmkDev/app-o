import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../constants.dart';
import '../../repositories/tax_repository.dart';
import 'tax_list_helpers.dart';

/// Tax picker by **tax id** (`/tax/GetAll`). Optional “no tax” uses [nullId].
///
/// Used by purchase orders and anywhere a simple id + percent callback is enough.
class TaxIdDropdownFormField extends StatefulWidget {
  const TaxIdDropdownFormField({
    super.key,
    required this.selectedTaxId,
    required this.onChanged,
  });

  final String? selectedTaxId;
  final void Function(String taxId, double taxPercent, String? taxName)
      onChanged;

  @override
  State<TaxIdDropdownFormField> createState() => _TaxIdDropdownFormFieldState();
}

class _TaxIdDropdownFormFieldState extends State<TaxIdDropdownFormField> {
  final _repo = TaxMeasureRepository();
  List<Map<String, dynamic>> _taxes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await _repo.getAllTaxes();
      final list = <Map<String, dynamic>>[];
      for (final e in raw) {
        if (e is Map) {
          list.add(Map<String, dynamic>.from(e));
        }
      }
      if (!mounted) return;
      setState(() => _taxes = list);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _effectiveValue() {
    final s = widget.selectedTaxId?.trim() ?? '';
    if (s.isEmpty || s == nullId) return nullId;
    return s;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (_error != null) {
      return Text(
        _error!,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    }

    final items = <DropdownMenuItem<String>>[
      DropdownMenuItem<String>(
        value: nullId,
        child: Text(Locales.string(context, 'no_tax')),
      ),
      ..._taxes.map((m) {
        final id = TaxListHelpers.taxIdOf(m);
        if (id.isEmpty) return null;
        final name = TaxListHelpers.nameOf(m);
        final pct = TaxListHelpers.percentOf(m);
        return DropdownMenuItem<String>(
          value: id,
          child: Text(
            '${name.isEmpty ? id : name} (${pct.toStringAsFixed(2)}%)',
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).whereType<DropdownMenuItem<String>>(),
    ];

    final v = _effectiveValue();
    final hasValue = items.any((e) => e.value == v);
    final value = hasValue ? v : nullId;

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: value,
            decoration: InputDecoration(
              labelText: Locales.string(context, 'select_tax'),
              border: const OutlineInputBorder(),
            ),
            items: items,
            onChanged: (next) {
              final id = (next == null || next.isEmpty) ? nullId : next;
              if (id == nullId) {
                widget.onChanged(nullId, 0, null);
                return;
              }
              Map<String, dynamic>? found;
              for (final e in _taxes) {
                if (TaxListHelpers.taxIdOf(e) == id) {
                  found = e;
                  break;
                }
              }
              if (found == null) {
                widget.onChanged(nullId, 0, null);
                return;
              }
              widget.onChanged(
                id,
                TaxListHelpers.percentOf(found),
                TaxListHelpers.nameOf(found),
              );
            },
          ),
        ),
      ],
    );
  }
}
