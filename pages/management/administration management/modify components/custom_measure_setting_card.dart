import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as prov;

import '../../../../constants.dart';
import '../../../../controllers/measures_provider.dart';
import '../../../../data/administration_metadata.dart';
import '../../../../global/global_data.dart';
import '../../../../global/global_functions.dart' hide showSuccess;
import '../../../../repositories/administrations/cached_administrations_repository.dart';
import '../../../../services/api_services.dart';
import '../../../../widgets/components/general/success dialog.dart';

/// Card that shows a measure dropdown for DefaultMeasure administration.
/// Displays current default measure and allows changing it; persists via API and cache.
class CustomMeasureSettingCard extends ConsumerStatefulWidget {
  const CustomMeasureSettingCard({
    Key? key,
    this.padding,
    required this.administration,
    required this.text,
  }) : super(key: key);

  final double? padding;
  final Map administration;
  final String text;

  @override
  ConsumerState<CustomMeasureSettingCard> createState() =>
      _CustomMeasureSettingCardState();
}

class _CustomMeasureSettingCardState
    extends ConsumerState<CustomMeasureSettingCard> {
  bool _saving = false;

  Future<void> _update(BuildContext context, Map admin, String measureId) async {
    if (_saving) return;
    setState(() => _saving = true);
    admin["administrationValue"] = measureId;
    updateLocalAdministration(admin);

    try {
      final userId = prov.Provider.of<GlobalData>(context, listen: false)
              .signedUser
              .employeeId ??
          "00000000-0000-0000-0000-000000000000";
      await updateAdministration(admin, userId);

      await _updateCache(context, admin);

      prov.Provider.of<GlobalData>(context, listen: false)
          .applyUiRadiiFromAdministrations();

      if (mounted) showSuccess("Saved", context);
    } catch (e) {
      if (mounted) showError("Failed to save\n$e", context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _updateCache(BuildContext context, Map admin) async {
    try {
      final cacheRepo = CachedAdministrationsRepository();
      final branchId =
          prov.Provider.of<GlobalData>(context, listen: false).branch["branchId"];
      await cacheRepo.updateAdministrationInCache(
          branchId, admin.cast<String, dynamic>());
    } catch (e) {
      debugPrint(
          "Failed to update cache for ${admin["administrationName"]}: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminName = (widget.administration["administrationName"] ?? widget.text)
        .toString()
        .trim();
    final labelText = AdministrationMetadata.label(context, adminName);
    final tooltipMessage =
        AdministrationMetadata.hoverMessage(context, adminName);
    final descriptionText =
        AdministrationMetadata.description(context, adminName);

    final currentValue =
        widget.administration["administrationValue"]?.toString() ?? '';

    final measuresAsync = ref.watch(measuresProvider);

    final card = Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      elevation: 10,
      shadowColor: kBlackColor.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy10),
      child: Padding(
        padding: EdgeInsets.all(widget.padding ?? 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              labelText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: kTextColor,
                fontSize: getWidth(context) < 600 ? 12 : 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (descriptionText != null && descriptionText.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4, bottom: 8),
                child: Text(
                  descriptionText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: kGreyColor.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ),
            measuresAsync.when(
              data: (measures) {
                Map? selectedMeasure;
                if (currentValue.isNotEmpty) {
                  try {
                    selectedMeasure = measures.firstWhere(
                      (m) =>
                          (m['measure_unit_id']?.toString() ?? '') ==
                          currentValue,
                      orElse: () => <String, dynamic>{},
                    );
                    if (selectedMeasure?.isEmpty ?? true) {
                      selectedMeasure = null;
                    }
                  } catch (_) {
                    selectedMeasure = null;
                  }
                }

                return DropdownButtonFormField<Map>(
                  value: selectedMeasure,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: Locales.string(context, 'select_measure'),
                    border: OutlineInputBorder(
                      borderRadius: appSurfaceRadius,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: kPaddingSmall,
                    ),
                    filled: true,
                    fillColor: Theme.of(context)
                        .colorScheme
                        .surface
                        .withValues(alpha: 0.95),
                  ),
                  items: measures
                      .map<DropdownMenuItem<Map>>(
                        (item) => DropdownMenuItem<Map>(
                          value: item,
                          child: Text(
                            item['measureName'] ?? '',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (value) {
                          if (value == null) return;
                          final id =
                              value['measure_unit_id']?.toString() ?? '';
                          if (id.isEmpty) return;
                          _update(context, widget.administration, id);
                        },
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
              error: (e, _) => Padding(
                padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Error loading measures: $e',
                        style: TextStyle(
                          color: kGreyColor.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(measuresProvider.notifier).refresh();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
            if (_saving)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: SizedBox(
                  height: 18,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (tooltipMessage == null || tooltipMessage.isEmpty) {
      return card;
    }
    return Tooltip(
      message: tooltipMessage,
      waitDuration: const Duration(milliseconds: 250),
      child: card,
    );
  }
}
