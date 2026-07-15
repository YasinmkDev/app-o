import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:signature/signature.dart';

import '../../../../constants.dart';
import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import '../../../../services/inventory counting services/i_c_api_services.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/reusable_input.dart';
import '../../../catalogs/choose_products.dart';
import '../../../orders/components/matrix_component.dart';
import '../../models/item.dart';
import '../inventory management/update_item_inventory.dart';
import '../wms/select_wms_entries.dart';

class CountingPage extends StatefulWidget {
  final Map inventoryCounting;
  final bool isEditing;

  const CountingPage({
    Key? key,
    required this.inventoryCounting,
    this.isEditing = true,
  }) : super(key: key);

  @override
  State<CountingPage> createState() => _CountingPageState();
}

class _CountingPageState extends State<CountingPage> {
  final txtSearch = TextEditingController();
  bool isLoadingMore = false;
  bool isGridView = false;
  bool isLoading = true;
  String _barcodeScanRes = "";
  var imageData;
  final ScrollController matrixDialogGridController = ScrollController();

  final txtLotNumber = TextEditingController();
  final txtReason = TextEditingController();
  final txtQuantity = TextEditingController(text: "1");
  final txtLotNo = TextEditingController();
  final txtWmsPosition =
      TextEditingController(text: selectedWmsEntry?["position"] ?? "");
  final txtSerialNo = TextEditingController();

  List<Item> selectedItems = [];
  bool visible = false;
  SignatureController signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: kRedColor,
    exportBackgroundColor: kYellowColor,
  );
  Uint8List? exportedImage;

  final focusBarCode = FocusNode();
  final focusReason = FocusNode();
  final focusLotNo = FocusNode();
  final focusWmsPosition = FocusNode();
  final focusQuantity = FocusNode();
  final FocusScopeNode focusScope = FocusScopeNode();
  bool isBulk =
      getLocalAdministrationByName(enableDefaultBulkKey)?["administrationValue"] == "true";
  bool isInputEnabled = true;
  final ScrollController scrollController = ScrollController();
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    selectedItems = [];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_hasAnyFieldFocused()) {
        focusBarCode.requestFocus();
      }
    });

    focusReason.addListener(() => _onFieldFocusChange(focusReason));
    focusLotNo.addListener(() => _onFieldFocusChange(focusLotNo));
    focusWmsPosition.addListener(() => _onFieldFocusChange(focusWmsPosition));
    focusQuantity.addListener(() => _onFieldFocusChange(focusQuantity));

    if (widget.isEditing) {
      getCountingLines();
    }
  }

  bool _hasAnyFieldFocused() {
    return focusReason.hasFocus ||
        focusLotNo.hasFocus ||
        focusWmsPosition.hasFocus ||
        focusQuantity.hasFocus;
  }

  void _onFieldFocusChange(FocusNode node) {
    if (!node.hasFocus && mounted) {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted && !_hasAnyFieldFocused() && !focusBarCode.hasFocus) {
          Future.delayed(const Duration(milliseconds: 150), () {
            if (mounted && !_hasAnyFieldFocused() && !focusBarCode.hasFocus) {
              focusBarCode.requestFocus();
            }
          });
        }
      });
    }
  }

  void _onFocusChange() {
    if (mounted) {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted && !_hasAnyFieldFocused() && !focusBarCode.hasFocus) {
          Future.delayed(const Duration(milliseconds: 150), () {
            if (mounted && !_hasAnyFieldFocused() && !focusBarCode.hasFocus) {
              focusBarCode.requestFocus();
            }
          });
        }
      });
    }
  }

  void getCountingLines() async {
    setState(() => isInputEnabled = false);
    final lines = await getInventoryCountingLinesByCountingId(
      widget.inventoryCounting["inventoryCountingId"],
    ).catchError((error) {
      setState(() => isInputEnabled = true);
      showError(error.toString(), context);
      return <dynamic>[];
    });

    if (lines.isNotEmpty) {
      for (var line in lines) {
        final item = Item(
          itemId: line['itemId'],
          name: line['itemName'] ?? "",
          plu: line['plu'] ?? "",
          price: (line['price'] ?? 0).toDouble(),
          priceWithTask: line['priceWithTax'],
          sku: line['itemSku'],
          quantity: (line["physicalQuantity"] is int)
              ? line["physicalQuantity"]
              : int.tryParse(line["physicalQuantity"]?.toString() ?? "0") ?? 0,
          lineId: (line['inventoryCountingLineId'] ?? line['receivingOrderLineId'] ?? "").toString(),
          barcode: line['itemBarcode'],
          measureName: line['inventoryMeasureName'] ?? "",
          useLotNo: line['use_lotNO'] ?? false,
          useSerialNo: line['use_serials_inventory'] ?? false,
          useWms: line['use_wms'] ?? false,
          description: line['itemDescription'] ?? "",
          reason: line["reason"] ?? "",
        );
        _restoreLineMatrix(item, line);
        selectedItems.add(item);
      }
    }
    if (!mounted) return;
    setState(() => isInputEnabled = true);
  }

  Future<void> _scanBarcode() async {
    focusBarCode.requestFocus();
  }

  Future<void> onBarcodeScan(String val, {bool? isEditing}) async {
    setState(() => isInputEnabled = false);
    _barcodeScanRes = val.trim();

    final item = await getItemByBarcode(_barcodeScanRes).catchError((error) {
      showError(error.toString(), context);
      setState(() => isInputEnabled = true);
      return null;
    });

    if (item == null) {
      if (isEditing != true) {
        showErrorSnackBar(context, "no_item_with_this_barcode");
      }
      txtSearch.clear();
      if (mounted) {
        setState(() => isInputEnabled = true);
        if (!_hasAnyFieldFocused()) {
          focusBarCode.requestFocus();
        }
      }
      return;
    }

    final newItem = Item.fromMap(item as Map<String, dynamic>);

    await _addResolvedItem(newItem, scannedCode: _barcodeScanRes);
    focusBarCode.requestFocus();
    txtSearch.text = "";
    setState(() => isInputEnabled = true);
  }

  /// Adds a resolved item, routing through the variant picker when the
  /// product has matrixes. A scanned variant barcode selects its matrix
  /// directly and skips the picker.
  Future<void> _addResolvedItem(Item newItem, {String? scannedCode}) async {
    final matrixList = _matrixesForItem(newItem.itemId);
    if (matrixList.isNotEmpty) {
      final scannedMatrix = scannedCode == null
          ? null
          : _matchVariantByBarcode(matrixList, scannedCode);
      if (scannedMatrix != null) {
        _applyMatrix(newItem, scannedMatrix);
      } else {
        _showVariantPicker(newItem, matrixList);
        return;
      }
    }
    await _applyBalance(newItem);
    addItem(newItem);
  }

  List _matrixesForItem(String? itemId) {
    final id = itemId ?? "";
    if (id.isEmpty) return const [];
    return matrixes
        .where((m) => (m["item_id"]?.toString() ?? "") == id)
        .toList();
  }

  Map? _matchVariantByBarcode(List matrixList, String barcode) {
    final code = barcode.trim().toLowerCase();
    if (code.isEmpty) return null;
    for (final m in matrixList) {
      final variantCode = (m["matrix_barcode"] ?? m["matrixBarcode"])
          ?.toString()
          .trim()
          .toLowerCase();
      if (variantCode != null && variantCode.isNotEmpty && variantCode == code) {
        return m as Map;
      }
    }
    return null;
  }

  void _applyMatrix(Item item, Map matrix) {
    final normalized = normalizeMatrixMeta(matrix);
    final id = normalized["r_item_matrix_id"]?.toString() ?? "";
    item.matrixId = (id.isEmpty || id == nullId) ? null : id;
    item.matrixName = normalized["matrix_atributes_name"]?.toString() ?? "";
    item.matrix = item.matrixId != null;
    final variantBarcode = (matrix["matrix_barcode"] ?? "").toString();
    if (variantBarcode.isNotEmpty) item.barcode = variantBarcode;
    final variantSku = (matrix["matrix_sku"] ?? "").toString();
    if (variantSku.isNotEmpty) item.sku = variantSku;
  }

  void _restoreLineMatrix(Item item, Map line) {
    final lineMatrixId =
        (line['itemMatrixId'] ?? line['item_matrix_id'])?.toString() ?? "";
    if (lineMatrixId.isEmpty || lineMatrixId == nullId) return;
    item.matrixId = lineMatrixId;
    item.matrix = true;
    final matrixMeta = matrixes.firstWhere(
      (m) =>
          ((m["r_item_matrix_id"] ??
                      m["item_matrix_id"] ??
                      m["itemMatrixId"] ??
                      m["itemMatrixID"])
                  ?.toString() ??
              "") ==
          lineMatrixId,
      orElse: () => null,
    );
    item.matrixName =
        (line['matrixCodeName'] ?? line['matrixName'])?.toString() ??
            (matrixMeta == null
                ? ""
                : normalizeMatrixMeta(matrixMeta)["matrix_atributes_name"]
                        ?.toString() ??
                    "");
  }

  Future<void> _applyBalance(Item item) async {
    if (getLocalAdministrationByName(
            showInventoryBalanceKey)?["administrationValue"] !=
        "true") {
      return;
    }
    try {
      final balance = await getInventoryBalance(
        item.itemId!,
        selectedInventory?["inventoryListId"] ?? nullId,
        item.matrixId ?? nullId,
        branchId,
      );
      if (balance != null) {
        item.balance = balance["balance"] ?? 0;
      }
    } catch (error) {
      // ignore
    }
  }

  void _showVariantPicker(Item baseItem, List matrixList) {
    showDialog(
      barrierDismissible: true,
      context: context,
      builder: (_) => showMatrixDialog(
        context,
        matrixList,
        {"name": baseItem.name ?? "", "item_id": baseItem.itemId},
        onTap: () {},
        onCloseTapped: () => Navigator.of(context, rootNavigator: true).pop(),
        posOrderLines: const [],
        matrixDataGridController: matrixDialogGridController,
        multipleSelection: true,
        itemId: baseItem.itemId,
        onMultipleSelection: (selections) =>
            _addVariantSelections(baseItem, selections),
      ),
    );
  }

  Future<void> _addVariantSelections(
      Item baseItem, List<Map<String, dynamic>> selections) async {
    final entries = selections
        .where((e) =>
            e["matrix"] is Map && ((e["quantity"] as num?) ?? 0) > 0)
        .toList();
    if (entries.isEmpty) return;

    if (!isBulk) {
      // Single mode replaces the current item; several variants can only be
      // reviewed in the bulk list, so switch over.
      selectedItems.clear();
      if (entries.length > 1) isBulk = true;
    }

    for (final entry in entries) {
      final variantItem = _cloneItemForVariant(
        baseItem,
        entry["matrix"] as Map,
        (entry["quantity"] as num).round(),
      );
      await _applyBalance(variantItem);
      addItem(variantItem);
    }
    if (mounted) setState(() {});
  }

  Item _cloneItemForVariant(Item base, Map matrix, int quantity) {
    final clone = Item(
      category: base.category,
      name: base.name,
      priceWithTask: base.priceWithTask,
      price: base.price,
      barcode: base.barcode,
      itemId: base.itemId,
      sku: base.sku,
      quantity: quantity <= 0 ? 1 : quantity,
      plu: base.plu,
      lineId: "",
      measureName: base.measureName,
      useLotNo: base.useLotNo,
      useWms: base.useWms,
      useSerialNo: base.useSerialNo,
      image: base.image,
      description: base.description,
      wmpPosition: base.wmpPosition,
    );
    _applyMatrix(clone, matrix);
    return clone;
  }

  void updateItem(Item item) {
    final idx = selectedItems.indexOf(item);
    if (idx >= 0) selectedItems[idx] = item;
  }

  void addItem(Item newItem) {
    // Variants of the same product are separate lines: match on item + matrix.
    final existing = selectedItems.firstWhere(
      (i) =>
          i.itemId == newItem.itemId &&
          (i.matrixId ?? "") == (newItem.matrixId ?? ""),
      orElse: () => Item(itemId: ""),
    );

    if (existing.itemId!.isEmpty) {
      if (isBulk == false) selectedItems.clear();
      selectedItems.add(newItem);
      txtQuantity.text = newItem.quantity.toString();
      setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollController.hasClients) {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } else {
      existing.quantity = (existing.quantity ?? 0) + (newItem.quantity ?? 1);
      setState(() => txtQuantity.text = existing.quantity.toString());
    }
  }

  bool isValidate() {
    if (selectedItems.isEmpty) {
      showErrorSnackBar(context, "please_select_a_product");
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final invNo = (widget.inventoryCounting["inventoryNo"] ?? "").toString();
    final invDate =
        (widget.inventoryCounting["inventoryDate"] ?? "").toString();
    final invDesc = (widget.inventoryCounting["description"] ?? "").toString();

    return FocusScope(
      node: focusScope,
      child: Scaffold(
        body: Column(
          children: [
            _CountingHeader(
              inventoryNo: invNo,
              date: invDate,
              description: invDesc,
              searchField: _SearchBar(
                controller: txtSearch,
                focusNode: focusBarCode,
                enabled: isInputEnabled,
                onSubmit:
                    getLocalAdministrationByName(enableBarcodeEnterKeyKey)?["administrationValue"] == "true"
                        ? (val) {
                            if (val.isNotEmpty) onBarcodeScan(val);
                          }
                        : null,
                onChanged:
                    getLocalAdministrationByName(enableBarcodeEnterKeyKey)?["administrationValue"] == "false"
                        ? (val) {
                            if (val.isNotEmpty) onBarcodeScan(val);
                          }
                        : null,
                onSearchTap: () {
                  if (txtSearch.text.isNotEmpty) {
                    onBarcodeScan(txtSearch.text);
                  } else {
                    showErrorSnackBar(context, "please_enter_a_search_key");
                    if (!_hasAnyFieldFocused()) {
                      focusBarCode.requestFocus();
                    }
                  }
                  txtSearch.text = "";
                },
                onScanTap:
                    (getLocalAdministrationByName(enableMobileScannerKey)?["administrationValue"] == "true" &&
                            defaultTargetPlatform != TargetPlatform.windows)
                        ? _scanBarcode
                        : null,
                onChooseProductsTap:
                    getLocalAdministrationByName(showChooseProductButtonKey)?["administrationValue"] == "true"
                        ? () {
                            Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => ChooseProducts(
                                  onSelect: (product) async {
                                    final item = Item.fromMap(product);
                                    await _addResolvedItem(item);
                                  },
                                ),
                              ),
                            );
                          }
                        : null,
              ),
            ),
            Expanded(
              child: Scrollbar(
                controller: scrollController,
                thumbVisibility: true,
                interactive: true,
                trackVisibility: true,
                thickness: 8,
                radius: const Radius.circular(10),
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(
                    horizontal: getWidth(context) < 600 ? 8 : 12,
                    vertical: getWidth(context) < 600 ? 6 : 12,
                  ),
                  children: [
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              getWidth(context) < 600 ? 10 : 14)),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: getWidth(context) < 600 ? 8 : 12,
                            vertical: getWidth(context) < 600 ? 4 : 6),
                        child: Row(
                          children: [
                            Switch.adaptive(
                              value: isBulk,
                              onChanged: (v) => setState(() => isBulk = v),
                            ),
                            SizedBox(width: getWidth(context) < 600 ? 3 : 4),
                            LocaleText(
                              "bulk",
                              style: TextStyle(
                                color: kBlackColor,
                                fontSize: getWidth(context) < 600 ? 11 : 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: getWidth(context) < 600 ? 4 : 8),
                    if (isBulk) ...[
                      if (selectedItems.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(
                              vertical: getWidth(context) < 600 ? 4 : 6),
                          child: ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: selectedItems.length,
                            itemBuilder: (context, index) {
                              return ManagementCustomItem(
                                item: selectedItems[index],
                                onCount: (item) => updateItem(item),
                                onDelete: () {
                                  selectedItems.remove(selectedItems[index]);
                                  setState(() {});
                                },
                                onFieldFocusChange: _onFocusChange,
                              );
                            },
                          ),
                        ),
                    ] else ...[
                      if (selectedItems.isNotEmpty)
                        _SingleItemPanel(
                          item: selectedItems.last,
                          txtReason: txtReason,
                          txtLotNo: txtLotNo,
                          txtWmsPosition: txtWmsPosition,
                          txtQuantity: txtQuantity,
                          onMinus: (getLocalAdministrationByName(quantityChangePermissionKey)?["administrationValue"] == "true")
                              ? () {
                                  setState(() {
                                    if (txtQuantity.text.isNotEmpty) {
                                      if (double.parse(txtQuantity.text) > 1) {
                                        txtQuantity.text =
                                            (int.parse(txtQuantity.text) - 1)
                                                .toString();
                                        selectedItems.last.quantity =
                                            int.parse(txtQuantity.text.trim());
                                      }
                                    }
                                  });
                                }
                              : null,
                          onPlus: (getLocalAdministrationByName(quantityChangePermissionKey)?["administrationValue"] == "true")
                              ? () {
                                  if (txtQuantity.text.isEmpty) {
                                    txtQuantity.text = "1";
                                  } else {
                                    txtQuantity.text =
                                        (int.parse(txtQuantity.text) + 1)
                                            .toString();
                                    selectedItems.last.quantity =
                                        int.parse(txtQuantity.text.trim());
                                  }
                                  setState(() {});
                                }
                              : null,
                          onTapQuantity: (getLocalAdministrationByName(quantityChangePermissionKey)?["administrationValue"] == "true")
                              ? () {
                                  showQuantityChangeDialog(
                                    context: context,
                                    onOkTap: () {
                                      selectedItems.last.quantity = int.parse(
                                          txtQuantity.text.isEmpty
                                              ? "0"
                                              : txtQuantity.text);
                                      Navigator.pop(context);
                                    },
                                    txtCost: txtQuantity,
                                    controllerText: 'Quantity',
                                  );
                                }
                              : null,
                          onPickWms:
                              (selectedInventory?["wmsInventory"] == true &&
                                      selectedItems.last.useWms == true)
                                  ? () {
                                      Navigator.push(
                                        context,
                                        CupertinoPageRoute(
                                          builder: (_) => SelectWmsEntries(
                                            onSelect: (wms) {
                                              selectedWmsEntry = wms;
                                              setState(() {
                                                txtWmsPosition.text =
                                                    wms["position"];
                                                selectedItems.last.wmpPosition =
                                                    wms["position"];
                                              });
                                            },
                                            itemId: selectedItems.last.itemId!,
                                          ),
                                        ),
                                      );
                                    }
                                  : null,
                        )
                      else
                        Center(
                          child: Padding(
                            padding: EdgeInsets.only(
                                top: getWidth(context) < 600 ? 16.0 : 24.0),
                            child: LocaleText(
                              "scan_a_barcode_or_choose_a_product",
                              style: textNormalBlackStyle.copyWith(
                                fontSize: getWidth(context) < 600 ? 14 : 16,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        persistentFooterButtons: [
          Builder(
            builder: (context) {
              final isPhone = getWidth(context) < 600;
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: isSaving
                        ? const CupertinoActivityIndicator()
                        : CustomButton(
                            onTap: () async {
                              if (!isValidate()) return;
                              setState(() => isSaving = true);

                              dynamic status;
                              for (var item in selectedItems) {
                                status = await addInventoryCountingLines({
                                  "inventoryListId":
                                      selectedInventory!["inventoryListId"],
                                  "inventoryCountingId": widget
                                      .inventoryCounting["inventoryCountingId"],
                                  "itemId": item.itemId,
                                  "productName": item.name ?? "",
                                  "productBarcode": item.barcode ?? "",
                                  "sku": item.sku ?? "",
                                  "itemMatrixId": (item.matrixId != null &&
                                          item.matrixId!.trim().isNotEmpty)
                                      ? item.matrixId
                                      : nullId,
                                  "employeeId": signedUser!.employeeId!,
                                  "quantity": item.quantity,
                                  "position": item.wmpPosition ?? "",
                                  "lotNo": "",
                                  "serialNo": "",
                                  "reason": item.reason ?? "",
                                  "createInventoryCountingWhenNotExist": false,
                                }).catchError((error) {
                                  showError(error.toString(), context);
                                  setState(() => isSaving = false);
                                  return null;
                                });
                              }

                              if (status == null) return;
                              final isOk = status is Map
                                  ? (status["isSuccessful"] ?? true)
                                  : true;
                              if (isOk) {
                                txtWmsPosition.clear();
                                txtLotNo.clear();
                                selectedItems.clear();
                                if (!mounted) return;
                                setState(() => isSaving = false);
                                showAlert(
                                  context,
                                  Locales.string(
                                      context, "Record updated successfully"),
                                );
                              } else {
                                if (!mounted) return;
                                final Object s = status;
                                final msg = s is Map
                                    ? (s["message"] ?? Locales.string(context, "failed_to_update_record"))
                                    : Locales.string(context, "failed_to_update_record");
                                showError(msg, context);
                                setState(() => isSaving = false);
                              }
                            },
                            padding: isPhone ? 8 : 10,
                            borderRadius: isPhone ? 20 : 30,
                            widget: Center(
                              child: LocaleText(
                                "save",
                                style: textNormalWhiteStyle.copyWith(
                                    fontSize: isPhone ? 14 : 16),
                              ),
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CountingHeader extends StatelessWidget {
  const _CountingHeader({
    required this.inventoryNo,
    required this.date,
    required this.description,
    required this.searchField,
  });

  final String inventoryNo;
  final String date;
  final String description;
  final Widget searchField;

  @override
  Widget build(BuildContext context) {
    final isPhone = getWidth(context) < 600;
    final gradient = LinearGradient(
      colors: [kPrimaryColor, kPrimaryColor.withValues(alpha: 0.85)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        isPhone ? 8 : 10,
        isPhone ? 8 : 10,
        isPhone ? 8 : 10,
        isPhone ? 10 : 14,
      ),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius:
            BorderRadius.vertical(bottom: Radius.circular(isPhone ? 24 : 36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CupertinoNavigationBarBackButton(color: kWhiteColor),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      Locales.string(context, "count"),
                      style: textLargeStyle.copyWith(
                        color: kWhiteColor,
                        fontSize: isPhone ? 16 : 20,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: isPhone ? 24 : 48),
            ],
          ),
          SizedBox(height: isPhone ? 4 : 8),
          Row(
            children: [
              _Badge(text: inventoryNo, isPhone: isPhone),
              SizedBox(width: isPhone ? 6 : 10),
              Expanded(
                child: Text(
                  date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textSmallWhiteStyle.copyWith(
                    color: kWhiteColor.withValues(alpha: .9),
                    fontSize: isPhone ? 10 : 12,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isPhone ? 4 : 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LocaleText(
                "description",
                style: TextStyle(
                  color: kWhiteColor,
                  fontSize: isPhone ? 10 : 12,
                ),
              ),
              Text(
                "  -  ",
                style: TextStyle(
                  color: kWhiteColor,
                  fontSize: isPhone ? 10 : 12,
                ),
              ),
              Expanded(
                child: Text(
                  description.isEmpty ? "—" : description,
                  style: textSmallWhiteStyle.copyWith(
                    fontSize: isPhone ? 10 : 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          SizedBox(height: isPhone ? 8 : 12),
          searchField,
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.onSearchTap,
    this.onScanTap,
    this.onChooseProductsTap,
    this.onSubmit,
    this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final VoidCallback onSearchTap;
  final VoidCallback? onScanTap;
  final VoidCallback? onChooseProductsTap;
  final ValueChanged<String>? onSubmit;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final isPhone = getWidth(context) < 600;
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: enabled
              ? CupertinoTextField(
                  decoration: BoxDecoration(
                    color: kWhiteColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(isPhone ? 10 : 15),
                    border: Border.all(
                      width: isPhone ? 1.5 : 2,
                      color: kWhiteColor,
                    ),
                  ),
                  controller: controller,
                  focusNode: focusNode,
                  autofocus: false,
                  keyboardType: TextInputType.none,
                  onSubmitted: onSubmit,
                  onChanged: onChanged,
                  placeholder: Locales.string(context, "enter_a_barcode"),
                  style: const TextStyle(color: kBlackColor),
                  placeholderStyle: const TextStyle(color: kWhiteColor),
                  padding: EdgeInsets.symmetric(
                    horizontal: isPhone ? 8 : 10,
                    vertical: isPhone ? 4 : 5,
                  ),
                )
              : const CupertinoActivityIndicator(),
        ),
        SizedBox(width: isPhone ? 6 : 10),
        Expanded(
          child: CustomButton(
            borderColor: kWhiteColor,
            padding: isPhone ? 8 : 10,
            onTap: onSearchTap,
            widget: Center(
              child: LocaleText(
                "search",
                style: textNormalWhiteStyle.copyWith(
                  fontSize: isPhone ? 11 : 12,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: isPhone ? 6 : 10),
        if (onScanTap != null)
          Expanded(
            child: CustomButton(
              onTap: onScanTap!,
              padding: isPhone ? 5 : 6,
              color: kBlackColor,
              borderRadius: isPhone ? 20 : 30,
              borderColor: kBlackColor,
              widget: Center(
                child: Icon(
                  Icons.barcode_reader,
                  color: kWhiteColor,
                  size: isPhone ? 20 : 25,
                ),
              ),
            ),
          ),
        if (onScanTap != null) SizedBox(width: isPhone ? 3 : 5),
        if (onChooseProductsTap != null)
          Expanded(
            child: CustomButton(
              padding: isPhone ? 6 : 7,
              borderRadius: isPhone ? 20 : 30,
              color: kBlackColor,
              onTap: onChooseProductsTap!,
              widget: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LocaleText(
                    "products",
                    style: textNormalWhiteStyle.copyWith(
                      fontSize: isPhone ? 10 : 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, this.isPhone = false});
  final String text;
  final bool isPhone;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: isPhone ? 28 : 34,
      padding: EdgeInsets.symmetric(horizontal: isPhone ? 8 : 12),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: kWhiteColor),
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: .08),
            blurRadius: isPhone ? 4 : 8,
            offset: Offset(0, isPhone ? 2 : 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: textNormalBlackStyle.copyWith(
          color: kPrimaryColor,
          fontWeight: FontWeight.w800,
          fontSize: isPhone ? 11 : 14,
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(
      {required this.title, required this.value, this.isPhone = false});
  final String title;
  final String value;
  final bool isPhone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isPhone ? 4 : 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isPhone ? 8 : 15),
        border: Border.all(width: 1, color: kGreyColor.withValues(alpha: 0.6)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LocaleText(
            title,
            style: TextStyle(
              fontSize: isPhone ? 10 : 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: isPhone ? 1 : 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isPhone ? 10 : 12,
              fontWeight: FontWeight.w400,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SingleItemPanel extends StatelessWidget {
  const _SingleItemPanel({
    required this.item,
    required this.txtReason,
    required this.txtLotNo,
    required this.txtWmsPosition,
    required this.txtQuantity,
    required this.onMinus,
    required this.onPlus,
    required this.onTapQuantity,
    required this.onPickWms,
  });

  final Item item;
  final TextEditingController txtReason;
  final TextEditingController txtLotNo;
  final TextEditingController txtWmsPosition;
  final TextEditingController txtQuantity;

  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final VoidCallback? onTapQuantity;
  final VoidCallback? onPickWms;

  @override
  Widget build(BuildContext context) {
    final isPhone = getWidth(context) < 600;
    final compactSpacing = isPhone ? 4.0 : 8.0;
    final compactPadding = isPhone ? 8.0 : 14.0;

    return Card(
      elevation: isPhone ? 2 : 4,
      margin: EdgeInsets.all(isPhone ? 4 : 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isPhone ? 10 : 15),
      ),
      child: Padding(
        padding: EdgeInsets.all(compactPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _InfoTile(
                    title: Locales.string(context, "item"),
                    value: item.name ?? "",
                    isPhone: isPhone,
                  ),
                ),
                SizedBox(width: compactSpacing),
                if ((item.matrixName ?? "").isNotEmpty) ...[
                  Expanded(
                    child: _InfoTile(
                      title: Locales.string(context, "matrix"),
                      value: item.matrixName ?? "",
                      isPhone: isPhone,
                    ),
                  ),
                  SizedBox(width: compactSpacing),
                ],
                Expanded(
                  child: _InfoTile(
                    title: Locales.string(context, "measure_name"),
                    value: item.measureName ?? "",
                    isPhone: isPhone,
                  ),
                ),
              ],
            ),
            SizedBox(height: compactSpacing),
            if (item.image != null &&
                getLocalAdministrationByName(showInventoryCountingItemImageKey)?["administrationValue"] == "true")
              ClipRRect(
                borderRadius: BorderRadius.circular(isPhone ? 6 : 10),
                child: Image.memory(
                  base64Decode(item.image!),
                  fit: BoxFit.cover,
                  height: isPhone ? 70 : 110,
                ),
              ),
            if (item.image != null &&
                getLocalAdministrationByName(showInventoryCountingItemImageKey)?["administrationValue"] == "true")
              SizedBox(height: compactSpacing),
            Row(
              children: [
                Expanded(
                  child: _InfoTile(
                    title: Locales.string(context, "barcode"),
                    value: item.barcode ?? "",
                    isPhone: isPhone,
                  ),
                ),
                SizedBox(width: compactSpacing),
                if (item.balance != null) ...[
                  Expanded(
                    child: _InfoTile(
                      title: Locales.string(context, "balance"),
                      value: (item.balance ?? 0).toString(),
                      isPhone: isPhone,
                    ),
                  ),
                  SizedBox(width: compactSpacing),
                ],
                Expanded(
                  child: _InfoTile(
                    title: Locales.string(context, "price"),
                    value: (item.price ?? 0).toString(),
                    isPhone: isPhone,
                  ),
                ),
              ],
            ),
            Divider(height: isPhone ? 12 : 24, thickness: 1),
            if (getLocalAdministrationByName(inventoryCountingEnableReasonKey)?["administrationValue"] == "true")
              Padding(
                padding: EdgeInsets.only(bottom: compactSpacing),
                child: ReusableInput(
                  labelText: Locales.string(context, "reason"),
                  controller: txtReason,
                  onChanged: (v) => item.reason = v,
                ),
              ),
            if (item.useLotNo == true)
              Padding(
                padding: EdgeInsets.only(bottom: compactSpacing),
                child: ReusableInput(
                  labelText: Locales.string(context, "lot_no"),
                  controller: txtLotNo,
                  onChanged: (v) => item.lotNo = v,
                ),
              ),
            if (onPickWms != null || item.useWms == true)
              Padding(
                padding: EdgeInsets.only(bottom: compactSpacing),
                child: Row(
                  children: [
                    if (onPickWms != null)
                      SizedBox(
                        width: isPhone ? 90 : 130,
                        child: CustomButton(
                          padding: isPhone ? 8 : 10,
                          borderRadius: isPhone ? 8 : 10,
                          onTap: onPickWms!,
                          widget: Center(
                            child: LocaleText(
                              "select_wms",
                              style: textNormalWhiteStyle.copyWith(
                                fontSize: isPhone ? 11 : 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (onPickWms != null) SizedBox(width: compactSpacing),
                    if (item.useWms == true)
                      Expanded(
                        child: ReusableInput(
                          onChanged: (v) => item.wmpPosition = v,
                          labelText: Locales.string(context, "wms_position"),
                          controller: txtWmsPosition,
                        ),
                      ),
                  ],
                ),
              ),
            Row(
              children: [
                if (onMinus != null)
                  SizedBox(
                    width: isPhone ? 40 : 48,
                    child: CustomButton(
                      borderRadius: isPhone ? 8 : 10,
                      padding: isPhone ? 8 : 10,
                      onTap: onMinus!,
                      widget: Center(
                        child: Icon(
                          Icons.remove,
                          color: kWhiteColor,
                          size: isPhone ? 14 : 16,
                        ),
                      ),
                    ),
                  ),
                if (onMinus != null) SizedBox(width: compactSpacing),
                Expanded(
                  child: SizedBox(
                    height: isPhone ? 36 : 40,
                    child: InkWell(
                      onTap: onTapQuantity,
                      child: ReusableInput(
                        labelText: Locales.string(context, "quantity"),
                        borderRadius: isPhone ? 8 : 10,
                        enabled: false,
                        labelSize: isPhone ? 11 : 12,
                        controller: txtQuantity,
                      ),
                    ),
                  ),
                ),
                if (onPlus != null) SizedBox(width: compactSpacing),
                if (onPlus != null)
                  SizedBox(
                    width: isPhone ? 40 : 48,
                    child: CustomButton(
                      borderRadius: isPhone ? 8 : 10,
                      padding: isPhone ? 8 : 10,
                      onTap: onPlus!,
                      widget: Center(
                        child: Icon(
                          Icons.add,
                          color: kWhiteColor,
                          size: isPhone ? 14 : 16,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
