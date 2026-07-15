// A Riverpod-powered page to Add Position By Noman karimi

import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/pages/catalogs/choose_products.dart';
import 'package:resturantpos/repositories/combo_repository.dart';

import '../../../controllers/combos/combo_groups_provider.dart';
import '../../../controllers/combos/combo_list_groups_provider.dart';
import '../../../global/global_vars.dart';
import '../../../widgets/custom_button.dart';

// ------------------ PROVIDERS ------------------
final isAddingProvider = StateProvider<bool>((ref) => false);
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// ------------------ PAGE ------------------
class AddComboListGroupPage extends ConsumerStatefulWidget {
  final String comboId;
  final String groupId;
  const AddComboListGroupPage( {super.key,required this.comboId,required this.groupId});

  @override
  ConsumerState<AddComboListGroupPage> createState() => _AddPositionPageState();
}

class _AddPositionPageState extends ConsumerState<AddComboListGroupPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;
  late Animation<double> _entranceFade;
  late Animation<Offset> _entranceSlide;

  final _formKey = GlobalKey<FormState>();
  final txtDescription = TextEditingController();
  final txtNo = TextEditingController();
  /// Required when creating a new combo group ([widget.groupId] empty). Maps to API [stepName] / [code].
  final txtGroupName = TextEditingController();
  var comboGroup;
  List itemIds = [];
  List itemNames = [];
  List newItems = [];

  /// After first save with [widget.groupId] empty, API group id — reused for further lines on this page.
  String? _createdMixMatchGroupId;

  /// When set, save calls [ComboRepository.updateComboListGroup] instead of add.
  String? _editingComboListLineId;

  bool _didSeedFromExistingGroupRoute = false;

  bool _isDeletingComboListLine = false;

  String get _effectiveMixMatchGroupId =>
      widget.groupId.isNotEmpty
          ? widget.groupId
          : (_createdMixMatchGroupId ?? '');

  bool get _hasPersistedOrRouteGroup =>
      widget.groupId.isNotEmpty || _createdMixMatchGroupId != null;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
    _entranceFade = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    _entranceSlide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0, 1, curve: Curves.easeOutCubic),
    ));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) _entranceController.forward();
      if (!mounted || _didSeedFromExistingGroupRoute) return;
      if (widget.groupId.isEmpty) return;
      _didSeedFromExistingGroupRoute = true;
      try {
        await Future.wait([
          ref.read(comboListGroupProvider.future),
          ref.read(mixMatchGroupProvider.future),
        ]);
      } catch (_) {}
      if (!mounted) return;
      final list = ref.read(comboListGroupProvider).valueOrNull ?? [];
      _seedLineNumberForGroup(widget.groupId, list);
      final mix = ref.read(mixMatchGroupProvider).valueOrNull ?? [];
      _seedGroupNameFromMix(mix, widget.groupId);
      setState(() {});
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    txtDescription.dispose();
    txtNo.dispose();
    txtGroupName.dispose();
    super.dispose();
  }

  String _lineNoFieldLabel(BuildContext context) {
    final s = Locales.string(context, 'combo_list_line_no');
    if (s.startsWith(r'$')) return 'Line no.';
    return s;
  }

  List<String> _splitCsvIds(dynamic raw) {
    if (raw == null) return [];
    final s = raw.toString().trim();
    if (s.isEmpty) return [];
    if (s.contains(',')) {
      return s
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [s];
  }

  List<dynamic> _rowsForComboAndGroup(
    List<dynamic> allLines,
    String mixMatchGroupId,
  ) {
    if (mixMatchGroupId.isEmpty) return [];
    return allLines
        .where((e) =>
            e['mixMatchId']?.toString() == widget.comboId &&
            e['mixMatchGroupId']?.toString() == mixMatchGroupId)
        .toList();
  }

  void _seedLineNumberForGroup(String groupId, List<dynamic> allLines) {
    if (_editingComboListLineId != null) return;
    if (groupId.isEmpty) return;
    final rows = _rowsForComboAndGroup(allLines, groupId);
    var maxNo = 0;
    for (final r in rows) {
      final n = int.tryParse(r['no']?.toString() ?? '') ?? 0;
      if (n > maxNo) maxNo = n;
    }
    txtNo.text = '${maxNo + 1}';
  }

  void _seedGroupNameFromMix(List<dynamic> groups, String groupId) {
    for (final g in groups) {
      if (g['id']?.toString() == groupId) {
        txtGroupName.text = g['stepName']?.toString() ??
            g['code']?.toString() ??
            g['name']?.toString() ??
            '';
        return;
      }
    }
  }

  void _fillFormFromListRow(Map<dynamic, dynamic> row) {
    final id = row['id']?.toString();
    if (id == null || id.isEmpty) return;
    _editingComboListLineId = id;
    txtNo.text = row['no']?.toString() ?? '0';
    itemIds.clear();
    itemNames.clear();
    final ids = _splitCsvIds(row['itemIds']);
    final nameParts = _splitCsvIds(row['itemNames']);
    for (var i = 0; i < ids.length; i++) {
      itemIds.add(ids[i]);
      var nm = i < nameParts.length ? nameParts[i] : '';
      if (nm.isEmpty) {
        for (final it in items) {
          if (it['item_id']?.toString() == ids[i].toString()) {
            nm = it['name']?.toString() ?? '';
            break;
          }
        }
      }
      itemNames.add(nm);
    }
    if (mounted) setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(Locales.string(context, 'combo_line_edit_mode_hint')),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _tryLoadLineForItem(
    String itemId,
    List<dynamic> rows,
  ) {
    if (itemId.isEmpty) return;
    for (final row in rows) {
      if (row is! Map) continue;
      final ids = _splitCsvIds(row['itemIds']);
      final hit = ids.any((id) => id.toString() == itemId.toString());
      if (hit) {
        _fillFormFromListRow(Map<dynamic, dynamic>.from(row));
        return;
      }
    }
  }

  void _clearEditMode({bool resetLineNo = true}) {
    _editingComboListLineId = null;
    itemIds.clear();
    itemNames.clear();
    if (resetLineNo) {
      final list = ref.read(comboListGroupProvider).valueOrNull ?? [];
      final gid = _effectiveMixMatchGroupId;
      if (gid.isNotEmpty) {
        _seedLineNumberForGroup(gid, list);
      }
    }
    if (mounted) setState(() {});
  }

  /// Combo-list-group API row whose [itemIds] contains [itemId] (one row can list many products).
  Map<dynamic, dynamic>? _rowMapForItem(String? itemId, List<dynamic> rows) {
    if (itemId == null || itemId.isEmpty) return null;
    for (final row in rows) {
      if (row is! Map) continue;
      final ids = _splitCsvIds(row['itemIds']);
      if (ids.any((id) => id.toString() == itemId)) {
        return Map<dynamic, dynamic>.from(row);
      }
    }
    return null;
  }

  Map<String, dynamic> _updateComboListBodyFromRow(
    Map<dynamic, dynamic> row,
    String mixMatchGroupId, {
    required String itemIdsCsv,
    required String itemNamesCsv,
  }) {
    final useItem = row['useItemPrice'];
    final useItemPrice = useItem == null
        ? true
        : (useItem is bool
            ? useItem
            : useItem.toString().toLowerCase() != 'false');
    return {
      'id': row['id']?.toString(),
      'mixMatchId': widget.comboId,
      'mixMatchGroupId': mixMatchGroupId,
      'no': int.tryParse(row['no']?.toString() ?? '') ?? 0,
      'itemIds': itemIdsCsv,
      'itemNames': itemNamesCsv,
      'matrixCodes': row['matrixCodes']?.toString() ?? '',
      'matrixCodeNames': row['matrixCodeNames']?.toString() ?? '',
      'quantity': int.tryParse(row['quantity']?.toString() ?? '') ?? 1,
      'discount': int.tryParse(row['discount']?.toString() ?? '') ?? 0,
      'useItemPrice': useItemPrice,
      'additionalToProducts':
          int.tryParse(row['additionalToProducts']?.toString() ?? '') ?? 0,
      'employeeId': signedUser?.employeeId ?? nullId,
      'branchId': branchId,
      'companyId': signedBranch?['companyId'] ?? nullId,
    };
  }

  bool _isComboListMutationOk(dynamic result) {
    if (result is! Map) return true;
    return result['isSuccesful'] == true ||
        result['isSuccesfull'] == true ||
        result['isSuccessful'] == true;
  }

  /// Removes only the selected product from the line via [update]; if it was the last
  /// product, deletes the line. (Previously we always DELETE’d the row, which removed every product on that line.)
  Future<void> _confirmRemoveSelectedProductFromLine() async {
    final selectedProductId = ref.read(selectedListGroupIdProvider);
    final gid = _effectiveMixMatchGroupId;
    if (selectedProductId == null ||
        selectedProductId.isEmpty ||
        gid.isEmpty) {
      return;
    }
    final list = ref.read(comboListGroupProvider).valueOrNull ?? [];
    final rows = _rowsForComboAndGroup(list, gid);
    final row = _rowMapForItem(selectedProductId, rows);
    if (row == null) {
      showError(
        Locales.string(context, 'combo_list_line_delete_not_found'),
        context,
      );
      return;
    }
    final lineId = row['id']?.toString() ?? '';
    if (lineId.isEmpty) return;

    final ids = _splitCsvIds(row['itemIds']);
    final names = _splitCsvIds(row['itemNames']);
    final keptIds = <String>[];
    final keptNames = <String>[];
    for (var i = 0; i < ids.length; i++) {
      if (ids[i].toString() == selectedProductId) continue;
      keptIds.add(ids[i].toString());
      final nm = i < names.length ? names[i].toString() : '';
      keptNames.add(nm);
    }

    final isLastProduct = keptIds.isEmpty;
    final scheme = Theme.of(context).colorScheme;
    final confirmMessageKey = isLastProduct
        ? 'combo_line_remove_last_confirm'
        : 'combo_line_remove_product_confirm';

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: scheme.surface,
        surfaceTintColor: kTransparentColor,
        title: Text(Locales.string(context, 'combo_line_remove_dialog_title')),
        content: Text(Locales.string(context, confirmMessageKey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(Locales.string(context, 'cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(Locales.string(context, 'combo_line_confirm_remove')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDeletingComboListLine = true);
    try {
      dynamic result;
      if (isLastProduct) {
        result = await ComboRepository()
            .deleteComboListGroup(lineId)
            .catchError((error) {
          showError(error.toString(), context);
          return null;
        });
      } else {
        final body = _updateComboListBodyFromRow(
          row,
          gid,
          itemIdsCsv: keptIds.join(','),
          itemNamesCsv: keptNames.join(','),
        );
        result = await ComboRepository()
            .updateComboListGroup(body)
            .catchError((error) {
          showError(error.toString(), context);
          return null;
        });
      }
      if (result == null) return;
      if (!_isComboListMutationOk(result)) {
        if (mounted) {
          final msg = result is Map
              ? (Map<String, dynamic>.from(result)['message']?.toString())
              : null;
          showError(
            msg ??
                Locales.string(context, 'failed_to_add_combo_group_list'),
            context,
          );
        }
        return;
      }
      ref.invalidate(comboListGroupProvider);
      ref.read(selectedListGroupIdProvider.notifier).state = null;
      if (_editingComboListLineId == lineId) {
        if (isLastProduct) {
          _clearEditMode();
        } else {
          itemIds
            ..clear()
            ..addAll(keptIds);
          itemNames
            ..clear()
            ..addAll(keptNames);
        }
      }
      if (mounted) {
        try {
          await ref.read(comboListGroupProvider.future);
        } catch (_) {}
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Locales.string(
                context,
                isLastProduct
                    ? 'combo_list_line_deleted_successfully'
                    : 'combo_line_product_removed_success',
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeletingComboListLine = false);
    }
  }

  /// Resolves new group id from [createComboGroup] response (shape varies by API).
  String? _mixMatchGroupIdFromCreateResult(dynamic result) {
    if (result is! Map) return null;
    final top = Map<String, dynamic>.from(result);
    final data = top['data'];
    if (data is String && data.trim().isNotEmpty) return data.trim();
    if (data is Map) {
      final m = Map<String, dynamic>.from(data);
      return m['id']?.toString() ??
          m['mixMatchGroupId']?.toString() ??
          m['mix_match_group_id']?.toString();
    }
    return top['id']?.toString() ??
        top['mixMatchGroupId']?.toString() ??
        top['mix_match_group_id']?.toString();
  }

  Future<void> addComboListGroup()async{
    ref.read(isAddingProvider.notifier).state = true;

    late final String mixMatchGroupId;
    if (widget.groupId.isNotEmpty) {
      mixMatchGroupId = widget.groupId;
    } else if (_createdMixMatchGroupId != null &&
        _createdMixMatchGroupId!.isNotEmpty) {
      mixMatchGroupId = _createdMixMatchGroupId!;
    } else {
      final groupName = txtGroupName.text.trim();
      // Swagger: combo-group create — mixMatchId, code, stepName (+ audit ids). No "name" field.
      final groupBody = {
        "mixMatchId": widget.comboId,
        "code": groupName,
        "stepName": groupName,
        "employeeId": signedUser?.employeeId ?? nullId,
        "branchId": branchId,
        "companyId": signedBranch?["companyId"] ?? nullId,
      };
      final groupResult = await ComboRepository()
          .createComboGroup(groupBody)
          .catchError((error) {
        showError(error.toString(), context);
        ref.read(isAddingProvider.notifier).state = false;
        return null;
      });
      if (groupResult == null) return;
      final ok = groupResult["isSuccesful"] == true ||
          groupResult["isSuccesfull"] == true ||
          groupResult["isSuccessful"] == true;
      if (ok) {
        comboGroup = groupResult["data"] is Map
            ? groupResult["data"]
            : groupResult;
      } else {
        ref.read(isAddingProvider.notifier).state = false;
        showError(
            groupResult["message"]?.toString() ??
                Locales.string(context, 'failed_to_create_mix_match_group'),
            context);
        return;
      }
      mixMatchGroupId =
          _mixMatchGroupIdFromCreateResult(groupResult) ?? "";
      if (mixMatchGroupId.isNotEmpty) {
        _createdMixMatchGroupId = mixMatchGroupId;
      }
      // Some backends return stepName null on create; ensure display name is stored.
      if (mixMatchGroupId.isNotEmpty && groupName.isNotEmpty) {
        var stepMissing = true;
        final rawData = groupResult['data'];
        if (rawData is Map) {
          final sn = rawData['stepName'] ?? rawData['StepName'];
          if (sn != null && sn.toString().trim().isNotEmpty) {
            stepMissing = false;
          }
        }
        if (stepMissing) {
          try {
            await ComboRepository().updateComboGroup({
              'id': mixMatchGroupId,
              'mixMatchId': widget.comboId,
              'code': groupName,
              'stepName': groupName,
              'employeeId': signedUser?.employeeId ?? nullId,
              'branchId': branchId,
              'companyId': signedBranch?["companyId"] ?? nullId,
            });
          } catch (_) {}
        }
      }
    }
    if (mixMatchGroupId.isEmpty) {
      ref.read(isAddingProvider.notifier).state = false;
      showError(Locales.string(context, "failed_to_add_combo_group_list"), context);
      return;
    }
    final body = <String, dynamic>{
      if (_editingComboListLineId != null) 'id': _editingComboListLineId,
      "mixMatchId": widget.comboId,
      "mixMatchGroupId": mixMatchGroupId,
      "no": int.tryParse(txtNo.text) ?? 0,
      "itemIds": itemIds.join(","),
      "itemNames": itemNames.join(","),
      "matrixCodes": "",
      "matrixCodeNames": "",
      "quantity": 1,
      "discount": 0,
      "useItemPrice": true,
      "additionalToProducts": 0,
      "employeeId": signedUser?.employeeId ?? nullId,
      "branchId": branchId,
      "companyId": signedBranch?["companyId"] ?? nullId,
    };
    final isUpdate = _editingComboListLineId != null;
    var result = await (isUpdate
            ? ComboRepository().updateComboListGroup(body)
            : ComboRepository().createComboListGroup(body))
        .catchError((error) {
      showError(error.toString(), context);
      ref.read(isAddingProvider.notifier).state = false;
      return null;
    });
    if (result == null) return; // Error already shown in catchError
    if (result["isSuccesfull"] == true || result["isSuccesful"] == true || result["isSuccessful"] == true) {
      ref.read(isAddingProvider.notifier).state = false;
      ref.invalidate(mixMatchGroupProvider);
      ref.invalidate(comboListGroupProvider);
      if (mounted) {
        _editingComboListLineId = null;
        itemIds.clear();
        itemNames.clear();
        ref.read(selectedListGroupIdProvider.notifier).state = null;
        try {
          await ref.read(comboListGroupProvider.future);
        } catch (_) {}
        final listAfter = ref.read(comboListGroupProvider).valueOrNull ?? [];
        _seedLineNumberForGroup(mixMatchGroupId, listAfter);
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Locales.string(
                context,
                isUpdate
                    ? 'combo_list_group_updated_successfully'
                    : 'combo_list_group_created_successfully',
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      ref.read(isAddingProvider.notifier).state = false;
      showError(result["message"] ?? Locales.string(context, "failed_to_add_combo_group_list"), context);
    }
  }

  static const double _wideLayoutBreakpoint = 600;

  int _comboGridCrossAxisCount(double gridWidth) {
    if (gridWidth >= 1000) return 5;
    if (gridWidth >= 720) return 4;
    if (gridWidth >= 480) return 3;
    return 2;
  }

  double _comboGridChildAspectRatio(double gridWidth) {
    if (gridWidth < 360) return 0.58;
    if (gridWidth < 480) return 0.65;
    if (gridWidth < 640) return 0.78;
    if (gridWidth < 900) return 0.9;
    return 1.05;
  }

  double _narrowComboGridHeight(BoxConstraints constraints) {
    return math.max(
      320,
      math.min(560, constraints.maxHeight * 0.48),
    );
  }

  ColorScheme _scheme(BuildContext context) => Theme.of(context).colorScheme;

  BorderRadius get _panelRadius =>
      BorderRadius.circular(math.max(14.0, appSurfaceRadiusValue + 8));

  Widget _sectionPanel(BuildContext context, {required Widget child}) {
    final scheme = _scheme(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: scheme.surface,
      elevation: dark ? 2 : 0.5,
      shadowColor: kBlackColor.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: _panelRadius,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String label,
    String? hint,
  }) {
    final scheme = _scheme(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: dark
          ? kWhiteColor.withValues(alpha: 0.05)
          : scheme.surface.withValues(alpha: 0.92),
      border: OutlineInputBorder(borderRadius: appButtonRadius),
      enabledBorder: OutlineInputBorder(
        borderRadius: appButtonRadius,
        borderSide: BorderSide(
          color: dark ? kWhiteColor.withValues(alpha: 0.24) : kGreyColor.withValues(alpha: 0.4),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: appButtonRadius,
        borderSide: const BorderSide(color: kPrimaryColor, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: appButtonRadius,
        borderSide: BorderSide(color: scheme.error, width: 1.2),
      ),
      labelStyle: TextStyle(
        color: scheme.onSurface.withValues(alpha: 0.88),
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildLineTile({
    required BuildContext context,
    required dynamic item,
    required bool isSelected,
    required double fontSize,
    required VoidCallback onTap,
  }) {
    final scheme = _scheme(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final r = BorderRadius.circular(14);
    return Material(
      color: kTransparentColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: r,
        splashColor: kPrimaryColor.withValues(alpha: 0.12),
        highlightColor: kPrimaryColor.withValues(alpha: 0.06),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: r,
            color: isSelected
                ? kPrimaryColor
                : (dark
                    ? scheme.surfaceContainerHighest
                    : scheme.surface),
            border: Border.all(
              color: isSelected
                  ? kPrimaryColor
                  : scheme.outlineVariant,
            ),
            boxShadow: [
              BoxShadow(
                color: kBlackColor.withValues(alpha: dark ? 0.2 : 0.06),
                blurRadius: isSelected ? 10 : 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 240),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: fontSize,
                height: 1.25,
                color: isSelected
                    ? kWhiteColor
                    : scheme.onSurface.withValues(alpha: 0.92),
              ),
              child: Text(
                '${item['name'] ?? ''}',
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _primaryActionButton(
    BuildContext context, {
    required VoidCallback? onPressed,
    required String labelKey,
    bool busy = false,
  }) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: busy ? 0.85 : 1,
      child: SizedBox(
        width: double.infinity,
        child: Material(
          color: kPrimaryColor,
          borderRadius: appButtonRadius,
          child: InkWell(
            borderRadius: appButtonRadius,
            onTap: busy ? null : onPressed,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: kPaddingMedium, horizontal: 24),
              child: Center(
                child: busy
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: kWhiteColor,
                        ),
                      )
                    : LocaleText(
                        labelKey,
                        style: textNormalWhiteStyle,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _comboLinesAsyncBody(
    AsyncValue<List> groupsLists,
    String? selectedId,
    double gridWidth,
  ) {
    return groupsLists.when(
      data: (list) {
        final comboListGroups =
            list.where((e) => e["mixMatchId"] == widget.comboId).toList();
        final gid = _effectiveMixMatchGroupId;
        final rowsForGroup = gid.isEmpty
            ? <dynamic>[]
            : _rowsForComboAndGroup(comboListGroups, gid);
        newItems = getComboGroupListItems(rowsForGroup);
        if (newItems.isEmpty) {
          final scheme = _scheme(context);
          return Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              builder: (context, t, child) {
                return Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, 8 * (1 - t)),
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.layers_outlined,
                    size: 48,
                    color: kPrimaryColor.withValues(alpha: 0.65),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      Locales.string(
                        context,
                        gid.isEmpty
                            ? 'combo_lines_need_mix_match_group'
                            : 'combo_lines_empty',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: scheme.onSurface.withValues(alpha: 0.65),
                        fontSize: 15,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        final cross = _comboGridCrossAxisCount(gridWidth);
        final ratio = _comboGridChildAspectRatio(gridWidth);
        final fontSize = gridWidth / cross < 130 ? 12.0 : 14.0;
        return GridView.builder(
          padding: EdgeInsets.only(bottom: 6),
          itemCount: newItems.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cross,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: ratio,
          ),
          itemBuilder: (context, index) {
            final item = newItems[index];
            item['mixMatchId'] = widget.comboId;
            final isSelected = selectedId == item['item_id'];
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 320 + (index % 6) * 40),
              curve: Curves.easeOutCubic,
              builder: (context, t, _) {
                return Transform.scale(
                  scale: 0.92 + 0.08 * t,
                  child: Opacity(
                    opacity: t,
                    child: _buildLineTile(
                      context: context,
                      item: item,
                      isSelected: isSelected,
                      fontSize: fontSize,
                      onTap: () {
                        final iid = item['item_id']?.toString() ?? '';
                        ref.read(selectedListGroupIdProvider.notifier).state =
                            iid;
                        if (gid.isNotEmpty) {
                          _tryLoadLineForItem(iid, rowsForGroup);
                        }
                      },
                    ),
                  ),
                );
              },
            );
          },
        );
      },
      loading: () => Center(
        child: SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: kPrimaryColor,
          ),
        ),
      ),
      error: (e, _) => Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          '${Locales.string(context, 'error')}: $e',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.error,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdding = ref.watch(isAddingProvider);
    final groupsLists = ref.watch(comboListGroupProvider);
    final selectedId = ref.watch(selectedListGroupIdProvider);
    final showGroupNameField =
        widget.groupId.isEmpty && _createdMixMatchGroupId == null;
    final scheme = _scheme(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final listSnapshot = ref.watch(comboListGroupProvider).valueOrNull ?? [];
    final gidForDelete = _effectiveMixMatchGroupId;
    final rowsForDelete = gidForDelete.isEmpty
        ? <dynamic>[]
        : _rowsForComboAndGroup(listSnapshot, gidForDelete);
    final rowForRemove = _rowMapForItem(selectedId, rowsForDelete);
    final canRemoveSelected =
        rowForRemove != null && !_isDeletingComboListLine;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: kTransparentColor,
        elevation: 0,
        title: LocaleText(
          _editingComboListLineId != null
              ? 'edit_combo_list_group'
              : 'add_combo_list_group',
        ),
        leading: IconButton(
          style: IconButton.styleFrom(
            backgroundColor: kPrimaryColor.withValues(alpha: 0.14),
            foregroundColor: kPrimaryColor,
          ),
          onPressed: () {
            ref.read(isAddingProvider.notifier).state = false;
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_rounded, size: 24),
        ),
      ),
      body: FadeTransition(
        opacity: _entranceFade,
        child: SlideTransition(
          position: _entranceSlide,
          child: LayoutBuilder(
            builder: (context, constraints) {
                  final isWide =
                      constraints.maxWidth >= _wideLayoutBreakpoint;

                  final formInner = Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        sizedBoxHeight(8),
                        if (showGroupNameField) ...[
                          TextFormField(
                            decoration: _inputDecoration(
                              context,
                              label: Locales.string(context, 'group_name'),
                              hint: Locales.string(
                                  context, 'group_name_hint'),
                            ),
                            controller: txtGroupName,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return Locales.string(
                                    context, 'please_enter_group_name');
                              }
                              return null;
                            },
                          ),
                          sizedBoxHeight(16),
                        ] else if (_hasPersistedOrRouteGroup) ...[
                          TextFormField(
                            readOnly: true,
                            decoration: _inputDecoration(
                              context,
                              label: Locales.string(context, 'group_name'),
                            ),
                            controller: txtGroupName,
                          ),
                          sizedBoxHeight(16),
                        ],
                        TextFormField(
                          decoration: _inputDecoration(
                            context,
                            label: _lineNoFieldLabel(context),
                          ),
                          keyboardType: TextInputType.number,
                          controller: txtNo,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return Locales.string(
                                  context, 'please_enter_a_no');
                            }
                            return null;
                          },
                        ),
                        sizedBoxHeight(16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                              List.generate(itemNames.length, (index) {
                            final name = itemNames[index];
                            return ChipTheme(
                              data: ChipThemeData(
                                backgroundColor: kPrimaryColor
                                    .withValues(alpha: dark ? 0.22 : 0.14),
                                side: BorderSide(
                                  color:
                                      kPrimaryColor.withValues(alpha: 0.35),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: appButtonRadius,
                                ),
                              ),
                              child: Chip(
                                deleteIconColor: kPrimaryColor,
                                onDeleted: () {
                                  if (index < itemIds.length) {
                                    itemIds.removeAt(index);
                                  }
                                  itemNames.removeAt(index);
                                  setState(() {});
                                },
                                label: Text(
                                  name,
                                  style: TextStyle(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                        sizedBoxHeight(12),
                        CustomButton(
                          padding: 8,
                          onTap: () {
                            Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => ChooseProducts(
                                  onSelect: (product) {
                                    if (!itemIds
                                        .contains(product['item_id'])) {
                                      itemIds.add(product['item_id']);
                                      itemNames.add(product['name'] ?? '');
                                      setState(() {});
                                    }
                                  },
                                ),
                              ),
                            );
                          },
                          widget: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              LocaleText('add_group_line',
                                  style: textNormalWhiteStyle),
                              const Icon(Icons.add_rounded,
                                  color: kWhiteColor),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_editingComboListLineId != null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () => _clearEditMode(),
                              style: TextButton.styleFrom(
                                foregroundColor: kPrimaryColor,
                              ),
                              child: LocaleText('combo_line_new_line'),
                            ),
                          ),
                        const SizedBox(height: 12),
                        _primaryActionButton(
                          context,
                          busy: isAdding,
                          onPressed: () async {
                            if (!_formKey.currentState!.validate()) return;
                            if (itemIds.isEmpty) {
                              showError(
                                Locales.string(
                                    context, 'please_select_an_item'),
                                context,
                              );
                              return;
                            }
                            if (isAdding) return;
                            ref.read(isAddingProvider.notifier).state = true;
                            await addComboListGroup();
                          },
                          labelKey: _editingComboListLineId != null
                              ? 'update'
                              : 'save',
                        ),
                      ],
                    ),
                  );

                  final formCard = Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: _sectionPanel(
                      context,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(18, 20, 18, 20),
                        child: formInner,
                      ),
                    ),
                  );

                  final linesHeader = Padding(
                    padding: EdgeInsets.fromLTRB(20, 4, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 22,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                color: kPrimaryColor,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: LocaleText(
                                'combo_lines',
                                style: TextStyle(
                                  fontSize: isWide ? 22 : 20,
                                  color: scheme.onSurface,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_effectiveMixMatchGroupId.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(
                                top: 8, left: 14),
                            child: Text(
                              Locales.string(
                                  context, 'combo_line_tap_to_edit_hint'),
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.35,
                                color: scheme.onSurface
                                    .withValues(alpha: 0.58),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );

                  final deleteRow = Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 20),
                    child: Material(
                      color: kTransparentColor,
                      child: InkWell(
                        borderRadius: appButtonRadius,
                        onTap: canRemoveSelected
                            ? () => _confirmRemoveSelectedProductFromLine()
                            : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: EdgeInsets.symmetric(
                              vertical: 14, horizontal: kPaddingMedium),
                          decoration: BoxDecoration(
                            borderRadius: appButtonRadius,
                            border: Border.all(
                              color: scheme.error.withValues(
                                alpha: canRemoveSelected ? 0.55 : 0.2,
                              ),
                            ),
                            color: scheme.error.withValues(
                              alpha: canRemoveSelected ? 0.12 : 0.04,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_isDeletingComboListLine)
                                SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: scheme.error,
                                  ),
                                )
                              else
                                Icon(
                                  Icons.delete_outline_rounded,
                                  color: scheme.error.withValues(
                                    alpha: canRemoveSelected ? 1 : 0.35,
                                  ),
                                  size: 22,
                                ),
                              const SizedBox(width: 10),
                              Text(
                                Locales.string(
                                    context, 'combo_line_remove_button'),
                                style: TextStyle(
                                  color: scheme.error.withValues(
                                    alpha: canRemoveSelected ? 1 : 0.35,
                                  ),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );

                  Widget linesCore({double? height}) {
                    final core = LayoutBuilder(
                      builder: (context, inner) {
                        return _comboLinesAsyncBody(
                          groupsLists,
                          selectedId,
                          inner.maxWidth,
                        );
                      },
                    );
                    final padded = Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: core,
                    );
                    if (height != null) {
                      return SizedBox(height: height, child: padded);
                    }
                    return padded;
                  }

                  Widget linesPanel({double? fixedGridHeight}) {
                    return _sectionPanel(
                      context,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(8, 12, 8, 12),
                        child: fixedGridHeight != null
                            ? linesCore(height: fixedGridHeight)
                            : linesCore(),
                      ),
                    );
                  }

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: SingleChildScrollView(child: formCard),
                        ),
                        Expanded(
                          flex: 7,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              linesHeader,
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(
                                      16, 0, 16, 0),
                                  child: linesPanel(),
                                ),
                              ),
                              deleteRow,
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  final narrowGridH =
                      _narrowComboGridHeight(constraints);
                  return SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: 28),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minWidth: constraints.maxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          formCard,
                          linesHeader,
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                            child: SizedBox(
                              height: narrowGridH,
                              child: linesPanel(
                                fixedGridHeight: narrowGridH - 24,
                              ),
                            ),
                          ),
                          deleteRow,
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
    );
  }

  /// Unique products across all list rows for this combo (no duplicate tiles).
  List<dynamic> getComboGroupListItems(List<dynamic> comboGroupList) {
    final seen = <String>{};
    final out = <dynamic>[];
    for (final comboGroup in comboGroupList) {
      final rowIds = _splitCsvIds(comboGroup['itemIds']);
      for (final rawId in rowIds) {
        final id = rawId.toString();
        if (!seen.add(id)) continue;
        for (final item in items) {
          if (item['item_id']?.toString() == id) {
            out.add(item);
            break;
          }
        }
      }
    }
    return out;
  }

}
