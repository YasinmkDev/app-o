// matrix dialog
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../../../constants.dart';
import '../../../data/matrix_data_source.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../models/order_line.dart';
import '../../../services/api_services.dart';
import '../../../utils.dart';

String? _matrixAttributeId(Map attr) {
  final value = attr["matrix_atributes_id"] ??
      attr["matrixAttributesId"] ??
      attr["matrix_attributes_id"];
  return value?.toString();
}

String? _matrixAttributeType(Map attr) {
  final value = attr["matrix_atributes_type"] ??
      attr["matrixAttributesType"] ??
      attr["matrix_attributes_type"];
  return value?.toString();
}

String? _matrixAttributeName(Map attr) {
  final value = attr["matrix_atributes_name"] ??
      attr["matrixAttributesName"] ??
      attr["matrix_attributes_name"];
  return value?.toString();
}

double _matrixAttributePrice(Map attr) {
  return getDisplayPriceForItem(Map<String, dynamic>.from(attr));
}

String? _getItemMatrixIdFromBalance(Map balance) {
  final value = balance["itemMatrixId"] ??
      balance["item_matrix_id"] ??
      balance["itemMatrixID"] ??
      balance["r_item_matrix_id"] ??
      balance["rItemMatrixId"];
  return value?.toString();
}

String? _getMatrixIdFromMatrix(Map matrix) {
  final value = matrix["item_matrix_id"] ??
      matrix["itemMatrixId"] ??
      matrix["itemMatrixID"] ??
      matrix["r_item_matrix_id"] ??
      matrix["rItemMatrixId"];
  return value?.toString();
}

double _getBalanceValue(Map balance) {
  final value = balance["balance"];
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

void _normalizeMatrixAttribute(Map attr) {
  attr["matrix_atributes_id"] ??= _matrixAttributeId(attr) ?? "";
  attr["matrix_atributes_type"] ??= _matrixAttributeType(attr) ?? "";
  attr["matrix_atributes_name"] ??= _matrixAttributeName(attr) ?? "";
}

void _normalizeMatrixAttributes(List attrs) {
  for (final attr in attrs) {
    if (attr is Map) {
      _normalizeMatrixAttribute(attr);
    }
  }
}

List<Map> _getAttributesFromMatrix(Map matrix) {
  final attrsStr = matrix["matrix_atributes"];
  if (attrsStr == null ||
      attrsStr.toString().isEmpty ||
      attrsStr.toString().toLowerCase() == "null") {
    return [];
  }

  final attrIds = attrsStr.toString().split(",").map((s) => s.trim()).toList();
  final List<Map> attributes = [];
  for (var id in attrIds) {
    if (id.isEmpty) continue;
    try {
      final attr = matrixAttributes.firstWhere(
        (ma) {
          final maId = _matrixAttributeId(ma);
          return maId != null && maId.trim() == id.trim();
        },
        orElse: () => <String, dynamic>{},
      );
      if (attr.isNotEmpty) {
        attributes.add(attr);
      }
    } catch (_) {}
  }
  return attributes;
}

String _buildMatrixLabel(Map matrix) {
  final label = matrix["matrix_atributes_name"] ??
      matrix["matrixAttributesName"] ??
      matrix["matrix_attributes_name"];
  final labelStr = label?.toString() ?? "";
  if (labelStr.trim().isNotEmpty) return labelStr;

  final attributes = _getAttributesFromMatrix(matrix);
  if (attributes.isEmpty) return "";

  attributes.sort((a, b) {
    final typeA = (_matrixAttributeType(a) ?? "").toString();
    final typeB = (_matrixAttributeType(b) ?? "").toString();
    return typeA.compareTo(typeB);
  });

  return attributes
      .map((attr) => (_matrixAttributeName(attr) ?? "").toString())
      .where((name) => name.trim().isNotEmpty)
      .join(", ");
}

/// Returns a normalized copy of [matrix] with the id fields
/// (`r_item_matrix_id`, `item_matrix_id`, `itemMatrixId`) and a display label
/// (`matrix_atributes_name`) populated. For callers outside this file
/// (e.g. inventory counting) that need a variant's id/name.
Map<String, dynamic> normalizeMatrixMeta(Map matrix) {
  final normalized = Map<String, dynamic>.from(matrix);
  _normalizeMatrixMeta(normalized);
  return normalized;
}

void _normalizeMatrixMeta(Map<String, dynamic> matrix) {
  final preferredId = matrix["item_matrix_id"] ??
      matrix["itemMatrixId"] ??
      matrix["itemMatrixID"] ??
      matrix["r_item_matrix_id"] ??
      matrix["rItemMatrixId"];
  if (preferredId != null && preferredId.toString().trim().isNotEmpty) {
    final idStr = preferredId.toString();
    // Ensure both fields exist for downstream matching.
    matrix["r_item_matrix_id"] = idStr;
    matrix["item_matrix_id"] = idStr;
    matrix["itemMatrixId"] = idStr;
  }

  final name = (matrix["matrix_atributes_name"] ??
          matrix["matrixAttributesName"] ??
          matrix["matrix_attributes_name"])
      ?.toString()
      .trim();
  if (name == null || name.isEmpty) {
    matrix["matrix_atributes_name"] = _buildMatrixLabel(matrix);
  }
}

Widget showMatrixDialog(
    BuildContext context,
    List matrixesList,
    item, {
      required VoidCallback onTap,
      required VoidCallback onCloseTapped,
      required posOrderLines,
      required matrixDataGridController,
      bool multipleSelection = false,
      String? itemId,
      void Function(List<Map<String, dynamic>> selections)? onMultipleSelection,
    }) {
  List allMatrixes = matrixesList;
  List attributeIds = [];
  List allHelpingMatrixAttributes = [];
  List allMatrixAttributes = [];
  List maTypesList = [];
  List maIdsList = [];
  String maNames = "";
  double maTotalPrice = 0.0;

  /// split matrix attributes ids and store in separate list:
  for (var matrix in matrixesList) {
    final matrixAttrsStr = matrix["matrix_atributes"];
    if (matrixAttrsStr == null ||
        matrixAttrsStr.toString().isEmpty ||
        matrixAttrsStr.toString().toLowerCase() == "null") {
      continue;
    }
    List splits = matrixAttrsStr.toString().split(",");
    for (var split in splits) {
      String trimmedSplit = split.trim();
      if (trimmedSplit.isNotEmpty && !(attributeIds.contains(trimmedSplit))) {
        attributeIds.add(trimmedSplit);
      }
    }
  }

  /// now for every attribute id that we splitted i get the matrix attribute and store it in
  /// allMatrixAttributes list:
  for (var attId in attributeIds) {
    String trimmedAttId = attId.trim();
    for (var ma in matrixAttributes) {
      final maId = _matrixAttributeId(ma);
      if (maId != null && maId.trim() == trimmedAttId) {
        _normalizeMatrixAttribute(ma);
        allMatrixAttributes.add(ma);
        allHelpingMatrixAttributes.add(ma);
        maIdsList.add(maId.trim());
        final maType = _matrixAttributeType(ma);
        if (maType != null && !(maTypesList.contains(maType))) {
          maTypesList.add(maType);
        }
      }
    }
  }

  int selectedIndex = -1;
  int selectedMaIndex = 0;

  allMatrixAttributes = maTypesList.isEmpty
      ? []
      : allMatrixAttributes.where((element) {
          return _matrixAttributeType(element) == maTypesList[selectedMaIndex];
        }).toList();

  _normalizeMatrixAttributes(allMatrixAttributes);
  allMatrixAttributes = sortAnything(allMatrixAttributes, "matrix_atributes_name");

  MatrixDataSource matrixDataSource =
  MatrixDataSource(matrixes: allMatrixAttributes);

  /// order line
  OrderLine orderLine = posOrderLines.firstWhere(
        (element) => element.itemId == item["item_id"],
    orElse: () => OrderLine(itemId: "", matrix: {}),
  );

  String matrixAttributeId = "";

  // Track all selected attribute IDs for cascading filtering (initialized once)
  List<String> selectedAttributeIds = [];

  // In-dialog mode: bulk quantity table vs single cascading selection. The
  // caller's `multipleSelection` (e.g. the MultipleMatrixSaleSelection
  // administration) only sets the default; the user can switch modes when the
  // caller provides `onMultipleSelection`.
  bool bulkMode = multipleSelection;

  return StatefulBuilder(builder: (context, setMatrixState) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final bool showSfGrid = (getLocalAdministrationByName(
            showMatrixAsGridKey)?["administrationValue"] ==
        "true");

    // maNames keeps a leading comma; names align with maTypesList order.
    final List<String> selectedNames = maNames.isEmpty
        ? <String>[]
        : maNames.substring(1).split(",").map((s) => s.trim()).toList();
    final bool selectionComplete = maNames.isNotEmpty &&
        maNames.split(",").length - 1 == maTypesList.length;
    final int availableCount = selectedAttributeIds.isEmpty
        ? allHelpingMatrixAttributes.length
        : _countRemainingAttributes(allMatrixes, selectedAttributeIds);

    void selectAttribute(int index) {
      List split = maNames.split(",");
      if (split.length - 1 == maTypesList.length) return;
      setMatrixState(() {
        String? selectedId = _matrixAttributeId(allMatrixAttributes[index]);
        if (selectedId == null || selectedId.isEmpty) return;

        selectedAttributeIds.add(selectedId);
        selectedIndex = index;
        matrixAttributeId = "$matrixAttributeId,$selectedId";
        maNames =
            "$maNames,${_matrixAttributeName(allMatrixAttributes[index])}";
        maTotalPrice += _matrixAttributePrice(allMatrixAttributes[index]);

        if (selectedMaIndex < maTypesList.length - 1) {
          selectedMaIndex += 1;
          allMatrixAttributes = filterMatrixAttributesBySelected(
            allMatrixes,
            selectedAttributeIds,
            maTypesList[selectedMaIndex],
          );
          _normalizeMatrixAttributes(allMatrixAttributes);
          allMatrixAttributes =
              sortAnything(allMatrixAttributes, "matrix_atributes_name");
          matrixDataSource = MatrixDataSource(matrixes: allMatrixAttributes);
          selectedIndex = -1;
        }
      });
    }

    void selectType(int index) {
      // Completed steps (or the next one up) are tappable; skipping ahead
      // would desync the picked names from their attribute types.
      if (index > selectedNames.length) return;
      setMatrixState(() {
        // Going backwards restarts the cascading selection.
        if (index < selectedMaIndex) {
          selectedAttributeIds.clear();
          matrixAttributeId = "";
          maNames = "";
          maTotalPrice = 0.0;
        }

        selectedMaIndex = index;
        selectedIndex = -1;

        if (selectedAttributeIds.isNotEmpty) {
          allMatrixAttributes = filterMatrixAttributesBySelected(
            allMatrixes,
            selectedAttributeIds,
            maTypesList[selectedMaIndex],
          );
        } else {
          allMatrixAttributes = allHelpingMatrixAttributes.where((element) {
            return _matrixAttributeType(element) ==
                maTypesList[selectedMaIndex];
          }).toList();
        }

        _normalizeMatrixAttributes(allMatrixAttributes);
        allMatrixAttributes =
            sortAnything(allMatrixAttributes, "matrix_atributes_name");
        matrixDataSource = MatrixDataSource(matrixes: allMatrixAttributes);
      });
    }

    void clearSelection() {
      setMatrixState(() {
        selectedAttributeIds.clear();
        maNames = "";
        maTotalPrice = 0.0;
        selectedIndex = -1;
        selectedMaIndex = 0;
        matrixAttributeId = "";
        allMatrixAttributes = maTypesList.isEmpty
            ? []
            : allHelpingMatrixAttributes.where((element) {
                return _matrixAttributeType(element) ==
                    maTypesList[selectedMaIndex];
              }).toList();
        _normalizeMatrixAttributes(allMatrixAttributes);
        allMatrixAttributes =
            sortAnything(allMatrixAttributes, "matrix_atributes_name");
        matrixDataSource = MatrixDataSource(matrixes: allMatrixAttributes);
      });
    }

    void confirmSelection() {
      Map? selectedMatrix = allMatrixes.firstWhere(
        (element) {
          if (selectedAttributeIds.isEmpty) return false;
          List matrixAttrs = element["matrix_atributes"].toString().split(",");
          return selectedAttributeIds.every(
            (selectedId) =>
                matrixAttrs.any((attr) => attr.trim() == selectedId.trim()),
          );
        },
        orElse: () => null,
      );

      // Callers that supply onMultipleSelection create the order line
      // themselves (one line per variant); route the single pick through the
      // same channel so both modes commit consistently.
      if (onMultipleSelection != null) {
        Navigator.of(context, rootNavigator: true).pop();
        if (selectedMatrix != null) {
          final normalized = Map<String, dynamic>.from(selectedMatrix);
          _normalizeMatrixMeta(normalized);
          onMultipleSelection([
            {"matrix": normalized, "quantity": 1.0},
          ]);
        }
        onTap();
        return;
      }

      if (selectedMatrix != null) {
        orderLine.matrix = selectedMatrix;
        addItemMatrix(selectedMatrix, orderLine.orderLineId);
      }

      onTap();
      Navigator.pop(context);
    }

    Widget buildStepTile(int index) {
      final bool isActive = selectedMaIndex == index;
      final bool isDone = index < selectedNames.length;
      final bool isReachable = index <= selectedNames.length;
      final String chosenName = isDone ? selectedNames[index] : "";

      return Material(
        color: isActive
            ? colorScheme.primary
            : isDone
                ? colorScheme.primaryContainer.withValues(alpha: 0.5)
                : colorScheme.surface,
        borderRadius: roundedRadiusBy15,
        child: InkWell(
          borderRadius: roundedRadiusBy15,
          onTap: () => selectType(index),
          child: Container(
            constraints: const BoxConstraints(minHeight: kMinTouchTarget),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: roundedRadiusBy15,
              border: Border.all(
                color: isActive
                    ? kTransparentColor
                    : colorScheme.outline.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? colorScheme.onPrimary.withValues(alpha: 0.2)
                        : isDone
                            ? colorScheme.primary
                            : colorScheme.surfaceContainerHighest,
                  ),
                  child: Center(
                    child: isDone && !isActive
                        ? Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: colorScheme.onPrimary,
                          )
                        : Text(
                            "${index + 1}",
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isActive
                                  ? colorScheme.onPrimary
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        maTypesList[index].toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? colorScheme.onPrimary
                              : isReachable
                                  ? colorScheme.onSurface
                                  : colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.6),
                        ),
                      ),
                      if (chosenName.isNotEmpty)
                        Text(
                          chosenName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isActive
                                ? colorScheme.onPrimary.withValues(alpha: 0.85)
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget buildValueChip(int index) {
      final attr = allMatrixAttributes[index];
      final String name =
          (attr["matrix_atributes_name"] ?? _matrixAttributeName(attr) ?? "")
              .toString();
      final double price = _matrixAttributePrice(attr);
      final bool isSelected = selectedIndex == index;

      return Material(
        color: isSelected ? colorScheme.primaryContainer : colorScheme.surface,
        borderRadius: roundedRadiusBy15,
        child: InkWell(
          borderRadius: roundedRadiusBy15,
          onTap: () => selectAttribute(index),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: roundedRadiusBy15,
              border: Border.all(
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.outline.withValues(alpha: 0.25),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurface,
                        ),
                      ),
                      if (price > 0)
                        Text(
                          "+${Utils.formatPrice(price)}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isSelected
                                ? colorScheme.onPrimaryContainer
                                    .withValues(alpha: 0.8)
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: colorScheme.primary,
                  ),
              ],
            ),
          ),
        ),
      );
    }

    Widget buildValuesPanel() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  maTypesList.isEmpty
                      ? ""
                      : maTypesList[selectedMaIndex].toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  borderRadius: fullRoundedRadius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LocaleText(
                      'available_matrixes',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      " ($availableCount)",
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: showSfGrid
                ? SfDataGridTheme(
                    data: SfDataGridThemeData(
                      headerColor: colorScheme.surfaceContainerHighest,
                      sortIconColor: colorScheme.onSurfaceVariant,
                    ),
                    child: SfDataGrid(
                      verticalScrollController: matrixDataGridController,
                      highlightRowOnHover: true,
                      allowColumnsResizing: true,
                      allowSorting: true,
                      allowFiltering: true,
                      showSortNumbers: true,
                      source: matrixDataSource,
                      columnWidthMode: ColumnWidthMode.fill,
                      onCellTap: (details) {
                        if (details.rowColumnIndex.rowIndex > 0) {
                          selectAttribute(details.rowColumnIndex.rowIndex - 1);
                        }
                      },
                      columns: <GridColumn>[
                        GridColumn(
                          columnName: 'Name',
                          label: Container(
                            padding: paddingBy5,
                            alignment: Alignment.center,
                            child: LocaleText(
                              'Name',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : allMatrixAttributes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.grid_view_rounded,
                              size: 40,
                              color: colorScheme.outline,
                            ),
                            const SizedBox(height: kPaddingSmall),
                            LocaleText(
                              'no_item',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.only(bottom: kPaddingSmall),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 200,
                          mainAxisExtent: 56,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: allMatrixAttributes.length,
                        itemBuilder: (context, index) => buildValueChip(index),
                      ),
          ),
        ],
      );
    }

    Widget buildSummaryBar() {
      return Container(
        margin: const EdgeInsets.fromLTRB(
            kPaddingMedium, 0, kPaddingMedium, kPaddingMedium),
        padding: const EdgeInsets.symmetric(
            horizontal: kPaddingMedium, vertical: 10),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer.withValues(alpha: 0.3),
          borderRadius: roundedRadiusBy15,
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              size: 18,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: selectedNames
                    .where((name) => name.isNotEmpty)
                    .map(
                      (name) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius: fullRoundedRadius,
                          border: Border.all(
                            color: colorScheme.outline.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          name,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            if (maTotalPrice > 0) ...[
              const SizedBox(width: kPaddingMedium),
              Text(
                Utils.formatPrice(maTotalPrice),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
      );
    }

    // Mode switching needs a caller that can commit bulk selections.
    final bool canToggleMode = onMultipleSelection != null;

    Widget buildModeChip(String labelKey, bool value) {
      final bool active = bulkMode == value;
      return InkWell(
        borderRadius: fullRoundedRadius,
        onTap: active ? null : () => setMatrixState(() => bulkMode = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active ? colorScheme.primary : kTransparentColor,
            borderRadius: fullRoundedRadius,
          ),
          child: LocaleText(
            labelKey,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: active
                  ? colorScheme.onPrimary
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    Widget buildModeToggle() {
      return Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
          borderRadius: fullRoundedRadius,
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            buildModeChip('options', false),
            buildModeChip('bulk', true),
          ],
        ),
      );
    }

    final double dialogWidth =
        (getWidth(context) * 0.9).clamp(320.0, 1000.0).toDouble();
    final double dialogHeight =
        (getHeight(context) * 0.85).clamp(420.0, 720.0).toDouble();

    return Dialog(
      backgroundColor: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy30),
      insetPadding: const EdgeInsets.all(kPaddingMedium),
      child: SizedBox(
        width: dialogWidth,
        height: dialogHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: item name + subtitle + close affordance.
            Padding(
              padding: const EdgeInsets.fromLTRB(kPaddingLarge, kPaddingMedium,
                  kPaddingMedium, kPaddingMedium),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item["name"] ?? "",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        LocaleText(
                          bulkMode ? 'matrixes' : 'options',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canToggleMode) ...[
                    buildModeToggle(),
                    const SizedBox(width: kPaddingSmall),
                  ],
                  IconButton(
                    onPressed: onCloseTapped,
                    tooltip: Locales.string(context, 'close'),
                    icon: Icon(
                      Icons.close_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: colorScheme.outline.withValues(alpha: 0.15),
            ),

            // Body: step rail (attribute types) + value grid.
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(kPaddingMedium),
                child: bulkMode
                    ? _MultipleMatrixSelectionWidget(
                        matrixesList: matrixesList,
                        itemId: itemId ?? item["item_id"]?.toString(),
                        onMultipleSelection: onMultipleSelection,
                        onCloseTapped: onCloseTapped,
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: isMobileView ? 170.0 : 250.0,
                            child: Container(
                              padding: const EdgeInsets.all(kPaddingSmall),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.35),
                                borderRadius: roundedRadiusBy15,
                                border: Border.all(
                                  color: colorScheme.outline
                                      .withValues(alpha: 0.12),
                                ),
                              ),
                              child: ListView.separated(
                                itemCount: maTypesList.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: kPaddingSmall),
                                itemBuilder: (context, index) =>
                                    buildStepTile(index),
                              ),
                            ),
                          ),
                          const SizedBox(width: kPaddingMedium),
                          Expanded(child: buildValuesPanel()),
                        ],
                      ),
              ),
            ),

            if (!bulkMode) ...[
              if (selectedNames.isNotEmpty) buildSummaryBar(),
              Divider(
                height: 1,
                color: colorScheme.outline.withValues(alpha: 0.15),
              ),
              _MatrixDialogActions(
                clearLabelKey: 'clear_selection',
                onClear: clearSelection,
                onClose: onCloseTapped,
                confirmLabelKey: 'confirm',
                onConfirm: selectionComplete ? confirmSelection : null,
                confirmTrailing:
                    maTotalPrice > 0 ? Utils.formatPrice(maTotalPrice) : null,
              ),
            ],
          ],
        ),
      ),
    );
  });
}

/// Shared footer for the matrix dialogs: tertiary clear action on the start
/// side, outlined close and filled confirm on the end side. Wraps onto extra
/// lines instead of overflowing when the dialog is narrow.
class _MatrixDialogActions extends StatelessWidget {
  const _MatrixDialogActions({
    required this.clearLabelKey,
    required this.onClear,
    required this.onClose,
    required this.confirmLabelKey,
    required this.onConfirm,
    this.confirmTrailing,
    this.padding = const EdgeInsets.all(kPaddingMedium),
  });

  final String clearLabelKey;
  final VoidCallback onClear;
  final VoidCallback onClose;
  final String confirmLabelKey;

  /// Disabled when null.
  final VoidCallback? onConfirm;

  /// Optional extra text (e.g. total price) shown after the confirm label.
  final String? confirmTrailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final Widget clearButton = TextButton.icon(
      onPressed: onClear,
      icon: const Icon(Icons.restart_alt_rounded, size: 18),
      label: LocaleText(clearLabelKey),
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.onSurfaceVariant,
        minimumSize: const Size(0, kMinTouchTargetPrimary),
        padding: const EdgeInsets.symmetric(horizontal: kPaddingMedium),
      ),
    );

    final Widget closeButton = OutlinedButton(
      onPressed: onClose,
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.onSurface,
        side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.4)),
        minimumSize: const Size(110, kMinTouchTargetPrimary),
        padding: const EdgeInsets.symmetric(horizontal: kPaddingLarge),
      ),
      child: LocaleText('close'),
    );

    final Widget confirmButton = FilledButton.icon(
      onPressed: onConfirm,
      icon: const Icon(Icons.check_rounded, size: 18),
      style: FilledButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        minimumSize: const Size(150, kMinTouchTargetPrimary),
        padding: const EdgeInsets.symmetric(horizontal: kPaddingLarge),
      ),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LocaleText(confirmLabelKey),
          if (confirmTrailing != null && confirmTrailing!.isNotEmpty)
            Text(" · ${confirmTrailing!}"),
        ],
      ),
    );

    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 560) {
            return Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: kPaddingSmall,
              children: [clearButton, closeButton, confirmButton],
            );
          }
          return Row(
            children: [
              clearButton,
              const Spacer(),
              closeButton,
              const SizedBox(width: 12),
              confirmButton,
            ],
          );
        },
      ),
    );
  }
}

class _MultipleMatrixSelectionWidget extends StatefulWidget {
  const _MultipleMatrixSelectionWidget({
    required this.matrixesList,
    required this.itemId,
    required this.onMultipleSelection,
    required this.onCloseTapped,
  });

  final List matrixesList;
  final String? itemId;
  final void Function(List<Map<String, dynamic>> selections)? onMultipleSelection;
  final VoidCallback onCloseTapped;

  @override
  State<_MultipleMatrixSelectionWidget> createState() =>
      _MultipleMatrixSelectionWidgetState();
}

class _MultipleMatrixSelectionWidgetState
    extends State<_MultipleMatrixSelectionWidget> {
  late final List<Map<String, dynamic>> _matrixRows;
  final Map<String, TextEditingController> _qtyControllers = {};
  final Map<String, double> _balanceByMatrix = {};
  bool _balancesLoading = true;

  @override
  void initState() {
    super.initState();
    _matrixRows = widget.matrixesList
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
    _matrixRows.sort(
        (a, b) => _buildMatrixLabel(a).compareTo(_buildMatrixLabel(b)));
    _loadBalances();
  }

  @override
  void dispose() {
    for (final c in _qtyControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _matrixKeyFor(Map<String, dynamic> matrix, int index) {
    // Use row index to avoid collisions when matrix IDs are missing or shared.
    return 'idx_$index';
  }

  Future<void> _loadBalances() async {
    final itemId = widget.itemId;
    if (itemId == null || itemId.trim().isEmpty) {
      setState(() {
        _balancesLoading = false;
      });
      return;
    }

    try {
      final balances = await getAllInventoryBalancesByDynamicFilter(itemId);
      for (final bal in balances) {
        if (bal is! Map) continue;
        final matrixId = _getItemMatrixIdFromBalance(bal);
        if (matrixId == null || matrixId.isEmpty) continue;
        _balanceByMatrix[matrixId] =
            (_balanceByMatrix[matrixId] ?? 0.0) + _getBalanceValue(bal);
      }
    } catch (_) {
      // ignore errors, show 0
    } finally {
      if (mounted) {
        setState(() {
          _balancesLoading = false;
        });
      }
    }
  }

  Widget _buildHeaderCell(String text, {double flex = 1}) {
    return Expanded(
      flex: flex.toInt(),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
        ),
      ),
    );
  }

  Widget _buildRowCell(Widget child, {double flex = 1}) {
    return Expanded(
      flex: flex.toInt(),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: roundedRadiusBy10,
          ),
          child: Row(
            children: [
              _buildHeaderCell(Locales.string(context, "matrix_name"), flex: 3),
              _buildHeaderCell(Locales.string(context, "quantity"), flex: 1),
              _buildHeaderCell(Locales.string(context, "inventory_quantity"),
                  flex: 1),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            itemCount: _matrixRows.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final matrix = _matrixRows[index];
              final key = _matrixKeyFor(matrix, index);
              _qtyControllers[key] ??= TextEditingController(text: "0");

              final matrixId = _getMatrixIdFromMatrix(matrix);
              final balance =
                  matrixId != null ? _balanceByMatrix[matrixId] ?? 0.0 : 0.0;

              return Row(
                children: [
                  _buildRowCell(
                    Text(
                      _buildMatrixLabel(matrix),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    flex: 3,
                  ),
                  _buildRowCell(
                    TextField(
                      controller: _qtyControllers[key],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: kPaddingSmall, vertical: kPaddingSmall),
                        filled: true,
                        fillColor: colorScheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: roundedRadiusBy5,
                          borderSide: BorderSide(color: colorScheme.outline),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: roundedRadiusBy5,
                          borderSide: BorderSide(color: colorScheme.outline),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: roundedRadiusBy5,
                          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
                        ),
                      ),
                    ),
                    flex: 1,
                  ),
                  _buildRowCell(
                    _balancesLoading
                        ? const Center(
                            child: CupertinoActivityIndicator(),
                          )
                        : Text(
                            balance.toString(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: balance < 0
                                  ? colorScheme.error
                                  : colorScheme.secondary,
                            ),
                          ),
                    flex: 1,
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        _MatrixDialogActions(
          padding: EdgeInsets.zero,
          clearLabelKey: 'clear',
          onClear: () {
            for (final c in _qtyControllers.values) {
              c.text = "0";
            }
            setState(() {});
          },
          onClose: widget.onCloseTapped,
          confirmLabelKey: 'ok',
          onConfirm: () {
            FocusScope.of(context).unfocus();
            final selections = <Map<String, dynamic>>[];
            for (int i = 0; i < _matrixRows.length; i++) {
              final matrix = _matrixRows[i];
              final key = _matrixKeyFor(matrix, i);
              final qtyText = _qtyControllers[key]?.text ?? "0";
              final qty = double.tryParse(qtyText) ?? 0.0;
              if (qty > 0) {
                final normalized = Map<String, dynamic>.from(matrix);
                _normalizeMatrixMeta(normalized);
                selections.add({
                  "matrix": normalized,
                  "quantity": qty,
                });
              }
            }
            Navigator.of(context, rootNavigator: true).pop();
            widget.onMultipleSelection?.call(selections);
          },
        ),
      ],
    );
  }
}

List filterMatrixAttributesBySelected(
    List matrixes, List<String> selectedAttributeIds, String targetType) {
  // Step 1: Filter matrices that contain ALL selected attribute IDs
  List filteredMatrices = matrixes.where((matrix) {
    final matrixAttrsStr = matrix["matrix_atributes"];
    if (matrixAttrsStr == null ||
        matrixAttrsStr.toString().isEmpty ||
        matrixAttrsStr.toString().toLowerCase() == "null") {
      return false;
    }
    List matrixAttrs = matrixAttrsStr.toString().split(",");
    return selectedAttributeIds.every((selectedId) =>
        matrixAttrs.any((attr) => attr.trim() == selectedId.trim()));
  }).toList();

  // Step 2: Extract all attribute IDs from filtered matrices (excluding already selected ones)
  Set<String> availableAttributeIds = {};
  for (var matrix in filteredMatrices) {
    final matrixAttrsStr = matrix["matrix_atributes"];
    if (matrixAttrsStr == null ||
        matrixAttrsStr.toString().isEmpty ||
        matrixAttrsStr.toString().toLowerCase() == "null") {
      continue;
    }
    List attrs = matrixAttrsStr.toString().split(",");
    for (var attr in attrs) {
      String trimmedAttr = attr.trim();
      if (trimmedAttr.isNotEmpty && !selectedAttributeIds.contains(trimmedAttr)) {
        availableAttributeIds.add(trimmedAttr);
      }
    }
  }

  // Step 3: Map to matrix attributes and filter by target type
  List result = [];
  for (var attrId in availableAttributeIds) {
    for (var ma in matrixAttributes) {
      final maId = _matrixAttributeId(ma);
      if (maId != null && maId.trim() == attrId.trim()) {
        _normalizeMatrixAttribute(ma);
        final maType = _matrixAttributeType(ma);
        if (maType != null && maType == targetType) {
          // Avoid duplicates
          if (!result.any((existing) =>
          _matrixAttributeId(existing)?.trim() == maId.trim())) {
            result.add(ma);
          }
        }
      }
    }
  }

  return result;
}

int _countRemainingAttributes(List matrixes, List<String> selectedAttributeIds) {
  // Count all available attribute IDs across remaining types (excluding selected).
  final filteredMatrices = matrixes.where((matrix) {
    final matrixAttrsStr = matrix["matrix_atributes"];
    if (matrixAttrsStr == null ||
        matrixAttrsStr.toString().isEmpty ||
        matrixAttrsStr.toString().toLowerCase() == "null") {
      return false;
    }
    final matrixAttrs = matrixAttrsStr.toString().split(",");
    return selectedAttributeIds.every((selectedId) =>
        matrixAttrs.any((attr) => attr.trim() == selectedId.trim()));
  }).toList();

  final Set<String> availableAttributeIds = {};
  for (var matrix in filteredMatrices) {
    final matrixAttrsStr = matrix["matrix_atributes"];
    if (matrixAttrsStr == null ||
        matrixAttrsStr.toString().isEmpty ||
        matrixAttrsStr.toString().toLowerCase() == "null") {
      continue;
    }
    final attrs = matrixAttrsStr.toString().split(",");
    for (var attr in attrs) {
      final trimmed = attr.trim();
      if (trimmed.isNotEmpty && !selectedAttributeIds.contains(trimmed)) {
        availableAttributeIds.add(trimmed);
      }
    }
  }
  return availableAttributeIds.length;
}






