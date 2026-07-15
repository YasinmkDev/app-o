// custom_switch_elevated_card.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';

import '../../../../constants.dart';
import '../../../../data/administration_metadata.dart';
import '../../../../global/global_data.dart';
import '../../../../global/global_functions.dart' hide showSuccess;
import '../../../../global/global_vars.dart';
import '../../../../repositories/administrations/cached_administrations_repository.dart';
import '../../../../services/api_services.dart';
import '../../../../services/background services/background_refresh_service.dart';
import '../../../../widgets/components/general/success dialog.dart';
import '../../../../widgets/custom_button.dart';
import 'package:resturantpos/constants.dart';

bool _toBool(dynamic v) {
  if (v == null) return false;
  return v.toString().toLowerCase() == 'true';
}

/// Pretty boolean switch card with safe API update & feedback.
class CustomSwitchElevatedCard extends StatelessWidget {
  CustomSwitchElevatedCard({
    Key? key,
    this.padding,
    required this.administration,
    required this.text,
  }) : super(key: key);

  final double? padding;
  final Map administration;
  final String text;

  Future<void> _update(BuildContext context, Map admin, bool value) async {
    admin["administrationValue"] = value.toString();
    updateLocalAdministration(admin); // local in-memory cache

    try {
      final userId = Provider.of<GlobalData>(context, listen: false)
              .signedUser
              .employeeId ??
          "00000000-0000-0000-0000-000000000000";
      await updateAdministration(admin, userId);

      // Update cache database
      await _updateCache(context, admin);

      // Apply UI radiuses live if relevant
      Provider.of<GlobalData>(context, listen: false)
          .applyUiRadiiFromAdministrations();

      showSuccess("Saved", context);
    } catch (e) {
      showError("Failed to save\n$e", context);
    }
  }

  Future<void> _updateCache(BuildContext context, Map admin) async {
    try {
      final cacheRepo = CachedAdministrationsRepository();
      final branchId =
          Provider.of<GlobalData>(context, listen: false).branch["branchId"];

      print(
          "Updating cache for administration: ${admin["administrationName"]}");
      // Update the specific administration in cache
      await cacheRepo.updateAdministrationInCache(
          branchId, admin.cast<String, dynamic>());
      print("✅ Cache updated successfully for: ${admin["administrationName"]}");
    } catch (e) {
      print("❌ Failed to update cache for ${admin["administrationName"]}: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminName =
        (administration["administrationName"] ?? text).toString().trim();
    final labelText = AdministrationMetadata.label(context, adminName);
    final tooltipMessage =
        AdministrationMetadata.hoverMessage(context, adminName);
    final descriptionText =
        AdministrationMetadata.description(context, adminName);

    final card = Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      elevation: 10,
      shadowColor: kBlackColor.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy10),
      child: Padding(
        padding: EdgeInsets.all(padding ?? 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 2),
              child: StatefulBuilder(
                builder: (context, setState) {
                  final current =
                      _toBool(administration["administrationValue"]);
                  return Switch.adaptive(
                    value: current,
                    onChanged: (v) async {
                      setState(() =>
                          administration["administrationValue"] = v.toString());
                      await _update(context, administration, v);
                    },
                  );
                },
              ),
            ),
            sizedBoxWidth(10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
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
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        descriptionText,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: kGreyColor.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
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

/// A single selectable option for [CustomChoiceSettingCard].
class SettingChoiceOption {
  const SettingChoiceOption({required this.value, required this.labelKey});

  /// The administrationValue stored when this option is chosen (e.g. "0").
  final String value;

  /// Locale key resolved with [Locales.string] for the option label.
  final String labelKey;
}

/// Options for the ShowCustomerSelectionMethode administration:
/// 0 = don't popup, 1 = popup before sale, 2 = popup after sale.
const List<SettingChoiceOption> customerSelectionMethodOptions = [
  SettingChoiceOption(value: "0", labelKey: "customer_selection_no_popup"),
  SettingChoiceOption(value: "1", labelKey: "customer_selection_before_sale"),
  SettingChoiceOption(value: "2", labelKey: "customer_selection_after_sale"),
];

/// Radio-style card for administrations that accept a small, fixed set of
/// values (e.g. ShowCustomerSelectionMethode: 0 / 1 / 2). Replaces the
/// +/- stepper so users pick a labelled option instead of guessing a number.
class CustomChoiceSettingCard extends StatefulWidget {
  const CustomChoiceSettingCard({
    Key? key,
    this.padding,
    required this.administration,
    required this.text,
    required this.options,
  }) : super(key: key);

  final double? padding;
  final Map administration;
  final String text;
  final List<SettingChoiceOption> options;

  @override
  State<CustomChoiceSettingCard> createState() =>
      _CustomChoiceSettingCardState();
}

class _CustomChoiceSettingCardState extends State<CustomChoiceSettingCard> {
  bool _saving = false;

  String get _current =>
      widget.administration["administrationValue"]?.toString() ?? '';

  /// The selected option value, falling back to the first option when the
  /// stored value isn't one of the known choices.
  String get _selected {
    final cur = _current;
    final known = widget.options.any((o) => o.value == cur);
    return known ? cur : widget.options.first.value;
  }

  Future<void> _persist(String value) async {
    setState(() => _saving = true);
    widget.administration["administrationValue"] = value;
    updateLocalAdministration(widget.administration); // local in-memory cache

    try {
      final userId = Provider.of<GlobalData>(context, listen: false)
              .signedUser
              .employeeId ??
          "00000000-0000-0000-0000-000000000000";
      await updateAdministration(widget.administration, userId);

      // Update cache database
      await _updateCache(context, widget.administration);

      // Apply UI radiuses live if relevant
      Provider.of<GlobalData>(context, listen: false)
          .applyUiRadiiFromAdministrations();

      showSuccess("Saved", context);
    } catch (e) {
      showError("Failed to save\n$e", context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _updateCache(BuildContext context, Map admin) async {
    try {
      final cacheRepo = CachedAdministrationsRepository();
      final branchId =
          Provider.of<GlobalData>(context, listen: false).branch["branchId"];
      await cacheRepo.updateAdministrationInCache(
          branchId, admin.cast<String, dynamic>());
    } catch (e) {
      print("❌ Failed to update cache for ${admin["administrationName"]}: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminName =
        (widget.administration["administrationName"] ?? widget.text)
            .toString()
            .trim();
    final labelText = AdministrationMetadata.label(context, adminName);
    final tooltipMessage =
        AdministrationMetadata.hoverMessage(context, adminName);
    final descriptionText =
        AdministrationMetadata.description(context, adminName);

    final card = Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 8,
      shadowColor: kBlackColor.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
      child: Padding(
        padding: EdgeInsets.all(widget.padding ?? 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // label + description (with inline saving spinner)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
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
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            descriptionText,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: kGreyColor.withValues(alpha: 0.6),
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_saving)
                  Padding(
                    padding: EdgeInsets.only(left: 8, top: 2),
                    child: const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
              ],
            ),
            sizedBoxHeight(6),

            // radio options
            for (final option in widget.options)
              RadioListTile<String>(
                value: option.value,
                groupValue: _selected,
                onChanged: _saving
                    ? null
                    : (v) {
                        if (v == null || v == _selected) return;
                        setState(() =>
                            widget.administration["administrationValue"] = v);
                        _persist(v);
                      },
                title: Text(
                  Locales.string(context, option.labelKey),
                  style: TextStyle(
                    color: kTextColor,
                    fontSize: getWidth(context) < 600 ? 12 : 14,
                  ),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
                activeColor: kPrimaryColor,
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

/// Number card with - / editable TextField / +
/// - Validates numeric input
/// - Updates on submit and on +/-
/// - Shows feedback and prevents accidental spam updates
class CustomNumberSettingCard extends StatefulWidget {
  const CustomNumberSettingCard({
    Key? key,
    this.padding,
    required this.administration,
    required this.text,
  }) : super(key: key);

  final double? padding;
  final Map administration;
  final String text;

  @override
  State<CustomNumberSettingCard> createState() =>
      _CustomNumberSettingCardState();
}

class _CustomNumberSettingCardState extends State<CustomNumberSettingCard> {
  late final TextEditingController _controller;
  bool _saving = false;

  int get _current =>
      int.tryParse(widget.administration["administrationValue"].toString()) ??
      0;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _current.toString());
  }

  Future<void> _persist(int value) async {
    setState(() => _saving = true);
    widget.administration["administrationValue"] = value.toString();
    updateLocalAdministration(widget.administration); // local in-memory cache

    try {
      final userId = Provider.of<GlobalData>(context, listen: false)
              .signedUser
              .employeeId ??
          "00000000-0000-0000-0000-000000000000";
      await updateAdministration(widget.administration, userId);

      // Update cache database
      await _updateCache(context, widget.administration);

      // If cacheTimerReset is set to "0", stop the background refresh
      if (widget.administration["administrationName"] == cacheTimerResetKey &&
          value.toString() == "0") {
        DataRefreshScheduler.instance.stop();
        print('Background refresh stopped (cacheTimerReset set to 0)');
      }

      // Apply UI radiuses live if relevant
      Provider.of<GlobalData>(context, listen: false)
          .applyUiRadiiFromAdministrations();

      showSuccess("Saved", context);
    } catch (e) {
      showError("Failed to save\n$e", context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _updateCache(BuildContext context, Map admin) async {
    try {
      final cacheRepo = CachedAdministrationsRepository();
      final branchId =
          Provider.of<GlobalData>(context, listen: false).branch["branchId"];

      print(
          "Updating cache for administration: ${admin["administrationName"]}");
      // Update the specific administration in cache
      await cacheRepo.updateAdministrationInCache(
          branchId, admin.cast<String, dynamic>());
      print("✅ Cache updated successfully for: ${admin["administrationName"]}");
    } catch (e) {
      print("❌ Failed to update cache for ${admin["administrationName"]}: $e");
    }
  }

  void _applyDelta(int delta) {
    if (_saving) return;
    final now = int.tryParse(_controller.text) ?? _current;
    final next = (now + delta).clamp(0, 999999);
    _controller.text = next.toString();
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
    _persist(next);
  }

  @override
  Widget build(BuildContext context) {
    final adminName =
        (widget.administration["administrationName"] ?? widget.text)
            .toString()
            .trim();
    final labelText = AdministrationMetadata.label(context, adminName);
    final tooltipMessage =
        AdministrationMetadata.hoverMessage(context, adminName);
    final descriptionText =
        AdministrationMetadata.description(context, adminName);

    final btnSize = Size(42, 42);

    final card = Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 8,
      shadowColor: kBlackColor.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
      child: Padding(
        padding: EdgeInsets.all(widget.padding ?? 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // minus
            Padding(
              padding: EdgeInsets.only(top: 2),
              child: SizedBox(
                width: btnSize.width,
                height: btnSize.height,
                child: CustomButton(
                  padding: 0,
                  onTap: _saving ? () {} : () => _applyDelta(-1),
                  widget: const Center(
                    child: Icon(Icons.remove, color: kWhiteColor, size: 16),
                  ),
                ),
              ),
            ),
            sizedBoxWidth(10),

            // editable value
            Padding(
              padding: EdgeInsets.only(top: 2),
              child: SizedBox(
                width: 90,
                height: 42,
                child: TextField(
                  controller: _controller,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  onSubmitted: (text) {
                    final v = int.tryParse(text);
                    if (v == null) {
                      showError("Please enter a valid number", context);
                      _controller.text = _current.toString();
                      return;
                    }
                    _persist(v.clamp(0, 999999));
                  },
                  decoration: InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
                    filled: true,
                    fillColor:
                        Theme.of(context).colorScheme.surface.withValues(alpha: .9),
                    border: OutlineInputBorder(
                      borderRadius: appSurfaceRadius,
                    ),
                  ),
                ),
              ),
            ),
            sizedBoxWidth(10),

            // plus
            Padding(
              padding: EdgeInsets.only(top: 2),
              child: SizedBox(
                width: btnSize.width,
                height: btnSize.height,
                child: CustomButton(
                  padding: 0,
                  onTap: _saving ? () {} : () => _applyDelta(1),
                  widget: const Center(
                    child: Icon(Icons.add, color: kWhiteColor, size: 16),
                  ),
                ),
              ),
            ),

            sizedBoxWidth(12),

            // label
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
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
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        descriptionText,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: kGreyColor.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            if (_saving) const SizedBox(width: 8),
            if (_saving)
              Padding(
                padding: EdgeInsets.only(top: 2),
                child: const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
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
