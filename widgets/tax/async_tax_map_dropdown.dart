import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants.dart';
import '../custom_button.dart';
import 'tax_list_helpers.dart';

/// Tax dropdown for screens that already use [taxProvider] / [AsyncValue].
///
/// Selects the **full** tax map (same as legacy `DropdownButtonFormField<Map>`).
class AsyncTaxMapDropdown extends StatelessWidget {
  const AsyncTaxMapDropdown({
    super.key,
    required this.taxesAsync,
    required this.selectedTax,
    required this.onChanged,
    required this.onRetry,
    this.validator,
    this.decoration,
  });

  final AsyncValue<List<dynamic>> taxesAsync;
  final Map<dynamic, dynamic>? selectedTax;
  final void Function(Map<dynamic, dynamic>?) onChanged;
  final VoidCallback onRetry;
  final FormFieldValidator<Map<dynamic, dynamic>?>? validator;
  final InputDecoration? decoration;

  @override
  Widget build(BuildContext context) {
    return taxesAsync.when(
      data: (taxes) {
        return DropdownButtonFormField<Map<dynamic, dynamic>>(
          initialValue: selectedTax,
          isExpanded: true,
          items: taxes
              .whereType<Map>()
              .map<DropdownMenuItem<Map<dynamic, dynamic>>>((item) {
            final m = Map<dynamic, dynamic>.from(item);
            return DropdownMenuItem<Map<dynamic, dynamic>>(
              value: m,
              child: Text(
                TaxListHelpers.menuLabel(m),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: onChanged,
          decoration: decoration ??
              InputDecoration(
                labelText: Locales.string(context, 'select_tax'),
                border: const OutlineInputBorder(),
              ),
          validator: validator,
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Row(
        children: [
          Expanded(child: Text('Error loading taxes: $e')),
          sizedBoxWidth5,
          SizedBox(
            height: 40,
            width: 70,
            child: CustomButton(
              padding: 0,
              onTap: onRetry,
              widget: const Center(child: LocaleText('Retry')),
            ),
          ),
        ],
      ),
    );
  }
}
