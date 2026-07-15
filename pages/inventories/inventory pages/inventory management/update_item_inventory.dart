import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../../constants.dart';
import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import '../../../../services/inventory counting services/i_c_api_services.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/reusable_input.dart';
import '../../../catalogs/choose_products.dart';
import '../../models/item.dart';
import '../wms/select_wms_entries.dart';

class UpdateItemInventoryPage extends StatefulWidget {
  final Map inventory;
  final bool isBulk;
  final int entryType;

  const UpdateItemInventoryPage({
    Key? key,
    required this.inventory,
    required this.isBulk,
    required this.entryType,
  }) : super(key: key);

  @override
  State<UpdateItemInventoryPage> createState() =>
      _UpdateItemInventoryPageState();
}

class _UpdateItemInventoryPageState extends State<UpdateItemInventoryPage> {
  final txtSearch = TextEditingController();
  Map? itemBalance;
  List<Item> selectedItems = [];
  bool isSaving = false;
  bool isInputEnabled = true;

  final focusBarCode = FocusNode();
  final focusReason = FocusNode();
  final focusLotNo = FocusNode();
  final focusWmsPosition = FocusNode();
  final focusSerialNo = FocusNode();
  final focusQuantity = FocusNode();
  final txtReason = TextEditingController();
  final txtQuantity = TextEditingController();
  final txtLotNo = TextEditingController();
  final txtWmsPosition = TextEditingController();
  final txtSerialNo = TextEditingController();
  final scrollController = ScrollController();
  final FocusScopeNode focusScope = FocusScopeNode();

  late void Function() _reasonListener;
  late void Function() _lotNoListener;
  late void Function() _wmsListener;
  late void Function() _serialListener;
  late void Function() _qtyListener;

  @override
  void initState() {
    super.initState();
    txtWmsPosition.text = selectedWmsEntry?["position"] ?? "";
    _reasonListener = () => _onFieldFocusChange(focusReason);
    _lotNoListener = () => _onFieldFocusChange(focusLotNo);
    _wmsListener = () => _onFieldFocusChange(focusWmsPosition);
    _serialListener = () => _onFieldFocusChange(focusSerialNo);
    _qtyListener = () => _onFieldFocusChange(focusQuantity);
    focusReason.addListener(_reasonListener);
    focusLotNo.addListener(_lotNoListener);
    focusWmsPosition.addListener(_wmsListener);
    focusSerialNo.addListener(_serialListener);
    focusQuantity.addListener(_qtyListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_hasAnyFieldFocused()) {
        focusBarCode.requestFocus();
      }
    });
  }

  bool _hasAnyFieldFocused() {
    return focusReason.hasFocus ||
        focusLotNo.hasFocus ||
        focusWmsPosition.hasFocus ||
        focusSerialNo.hasFocus ||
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

  @override
  void dispose() {
    focusReason.removeListener(_reasonListener);
    focusLotNo.removeListener(_lotNoListener);
    focusWmsPosition.removeListener(_wmsListener);
    focusSerialNo.removeListener(_serialListener);
    focusQuantity.removeListener(_qtyListener);
    scrollController.dispose();
    focusBarCode.dispose();
    focusReason.dispose();
    focusLotNo.dispose();
    focusWmsPosition.dispose();
    focusSerialNo.dispose();
    focusQuantity.dispose();
    focusScope.dispose();
    txtSearch.dispose();
    txtReason.dispose();
    txtQuantity.dispose();
    txtLotNo.dispose();
    txtWmsPosition.dispose();
    txtSerialNo.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    // No camera scanner package: focus barcode field for hardware scanner
    focusBarCode.requestFocus();
  }

  Future<void> onBarcodeScan(String val) async {
    setState(() => isInputEnabled = false);

    final code = val.trim();
    Map? item = await getItemByBarcode(code).catchError((error) {
      showError(error.toString(), context);
      if (mounted) setState(() => isInputEnabled = true);
      return null;
    });

    if (item == null) {
      showErrorSnackBar(context, "No item with this barcode");
      txtSearch.clear();
      if (mounted) {
        setState(() => isInputEnabled = true);
        focusBarCode.requestFocus();
      }
      return;
    }

    final newItem = Item.fromMap(item as Map<String, dynamic>);
    if (getLocalAdministrationByName(showInventoryBalanceKey)?["administrationValue"] == "true") {
      try {
        itemBalance = await getInventoryBalance(
          item["item_id"],
          selectedInventory?["inventoryListId"] ??
              "00000000-0000-0000-0000-000000000000",
          "00000000-0000-0000-0000-000000000000",
          branchId,
        );
        if (itemBalance != null) {
          newItem.balance = itemBalance?["balance"] ?? 0;
        }
      } catch (error) {
        debugPrint(error.toString());
      }
    }

    addNewLine(newItem);
    txtSearch.clear();
    if (mounted) {
      setState(() => isInputEnabled = true);
      if (!_hasAnyFieldFocused()) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted && !_hasAnyFieldFocused()) {
            focusBarCode.requestFocus();
          }
        });
      }
    }
  }

  void updateItem(Item item) {
    final idx = selectedItems.indexOf(item);
    if (idx != -1) selectedItems[idx] = item;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.entryType == 26
        ? "Internal use"
        : widget.entryType == 22
            ? "Throw out"
            : widget.entryType == 5
                ? "Increase inventory"
                : "Decrease inventory";

    return FocusScope(
      node: focusScope,
      child: Scaffold(
        body: Column(
          children: [
            _Header(
              title: title,
              child: Column(
                children: [
                  Builder(
                    builder: (context) {
                      final isPhone = getWidth(context) < 600;
                      final showMobileScanner =
                          getLocalAdministrationByName(enableMobileScannerKey)?["administrationValue"] == "true" &&
                              defaultTargetPlatform != TargetPlatform.windows;
                      final showChooseProduct =
                          getLocalAdministrationByName(showChooseProductButtonKey)?["administrationValue"] == "true";
                      final barcodeEnterKey =
                          getLocalAdministrationByName(enableBarcodeEnterKeyKey)?["administrationValue"];

                      return Row(
                        children: [
                          if (showMobileScanner)
                            Expanded(
                              child: CustomButton(
                                onTap: _scanBarcode,
                                padding: isPhone ? 5 : 6,
                                color: kBlackColor,
                                borderRadius: isPhone ? 20 : 30,
                                borderColor: kBlackColor,
                                widget: Center(
                                  child: Icon(
                                    Icons.barcode_reader,
                                    color: kWhiteColor,
                                    size: isPhone ? 20 : 24,
                                  ),
                                ),
                              ),
                            ),
                          if (showMobileScanner) SizedBox(width: isPhone ? 3 : 5),
                          if (showChooseProduct)
                            Expanded(
                              child: CustomButton(
                                padding: isPhone ? 6 : 7,
                                borderRadius: isPhone ? 20 : 30,
                                color: kBlackColor,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    CupertinoPageRoute(
                                      builder: (_) => ChooseProducts(
                                        onSelect: (product) async {
                                          final item = Item.fromMap(product);
                                          if (getLocalAdministrationByName(showInventoryBalanceKey)?["administrationValue"] == "true") {
                                            try {
                                              itemBalance = await getInventoryBalance(
                                                item.itemId!,
                                                selectedInventory?["inventoryListId"] ??
                                                    "00000000-0000-0000-0000-000000000000",
                                                "00000000-0000-0000-0000-000000000000",
                                                branchId,
                                              );
                                              item.balance = itemBalance?["balance"];
                                            } catch (_) {}
                                          }
                                          addNewLine(item);
                                        },
                                      ),
                                    ),
                                  );
                                },
                                widget: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    LocaleText(
                                      "Products",
                                      style: textNormalWhiteStyle.copyWith(
                                        fontSize: isPhone ? 10 : 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (showChooseProduct) SizedBox(width: isPhone ? 3 : 5),
                          Expanded(
                            flex: 2,
                            child: isInputEnabled
                                ? CupertinoTextField(
                                    decoration: BoxDecoration(
                                      color: kWhiteColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(
                                        isPhone ? 10 : 15,
                                      ),
                                      border: Border.all(
                                        width: isPhone ? 1.5 : 2,
                                        color: kWhiteColor,
                                      ),
                                    ),
                                    controller: txtSearch,
                                    focusNode: focusBarCode,
                                    autofocus: false,
                                    keyboardType: TextInputType.none,
                                    onSubmitted: barcodeEnterKey == "true"
                                        ? (val) {
                                            final v = val.trim();
                                            if (v.isNotEmpty) onBarcodeScan(v);
                                          }
                                        : null,
                                    onChanged: barcodeEnterKey == "false"
                                        ? (val) {
                                            final v = val.trim();
                                            if (v.isNotEmpty) onBarcodeScan(v);
                                          }
                                        : null,
                                    placeholder: Locales.string(
                                        context, "Enter a barcode"),
                                    style: const TextStyle(color: kWhiteColor),
                                    placeholderStyle:
                                        TextStyle(color: kWhiteColor.withValues(alpha: 0.70)),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isPhone ? 8 : 12,
                                      vertical: isPhone ? 4 : 8,
                                    ),
                                  )
                                : const CupertinoActivityIndicator(
                                    color: kWhiteColor),
                          ),
                          SizedBox(width: isPhone ? 6 : 10),
                          SizedBox(
                            width: isPhone
                                ? getWidth(context) / 7
                                : getWidth(context) / 6,
                            child: !isInputEnabled
                                ? const Center(
                                    child: CupertinoActivityIndicator(
                                        color: kWhiteColor))
                                : CustomButton(
                                    borderColor: kWhiteColor,
                                    padding: isPhone ? 8 : 10,
                                    onTap: () {
                                      final v = txtSearch.text.trim();
                                      if (v.isNotEmpty) {
                                        onBarcodeScan(v);
                                      } else {
                                        showErrorSnackBar(context,
                                            "Please Enter a search key");
                                        if (!_hasAnyFieldFocused()) {
                                          focusBarCode.requestFocus();
                                        }
                                      }
                                      txtSearch.text = "";
                                      setState(() {});
                                    },
                                    widget: Center(
                                      child: LocaleText(
                                        "Search",
                                        style: textNormalWhiteStyle.copyWith(
                                          fontSize: isPhone ? 11 : 12,
                                        ),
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
            ),
            sizedBox20,
            if (selectedItems.isEmpty)
              Expanded(
                child: Center(
                  child: LocaleText(
                    "Scan a barcode or choose a product",
                    style: textNormalBlackStyle,
                  ),
                ),
              )
            else
              Expanded(
                child: widget.isBulk
                    ? _BulkList(
                        controller: scrollController,
                        items: selectedItems,
                        onCount: updateItem,
                        onDelete: (i) {
                          selectedItems.remove(i);
                          setState(() {});
                        },
                        onFieldFocusChange: _onFocusChange,
                      )
                    : _SingleEditor(
                        item: selectedItems.last,
                        txtReason: txtReason,
                        txtLotNo: txtLotNo,
                        txtWmsPosition: txtWmsPosition,
                        txtSerialNo: txtSerialNo,
                        txtQuantity: txtQuantity,
                        onOpenWms: () {
                          Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (_) => SelectWmsEntries(
                                onSelect: (wms) {
                                  selectedWmsEntry = wms;
                                  setState(() {
                                    txtWmsPosition.text = wms["position"];
                                  });
                                },
                                itemId: selectedItems.last.itemId!,
                              ),
                            ),
                          );
                        },
                        onQuantityChanged: (q) {
                          selectedItems.last.quantity = q;
                          setState(() {});
                        },
                        onFieldFocusChange: _onFocusChange,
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
                        ? const Center(child: CupertinoActivityIndicator())
                        : CustomButton(
                            onTap: () async {
                              if (!isValidate()) return;
                              setState(() => isSaving = true);
                              final result = await updateItemInventory(
                                      selectedItems, widget.entryType)
                                  .catchError((error) {
                                showError(error.toString(), context);
                                if (mounted) setState(() => isSaving = false);
                                return null;
                              });
                              if (!mounted) return;

                              final isSuccess = result != null &&
                                  (result["isSuccessful"] == true ||
                                      (result is Map && result.isEmpty));
                              if (isSuccess) {
                                selectedItems.clear();
                                txtReason.clear();
                                txtLotNo.clear();
                                txtWmsPosition.clear();
                                setState(() => isSaving = false);
                                showAlert(
                                    context,
                                    Locales.string(context,
                                        "Record updated successfully"));
                              } else {
                                showError(
                                    context,
                                    result?["message"] ??
                                        "Failed to add record");
                                setState(() => isSaving = false);
                              }
                            },
                            padding: isPhone ? 8 : 10,
                            borderRadius: isPhone ? 20 : 30,
                            widget: Center(
                              child: LocaleText(
                                "Save",
                                style: textNormalWhiteStyle.copyWith(
                                  fontSize: isPhone ? 14 : 16,
                                ),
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

  bool isValidate() {
    if (selectedItems.isEmpty) {
      showErrorSnackBar(context, "please_select_a_product");
      return false;
    }
    return true;
  }

  void addNewLine(Item item) {
    txtQuantity.clear();
    final existed = selectedItems.firstWhere(
      (oi) => oi.itemId == item.itemId,
      orElse: () => Item(itemId: ""),
    );

    if (existed.itemId!.isEmpty) {
      if (widget.isBulk == false) {
        selectedItems.clear();
      }
      selectedItems.add(item);
      txtQuantity.text = item.quantity.toString();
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
      existed.quantity = (existed.quantity ?? 0) + 1;
      setState(() {
        txtQuantity.text = existed.quantity.toString();
      });
    }
  }
}

// ---------- UI partials ----------

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isPhone = getWidth(context) < 600;
    return Container(
      padding: EdgeInsets.only(
        right: isPhone ? 12 : 20,
        left: isPhone ? 12 : 20,
        bottom: isPhone ? 12 : 18,
        top: isPhone ? 30 : 40,
      ),
      decoration: BoxDecoration(
        color: kPrimaryColor,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(isPhone ? 24 : 40),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CupertinoNavigationBarBackButton(color: kWhiteColor),
              LocaleText(
                title,
                style: textLargeStyle.copyWith(
                  color: kWhiteColor,
                  fontSize: isPhone ? 16 : 22,
                ),
              ),
              SizedBox(width: isPhone ? 20 : 30),
            ],
          ),
          SizedBox(height: isPhone ? 8 : 12),
          child,
        ],
      ),
    );
  }
}

class _SingleEditor extends StatelessWidget {
  const _SingleEditor({
    required this.item,
    required this.txtReason,
    required this.txtLotNo,
    required this.txtWmsPosition,
    required this.txtSerialNo,
    required this.txtQuantity,
    required this.onOpenWms,
    required this.onQuantityChanged,
    required this.onFieldFocusChange,
  });

  final Item item;
  final TextEditingController txtReason;
  final TextEditingController txtLotNo;
  final TextEditingController txtWmsPosition;
  final TextEditingController txtSerialNo;
  final TextEditingController txtQuantity;
  final VoidCallback onOpenWms;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onFieldFocusChange;

  @override
  Widget build(BuildContext context) {
    final isPhone = getWidth(context) < 600;
    final compactSpacing = isPhone ? 4.0 : 8.0;
    final showReason =
        getLocalAdministrationByName(inventoryCountingEnableReasonKey)?["administrationValue"] == "true";
    final showItemImage =
        getLocalAdministrationByName(showInventoryCountingItemImageKey)?["administrationValue"] == "true";
    final qtyPermission =
        getLocalAdministrationByName(quantityChangePermissionKey)?["administrationValue"] == "true";
    final wmsInventory = selectedInventory?["wmsInventory"] ?? false;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isPhone ? 12.0 : 18.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  label: "Item",
                  value: item.name ?? "",
                  isPhone: isPhone,
                ),
              ),
              SizedBox(width: compactSpacing),
              if (item.balance != null)
                Expanded(
                  child: _InfoTile(
                    label: "Balance",
                    value: (item.balance ?? 0).toString(),
                    isPhone: isPhone,
                  ),
                ),
            ],
          ),
          SizedBox(height: compactSpacing),
          Row(
            children: [
              if (item.image != null && showItemImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(isPhone ? 8 : 12),
                  child: Image.memory(
                    base64Decode(item.image!),
                    height: isPhone ? 70 : 100,
                    width: isPhone ? 85 : 120,
                    fit: BoxFit.cover,
                  ),
                ),
              if (item.image != null && showItemImage)
                SizedBox(width: compactSpacing),
              Expanded(
                child: _InfoTile(
                  label: "Barcode",
                  value: item.barcode ?? "",
                  isPhone: isPhone,
                ),
              ),
            ],
          ),
          Divider(height: isPhone ? 12 : 24, thickness: 1),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showReason)
                Padding(
                  padding: EdgeInsets.only(bottom: compactSpacing),
                  child: Focus(
                    onFocusChange: (hasFocus) {
                      if (!hasFocus) onFieldFocusChange();
                    },
                    child: ReusableInput(
                      onChanged: (v) => item.reason = v,
                      labelText: "Reason",
                      controller: txtReason,
                    ),
                  ),
                ),
              if (item.useLotNo ?? false)
                Padding(
                  padding: EdgeInsets.only(bottom: compactSpacing),
                  child: Focus(
                    onFocusChange: (hasFocus) {
                      if (!hasFocus) onFieldFocusChange();
                    },
                    child: ReusableInput(
                      onChanged: (v) => item.lotNo = v,
                      labelText: "Lot no",
                      controller: txtLotNo,
                    ),
                  ),
                ),
              if (wmsInventory && (item.useWms ?? false))
                Padding(
                  padding: EdgeInsets.only(bottom: compactSpacing),
                  child: Row(
                    children: [
                      SizedBox(
                        width: isPhone ? 90 : 120,
                        child: CustomButton(
                          padding: isPhone ? 8 : 10,
                          borderRadius: isPhone ? 8 : 10,
                          onTap: onOpenWms,
                          widget: Center(
                            child: LocaleText(
                              "Select wms",
                              style: textNormalWhiteStyle.copyWith(
                                fontSize: isPhone ? 11 : 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: compactSpacing),
                      if (item.useWms ?? false)
                        Expanded(
                          child: Focus(
                            onFocusChange: (hasFocus) {
                              if (!hasFocus) onFieldFocusChange();
                            },
                            child: ReusableInput(
                              onChanged: (v) => item.wmpPosition = v,
                              labelText: "WMS position",
                              controller: txtWmsPosition,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              if (item.useSerialNo ?? false)
                Padding(
                  padding: EdgeInsets.only(bottom: compactSpacing),
                  child: Focus(
                    onFocusChange: (hasFocus) {
                      if (!hasFocus) onFieldFocusChange();
                    },
                    child: ReusableInput(
                      onChanged: (v) => item.serialNo = v,
                      labelText: "Serial No",
                      controller: txtSerialNo,
                    ),
                  ),
                ),
              Row(
                children: [
                  if (qtyPermission)
                    SizedBox(
                      width: isPhone ? 40 : 48,
                      child: CustomButton(
                        borderRadius: isPhone ? 8 : 10,
                        padding: isPhone ? 8 : 10,
                        onTap: () {
                          final current = int.tryParse(txtQuantity.text.isEmpty
                                  ? "0"
                                  : txtQuantity.text) ??
                              0;
                          if (current > 1) {
                            final next = current - 1;
                            txtQuantity.text = next.toString();
                            onQuantityChanged(next);
                          }
                        },
                        widget: Center(
                          child: Icon(
                            Icons.remove,
                            color: kWhiteColor,
                            size: isPhone ? 14 : 16,
                          ),
                        ),
                      ),
                    ),
                  if (qtyPermission) SizedBox(width: compactSpacing),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        if (qtyPermission) {
                          showQuantityChangeDialog(
                            context: context,
                            onOkTap: () {
                              final q = int.tryParse(txtQuantity.text.isEmpty
                                      ? "0"
                                      : txtQuantity.text) ??
                                  0;
                              onQuantityChanged(q);
                              Navigator.pop(context);
                            },
                            txtCost: txtQuantity,
                            controllerText: 'Quantity',
                          );
                        }
                      },
                      child: SizedBox(
                        height: isPhone ? 36 : 40,
                        child: ReusableInput(
                          labelText: "Quantity",
                          borderRadius: isPhone ? 8 : 10,
                          enabled: false,
                          labelSize: isPhone ? 11 : 12,
                          controller: txtQuantity,
                        ),
                      ),
                    ),
                  ),
                  if (qtyPermission) SizedBox(width: compactSpacing),
                  if (qtyPermission)
                    SizedBox(
                      width: isPhone ? 40 : 48,
                      child: CustomButton(
                        borderRadius: isPhone ? 8 : 10,
                        padding: isPhone ? 8 : 10,
                        onTap: () {
                          final current = int.tryParse(txtQuantity.text.isEmpty
                                  ? "0"
                                  : txtQuantity.text) ??
                              0;
                          final next = current + 1;
                          txtQuantity.text = next.toString();
                          onQuantityChanged(next);
                        },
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
          SizedBox(height: isPhone ? 4 : 6),
        ],
      ),
    );
  }
}

class _BulkList extends StatelessWidget {
  const _BulkList({
    required this.controller,
    required this.items,
    required this.onCount,
    required this.onDelete,
    required this.onFieldFocusChange,
  });

  final ScrollController controller;
  final List<Item> items;
  final Function(Item) onCount;
  final Function(Item) onDelete;
  final VoidCallback onFieldFocusChange;

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: controller,
      thumbVisibility: true,
      interactive: true,
      trackVisibility: true,
      thickness: 10,
      radius: const Radius.circular(10),
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 12),
        controller: controller,
        itemCount: items.length,
        itemBuilder: (context, int index) {
          final it = items[index];
          return GestureDetector(
            onLongPress: () => onDelete(it),
            child: ManagementCustomItem(
              item: it,
              onCount: (item) => onCount(item),
              onDelete: () => onDelete(it),
              onFieldFocusChange: onFieldFocusChange,
            ),
          );
        },
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(
      {required this.label, required this.value, this.isPhone = false});
  final String label;
  final String value;
  final bool isPhone;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isPhone ? 8 : 12,
        vertical: isPhone ? 8 : 12,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(isPhone ? 8 : 12),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isPhone ? 10 : 12,
              color: cs.outline,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: isPhone ? 3 : 6),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: isPhone ? 10 : 12),
          ),
        ],
      ),
    );
  }
}

class ManagementCustomItem extends StatefulWidget {
  final Item item;
  final Function onCount;
  final Function onDelete;
  final VoidCallback onFieldFocusChange;

  const ManagementCustomItem({
    super.key,
    required this.item,
    required this.onCount,
    required this.onDelete,
    required this.onFieldFocusChange,
  });

  @override
  State<ManagementCustomItem> createState() => _ManagementCustomItemState();
}

class _ManagementCustomItemState extends State<ManagementCustomItem> {
  final txtQuantity = TextEditingController();
  final txtReason = TextEditingController();
  final txtLotNo = TextEditingController();
  final txtWmsPosition = TextEditingController();

  @override
  void initState() {
    super.initState();
    txtWmsPosition.text = selectedWmsEntry?["position"] ?? "";
    txtReason.clear();
    txtLotNo.clear();
    txtWmsPosition.clear();
  }

  @override
  void dispose() {
    txtQuantity.dispose();
    txtReason.dispose();
    txtLotNo.dispose();
    txtWmsPosition.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    txtQuantity.text = widget.item.quantity.toString();
    final cs = Theme.of(context).colorScheme;
    final isPhone = getWidth(context) < 600;
    final compactPadding = isPhone ? 6.0 : 10.0;
    final imageSize = isPhone ? 50.0 : 70.0;
    final imageWidth = isPhone ? 60.0 : 90.0;
    final showItemImage =
        getLocalAdministrationByName(showInventoryCountingItemImageKey)?["administrationValue"] == "true";
    final qtyPermission =
        getLocalAdministrationByName(quantityChangePermissionKey)?["administrationValue"] == "true";
    final showReason =
        getLocalAdministrationByName(inventoryCountingEnableReasonKey)?["administrationValue"] == "true";
    final wmsInventory = selectedInventory?["wmsInventory"] ?? false;

    return Container(
      margin: EdgeInsets.only(bottom: isPhone ? 6 : 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isPhone ? 10 : 15),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
      ),
      child: Material(
        color: cs.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(isPhone ? 10 : 15),
        ),
        child: Padding(
          padding: EdgeInsets.all(compactPadding),
          child: Row(
            children: [
              if (widget.item.image != null && showItemImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(isPhone ? 6 : 10),
                  child: Image.memory(
                    base64Decode(widget.item.image!),
                    fit: BoxFit.cover,
                    height: imageSize,
                    width: imageWidth,
                  ),
                ),
              if (widget.item.image != null && showItemImage)
                SizedBox(width: compactPadding),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _kv("Item", widget.item.name ?? ""),
                    if ((widget.item.matrixName ?? "").isNotEmpty)
                      _kv("matrix", widget.item.matrixName!),
                    _kv("Barcode", widget.item.barcode ?? ""),
                    _kv("Description", widget.item.description ?? ""),
                    if (widget.item.balance != null)
                      _kv("Balance", (widget.item.balance ?? 0).toString()),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (wmsInventory && (widget.item.useWms ?? false))
                          Expanded(
                            child: CustomButton(
                              padding: isPhone ? 6 : 8,
                              borderRadius: isPhone ? 6 : 10,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  CupertinoPageRoute(
                                    builder: (_) => SelectWmsEntries(
                                      onSelect: (wms) {
                                        selectedWmsEntry = wms;
                                        setState(() {
                                          txtWmsPosition.text = wms["position"];
                                          widget.item.wmpPosition =
                                              wms["position"];
                                        });
                                      },
                                      itemId: widget.item.itemId!,
                                    ),
                                  ),
                                );
                              },
                              widget: Center(
                                child: LocaleText(
                                  "Select wms",
                                  style: textNormalWhiteStyle.copyWith(
                                    fontSize: isPhone ? 10 : 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (wmsInventory && (widget.item.useWms ?? false))
                          SizedBox(width: isPhone ? 4 : 6),
                        if (widget.item.useWms ?? false)
                          Expanded(
                            child: Focus(
                              onFocusChange: (hasFocus) {
                                if (!hasFocus) {
                                  widget.onFieldFocusChange();
                                }
                              },
                              child: ReusableInput(
                                labelSize: isPhone ? 9 : 10,
                                onChanged: (v) => widget.item.wmpPosition = v,
                                labelText: "WMS position",
                                controller: txtWmsPosition,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: cs.outlineVariant.withValues(alpha: .6),
                indent: 0,
                endIndent: 0,
              ),
              SizedBox(width: isPhone ? 6 : 10),
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        if (qtyPermission)
                          SizedBox(
                            width: isPhone ? 36 : 40,
                            child: CustomButton(
                              borderRadius: isPhone ? 6 : 10,
                              padding: isPhone ? 6 : 8,
                              onTap: () {
                                final current = int.tryParse(
                                        txtQuantity.text.isEmpty
                                            ? "0"
                                            : txtQuantity.text) ??
                                    0;
                                if (current > 1) {
                                  final next = current - 1;
                                  txtQuantity.text = next.toString();
                                  widget.item.quantity = next;
                                  widget.onCount(widget.item);
                                }
                              },
                              widget: Center(
                                child: Icon(
                                  Icons.remove,
                                  color: kWhiteColor,
                                  size: isPhone ? 14 : 16,
                                ),
                              ),
                            ),
                          ),
                        if (qtyPermission) SizedBox(width: isPhone ? 4 : 6),
                        Expanded(
                          flex: 2,
                          child: InkWell(
                            onTap: () {
                              if (qtyPermission) {
                                showQuantityChangeDialog(
                                  context: context,
                                  onOkTap: () {
                                    final q = int.tryParse(
                                            txtQuantity.text.isEmpty
                                                ? "0"
                                                : txtQuantity.text) ??
                                        0;
                                    widget.item.quantity = q;
                                    widget.onCount(widget.item);
                                    Navigator.pop(context);
                                  },
                                  txtCost: txtQuantity,
                                  controllerText: 'Quantity',
                                );
                              }
                            },
                            child: SizedBox(
                              height: isPhone ? 36 : 40,
                              child: ReusableInput(
                                labelText: "Quantity",
                                borderRadius: isPhone ? 6 : 10,
                                labelSize: isPhone ? 9 : 10,
                                enabled: false,
                                controller: txtQuantity,
                              ),
                            ),
                          ),
                        ),
                        if (qtyPermission) SizedBox(width: isPhone ? 4 : 6),
                        if (qtyPermission)
                          SizedBox(
                            width: isPhone ? 36 : 40,
                            child: CustomButton(
                              borderRadius: isPhone ? 6 : 10,
                              padding: isPhone ? 6 : 8,
                              onTap: () {
                                final current = int.tryParse(
                                        txtQuantity.text.isEmpty
                                            ? "0"
                                            : txtQuantity.text) ??
                                    0;
                                final next = current + 1;
                                txtQuantity.text = next.toString();
                                widget.item.quantity = next;
                                widget.onCount(widget.item);
                                setState(() {});
                              },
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
                    SizedBox(height: isPhone ? 4 : 8),
                    Row(
                      children: [
                        if (widget.item.useLotNo ?? false)
                          Expanded(
                            child: Focus(
                              onFocusChange: (hasFocus) {
                                if (!hasFocus) {
                                  widget.onFieldFocusChange();
                                }
                              },
                              child: ReusableInput(
                                onChanged: (v) => widget.item.lotNo = v,
                                labelSize: isPhone ? 9 : 10,
                                labelText: "Lot number",
                                controller: txtLotNo,
                              ),
                            ),
                          ),
                        if (widget.item.useLotNo ?? false)
                          SizedBox(width: isPhone ? 4 : 6),
                        if (showReason)
                          Expanded(
                            child: Focus(
                              onFocusChange: (hasFocus) {
                                if (!hasFocus) {
                                  widget.onFieldFocusChange();
                                }
                              },
                              child: ReusableInput(
                                onChanged: (v) => widget.item.reason = v,
                                labelSize: isPhone ? 9 : 10,
                                labelText: "Reason",
                                controller: txtReason,
                              ),
                            ),
                          ),
                      ],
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

  Widget _kv(String k, String v) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LocaleText(
            k,
            style: TextStyle(
              color: cs.outline,
              fontSize: getWidth(context) < 600 ? 10 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Text(": "),
          Expanded(
            child: Text(
              v,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: cs.onSurface,
                fontSize: getWidth(context) < 600 ? 10 : 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
