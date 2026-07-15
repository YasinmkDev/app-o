import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:intl/intl.dart';

import '../../../constants.dart';
import '../../../global/global_vars.dart';
import '../inventory_themed_cards.dart';

class MatrixPivot extends StatefulWidget {
  final List posBalances;
  final dynamic selectedBalance;
  final dynamic selectedBranch;
  final dynamic selectedInventoryList;

  const MatrixPivot({
    Key? key,
    required this.posBalances,
    this.selectedBalance,
    this.selectedBranch,
    this.selectedInventoryList,
  }) : super(key: key);

  @override
  State<MatrixPivot> createState() => _MatrixPivotState();
}

class _MatrixPivotState extends State<MatrixPivot> {
  late PivotData _pivotData;
  bool _isLoading = false;
  final NumberFormat _numberFormat = NumberFormat('#,##0.00', 'es');

  @override
  void initState() {
    super.initState();
    _buildPivotData();
  }

  @override
  void didUpdateWidget(MatrixPivot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.posBalances != widget.posBalances ||
        oldWidget.selectedBalance != widget.selectedBalance) {
      _buildPivotData();
    }
  }

  // Helper function to get matrix attribute ID
  String? _getMatrixAttributeId(Map attr) {
    final value = attr["matrixAttributesId"] ??
        attr["matrix_atributes_id"] ??
        attr["matrix_attributes_id"];
    return value?.toString();
  }

  // Helper function to get matrix attribute type
  String? _getMatrixAttributeType(Map attr) {
    final value = attr["matrixAttributesType"] ??
        attr["matrix_atributes_type"] ??
        attr["matrix_attributes_type"];
    return value?.toString();
  }

  // Helper function to get matrix attribute name
  String? _getMatrixAttributeName(Map attr) {
    final value = attr["matrixAttributesName"] ??
        attr["matrix_atributes_name"] ??
        attr["matrix_attributes_name"];
    return value?.toString();
  }

  // Find matrix by itemMatrixId
  Map? _findMatrixByItemMatrixId(String itemMatrixId) {
    try {
      return matrixes.firstWhere(
        (m) => (m["r_item_matrix_id"] ?? m["rItemMatrixId"]) == itemMatrixId,
        orElse: () => <String, dynamic>{},
      );
    } catch (e) {
      return null;
    }
  }

  // Get attributes from matrix
  List<Map> _getAttributesFromMatrix(Map matrix) {
    final attrsStr = matrix["matrix_atributes"];
    if (attrsStr == null || attrsStr.toString().isEmpty ||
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
            final maId = _getMatrixAttributeId(ma);
            return maId != null && maId.trim() == id.trim();
          },
          orElse: () => <String, dynamic>{},
        );
        if (attr.isNotEmpty) {
          attributes.add(attr);
        }
      } catch (e) {
        // Skip if attribute not found
      }
    }

    return attributes;
  }

  // Build row key from attributes (alphabetically sorted by type)
  String _buildRowKey(List<Map> attributes) {
    // Sort alphabetically by type name
    attributes.sort((a, b) {
      final typeA = (_getMatrixAttributeType(a) ?? "").toString();
      final typeB = (_getMatrixAttributeType(b) ?? "").toString();
      return typeA.compareTo(typeB);
    });

    return attributes.map((attr) {
      return (_getMatrixAttributeName(attr) ?? "").toString();
    }).join(",");
  }

  // Get Color attribute name from matrix
  String? _getColorAttributeNameFromMatrix(Map matrix) {
    final attributes = _getAttributesFromMatrix(matrix);
    for (var attr in attributes) {
      final type = _getMatrixAttributeType(attr);
      if (type != null && type.toLowerCase() == "color") {
        return _getMatrixAttributeName(attr);
      }
    }
    return null;
  }

  // Build pivot data - filtered by selectedBalance.itemId
  void _buildPivotData() {
    setState(() {
      _isLoading = true;
    });

    try {
      // Filter balances by selectedBalance.itemId if available
      List filteredBalances = widget.posBalances;
      String? targetItemId;

      if (widget.selectedBalance != null) {
        targetItemId = widget.selectedBalance["itemId"]?.toString();
        if (targetItemId != null && targetItemId.isNotEmpty) {
          filteredBalances = widget.posBalances.where((balance) {
            final balanceItemId = balance["itemId"]?.toString();
            return balanceItemId == targetItemId;
          }).toList();
        }
      }

      if (filteredBalances.isEmpty) {
        _pivotData = PivotData(
          columnHeaders: [],
          rows: [],
          columnTotals: {},
          grandTotal: 0.0,
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Get all Color attribute values for columns (from filtered balances)
      final Set<String> colorValues = {};
      final Map<String, Map> uniqueMatrices = {};
      final Map<String, List<Map>> balancesByMatrix = {};

      for (var balance in filteredBalances) {
        final itemMatrixId = balance["itemMatrixId"]?.toString();
        if (itemMatrixId == null || itemMatrixId.isEmpty) continue;

        final matrix = _findMatrixByItemMatrixId(itemMatrixId);
        if (matrix == null || matrix.isEmpty) continue;

        // Also filter matrices by itemId if selectedBalance is provided
        if (targetItemId != null) {
          final matrixItemId = matrix["item_id"]?.toString();
          if (matrixItemId != targetItemId) continue;
        }

        final colorName = _getColorAttributeNameFromMatrix(matrix);
        if (colorName != null && colorName.isNotEmpty) {
          colorValues.add(colorName);
        }

        if (!uniqueMatrices.containsKey(itemMatrixId)) {
          uniqueMatrices[itemMatrixId] = matrix;
          balancesByMatrix[itemMatrixId] = [];
        }
        balancesByMatrix[itemMatrixId]!.add(balance);
      }

      final columnHeaders = colorValues.toList()..sort();

      if (columnHeaders.isEmpty) {
        _pivotData = PivotData(
          columnHeaders: [],
          rows: [],
          columnTotals: {},
          grandTotal: 0.0,
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Build rows
      final List<PivotRow> rows = [];
      final Map<String, double> columnTotals = {};

      for (var colorHeader in columnHeaders) {
        columnTotals[colorHeader] = 0.0;
      }

      for (var entry in uniqueMatrices.entries) {
        final itemMatrixId = entry.key;
        final matrix = entry.value;

        final attributes = _getAttributesFromMatrix(matrix);
        if (attributes.isEmpty) continue;

        final rowKey = _buildRowKey(attributes);
        final Map<String, double> columnBalances = {};

        // Find matching Color attribute name
        final colorAttributeName = _getColorAttributeNameFromMatrix(matrix);
        if (colorAttributeName == null) continue;

        // Calculate balance for this matrix
        double matrixBalance = 0.0;
        final balances = balancesByMatrix[itemMatrixId] ?? [];
        for (var bal in balances) {
          final balanceValue = bal["balance"];
          if (balanceValue != null) {
            if (balanceValue is num) {
              matrixBalance += balanceValue.toDouble();
            } else if (balanceValue is String) {
              matrixBalance += double.tryParse(balanceValue) ?? 0.0;
            }
          }
        }

        // Place the balance only in the column matching this matrix's color
        for (var colorHeader in columnHeaders) {
          if (colorAttributeName == colorHeader) {
            columnBalances[colorHeader] = matrixBalance;
            // Add to column total (only if visible/non-zero)
            if (matrixBalance != 0.0) {
              columnTotals[colorHeader] =
                  (columnTotals[colorHeader] ?? 0.0) + matrixBalance;
            }
          } else {
            columnBalances[colorHeader] = 0.0;
          }
        }

        // Calculate row total (sum of visible/non-zero values)
        double rowTotal = 0.0;
        for (var balance in columnBalances.values) {
          if (balance != 0.0) {
            rowTotal += balance;
          }
        }

        rows.add(PivotRow(
          rowKey: rowKey,
          columnBalances: columnBalances,
          rowTotal: rowTotal,
        ));
      }

      // Sort rows by row key
      rows.sort((a, b) => a.rowKey.compareTo(b.rowKey));

      // Calculate grand total (sum of all visible values)
      double grandTotal = 0.0;
      for (var total in columnTotals.values) {
        grandTotal += total;
      }

      _pivotData = PivotData(
        columnHeaders: columnHeaders,
        rows: rows,
        columnTotals: columnTotals,
        grandTotal: grandTotal,
      );
    } catch (e) {
      print("Error building pivot data: $e");
      _pivotData = PivotData(
        columnHeaders: [],
        rows: [],
        columnTotals: {},
        grandTotal: 0.0,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: kPrimaryColor,
        ),
      );
    }

    if (widget.selectedBalance == null) {
      return Center(
        child: Text(
          Locales.string(context, 'please_select_inventory'),
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_pivotData.columnHeaders.isEmpty || _pivotData.rows.isEmpty) {
      return Center(
        child: Text(
          Locales.string(context, 'no_item'),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;

    Widget cellChip(String header, double value) {
      final text = value != 0.0 ? _numberFormat.format(value) : '0';
      return Container(
        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              header,
              style: TextStyle(
                fontSize: textSmallStyle.fontSize,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            inventoryQuantityPill(
              context,
              value,
              displayText: text,
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(10, 8, 10, 16),
      children: [
        ..._pivotData.rows.map((row) {
          return Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: InventoryThemedPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.rowKey,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _pivotData.columnHeaders
                        .map((h) => cellChip(h, row.columnBalances[h] ?? 0))
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  Divider(color: scheme.outlineVariant.withValues(alpha: 0.4)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        Locales.string(context, 'total'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      inventoryQuantityPill(
                        context,
                        row.rowTotal,
                        displayText: row.rowTotal != 0.0
                            ? _numberFormat.format(row.rowTotal)
                            : '0',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        InventoryThemedPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Locales.string(context, 'matrix_pivot'),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _pivotData.columnHeaders.map((h) {
                  final t = _pivotData.columnTotals[h] ?? 0.0;
                  return cellChip(h, t);
                }).toList(),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    Locales.string(context, 'grand_total'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  inventoryQuantityPill(
                    context,
                    _pivotData.grandTotal,
                    displayText: _pivotData.grandTotal != 0.0
                        ? _numberFormat.format(_pivotData.grandTotal)
                        : '0',
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Data classes
class PivotRow {
  final String rowKey;
  final Map<String, double> columnBalances;
  final double rowTotal;

  PivotRow({
    required this.rowKey,
    required this.columnBalances,
    required this.rowTotal,
  });
}

class PivotData {
  final List<String> columnHeaders;
  final List<PivotRow> rows;
  final Map<String, double> columnTotals;
  final double grandTotal;

  PivotData({
    required this.columnHeaders,
    required this.rows,
    required this.columnTotals,
    required this.grandTotal,
  });
}
