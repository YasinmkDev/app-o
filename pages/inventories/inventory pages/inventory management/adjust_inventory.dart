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
import 'update_item_inventory.dart';
import '../wms/select_wms_entries.dart';
import 'package:resturantpos/constants.dart';

class AdjustInventoryPage extends StatefulWidget {
  final Map inventory;
  final bool isBulk;

  const AdjustInventoryPage({
    Key? key,
    required this.inventory,
    required this.isBulk,
  }) : super(key: key);

  @override
  State<AdjustInventoryPage> createState() => _AdjustInventoryPageState();
}

class _AdjustInventoryPageState extends State<AdjustInventoryPage> {
  final txtSearch = TextEditingController();
  final txtQuantity = TextEditingController();
  final txtReason = TextEditingController();
  Map? itemBalance;
  List<Item> selectedItems = [];
  bool isSaving = false;
  final focusBarCode = FocusNode();
  final focusReason = FocusNode();
  final focusLotNo = FocusNode();
  final focusWmsPosition = FocusNode();
  final focusQuantity = FocusNode();
  final FocusScopeNode focusScope = FocusScopeNode();
  final txtLotNo = TextEditingController();
  final txtWmsPosition = TextEditingController();
  final scrollController = ScrollController();
  bool isInputEnabled = true;

  late void Function() _reasonListener;
  late void Function() _lotNoListener;
  late void Function() _wmsListener;
  late void Function() _qtyListener;

  @override
  void initState() {
    super.initState();
    txtWmsPosition.text = selectedWmsEntry?["position"] ?? "";
    _reasonListener = () => _onFieldFocusChange(focusReason);
    _lotNoListener = () => _onFieldFocusChange(focusLotNo);
    _wmsListener = () => _onFieldFocusChange(focusWmsPosition);
    _qtyListener = () => _onFieldFocusChange(focusQuantity);
    focusReason.addListener(_reasonListener);
    focusLotNo.addListener(_lotNoListener);
    focusWmsPosition.addListener(_wmsListener);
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
    focusQuantity.removeListener(_qtyListener);
    scrollController.dispose();
    focusBarCode.dispose();
    focusReason.dispose();
    focusLotNo.dispose();
    focusWmsPosition.dispose();
    focusQuantity.dispose();
    focusScope.dispose();
    txtSearch.dispose();
    txtReason.dispose();
    txtQuantity.dispose();
    txtLotNo.dispose();
    txtWmsPosition.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    focusBarCode.requestFocus();
  }

  void onBarcodeScan(String val) async {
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
        if (!_hasAnyFieldFocused()) {
          focusBarCode.requestFocus();
        }
      }
      return;
    }
    Item newItem = Item.fromMap(item as Map<String, dynamic>);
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
    txtSearch.text = "";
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
    final itemIndex = selectedItems.indexOf(item);
    if (itemIndex != -1) selectedItems[itemIndex] = item;
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      node: focusScope,
      child: Scaffold(
        body: Column(
          children: [
            Builder(
              builder: (context) {
                final isPhone = getWidth(context) < 600;
                final showMobileScanner =
                    getLocalAdministrationByName(enableMobileScannerKey)?["administrationValue"] == "true";
                final showChooseProduct =
                    getLocalAdministrationByName(showChooseProductButtonKey)?["administrationValue"] == "true";
                final barcodeEnterKey =
                    getLocalAdministrationByName(enableBarcodeEnterKeyKey)?["administrationValue"];

                return Container(
                  padding: EdgeInsets.only(
                    right: isPhone ? 12 : 20,
                    left: isPhone ? 12 : 20,
                    bottom: isPhone ? 12 : 20,
                    top: isPhone ? 30 : 40,
                  ),
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(isPhone ? 24 : 50),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const CupertinoNavigationBarBackButton(
                            color: kWhiteColor,
                          ),
                          LocaleText(
                            "Adjust Inventory",
                            style: textLargeStyle.copyWith(
                              color: kWhiteColor,
                              fontSize: isPhone ? 16 : 22,
                            ),
                          ),
                          SizedBox(width: isPhone ? 20 : 30),
                        ],
                      ),
                      SizedBox(height: isPhone ? 8 : 15),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isPhone ? 6.0 : 10.0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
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
                                      size: isPhone ? 20 : 25,
                                    ),
                                  ),
                                ),
                              ),
                            if (showMobileScanner)
                              SizedBox(width: isPhone ? 3 : 5),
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
                                            Item item = Item.fromMap(product);
                                            if (getLocalAdministrationByName(showInventoryBalanceKey)?["administrationValue"] == "true") {
                                              try {
                                                itemBalance =
                                                    await getInventoryBalance(
                                                  item.itemId!,
                                                  selectedInventory?["inventoryListId"] ??
                                                      "00000000-0000-0000-0000-000000000000",
                                                  "00000000-0000-0000-0000-000000000000",
                                                  branchId,
                                                );
                                                item.balance =
                                                    itemBalance?["balance"];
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
                            if (showChooseProduct)
                              SizedBox(width: isPhone ? 3 : 5),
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
                                      onSubmitted: barcodeEnterKey == "true" &&
                                              defaultTargetPlatform ==
                                                  TargetPlatform.windows
                                          ? (val) async {
                                              if (val.isNotEmpty) {
                                                onBarcodeScan(val);
                                              }
                                            }
                                          : null,
                                      onChanged: barcodeEnterKey == "false"
                                          ? (val) async {
                                              if (val.isNotEmpty) {
                                                onBarcodeScan(val);
                                              }
                                            }
                                          : null,
                                      placeholder: Locales.string(
                                          context, "Enter a barcode"),
                                      style:
                                          const TextStyle(color: kWhiteColor),
                                      placeholderStyle: TextStyle(
                                        color: kWhiteColor.withValues(alpha: 0.70),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: isPhone ? 8 : 10,
                                        vertical: isPhone ? 4 : 5,
                                      ),
                                    )
                                  : const CupertinoActivityIndicator(
                                      color: kWhiteColor,
                                    ),
                            ),
                            SizedBox(width: isPhone ? 6 : 10),
                            SizedBox(
                              width: isPhone
                                  ? getWidth(context) / 7
                                  : getWidth(context) / 6,
                              child: !isInputEnabled
                                  ? const Center(
                                      child: CupertinoActivityIndicator(
                                          color: kWhiteColor),
                                    )
                                  : CustomButton(
                                      borderColor: kWhiteColor,
                                      padding: isPhone ? 8 : 10,
                                      onTap: () async {
                                        if (txtSearch.text.isNotEmpty) {
                                          onBarcodeScan(txtSearch.text);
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
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            sizedBox20,
            selectedItems.isNotEmpty
                ? widget.isBulk
                    ? Expanded(
                        child: Scrollbar(
                          controller: scrollController,
                          thumbVisibility: true,
                          interactive: true,
                          trackVisibility: true,
                          thickness: 10,
                          radius: const Radius.circular(10),
                          child: ListView.builder(
                            controller: scrollController,
                            itemCount: selectedItems.length,
                            itemBuilder: (context, int index) {
                              final it = selectedItems[index];
                              return GestureDetector(
                                onLongPress: () {
                                  selectedItems.remove(it);
                                  setState(() {});
                                },
                                child: ManagementCustomItem(
                                  item: it,
                                  onCount: (item) => updateItem(item),
                                  onDelete: () {
                                    selectedItems.remove(it);
                                    setState(() {});
                                  },
                                  onFieldFocusChange: _onFocusChange,
                                ),
                              );
                            },
                          ),
                        ),
                      )
                    : Builder(
                        builder: (context) {
                          final isPhone = getWidth(context) < 600;
                          final compactSpacing = isPhone ? 4.0 : 8.0;
                          final showReason =
                              getLocalAdministrationByName(inventoryCountingEnableReasonKey)?["administrationValue"] == "true";
                          final showItemImage =
                              getLocalAdministrationByName(showInventoryCountingItemImageKey)?["administrationValue"] == "true";
                          final qtyPermission =
                              getLocalAdministrationByName(quantityChangePermissionKey)?["administrationValue"] == "true";
                          final wmsInventory =
                              selectedInventory?["wmsInventory"] ?? false;

                          return Padding(
                            padding: EdgeInsets.all(isPhone ? 12.0 : 20.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (selectedItems.last.image != null &&
                                        showItemImage)
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            isPhone ? 6 : 10,
                                          ),
                                          child: Image.memory(
                                            base64Decode(
                                                selectedItems.last.image!),
                                            fit: BoxFit.cover,
                                            height: isPhone ? 70 : 100,
                                          ),
                                        ),
                                      ),
                                    if (selectedItems.last.image != null &&
                                        showItemImage)
                                      SizedBox(width: compactSpacing),
                                    Expanded(
                                      child: buildRow(
                                        title: "Item",
                                        description:
                                            selectedItems.last.name ?? "",
                                        isPhone: isPhone,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: compactSpacing),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: buildRow(
                                        title: "Barcode",
                                        description:
                                            selectedItems.last.barcode ?? "",
                                        isPhone: isPhone,
                                      ),
                                    ),
                                    SizedBox(width: compactSpacing),
                                    if (selectedItems.last.balance != null)
                                      Expanded(
                                        child: buildRow(
                                          title: "Balance",
                                          description:
                                              (selectedItems.last.balance ?? 0)
                                                  .toString(),
                                          isPhone: isPhone,
                                        ),
                                      ),
                                  ],
                                ),
                                Divider(
                                    height: isPhone ? 12 : 24, thickness: 1),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (showReason)
                                      Padding(
                                        padding: EdgeInsets.only(
                                          bottom: compactSpacing,
                                        ),
                                        child: ReusableInput(
                                          onChanged: (v) {
                                            selectedItems.last.reason = v;
                                          },
                                          labelText: "Reason",
                                          controller: txtReason,
                                        ),
                                      ),
                                    if (selectedItems.last.useLotNo ?? false)
                                      Padding(
                                        padding: EdgeInsets.only(
                                          bottom: compactSpacing,
                                        ),
                                        child: ReusableInput(
                                          onChanged: (v) {
                                            selectedItems.last.lotNo = v;
                                          },
                                          labelText: "Lot no",
                                          controller: txtLotNo,
                                        ),
                                      ),
                                    if (wmsInventory &&
                                        (selectedItems.last.useWms ?? false))
                                      Padding(
                                        padding: EdgeInsets.only(
                                          bottom: compactSpacing,
                                        ),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: isPhone ? 90 : 100,
                                              child: CustomButton(
                                                padding: isPhone ? 8 : 10,
                                                borderRadius: isPhone ? 8 : 10,
                                                onTap: () {
                                                  Navigator.push(
                                                    context,
                                                    CupertinoPageRoute(
                                                      builder: (_) =>
                                                          SelectWmsEntries(
                                                        onSelect: (wms) {
                                                          selectedWmsEntry =
                                                              wms;
                                                          setState(() {
                                                            txtWmsPosition.text =
                                                                wms["position"];
                                                            selectedItems.last
                                                                    .wmpPosition =
                                                                wms["position"];
                                                          });
                                                        },
                                                        itemId: selectedItems
                                                            .last.itemId!,
                                                      ),
                                                    ),
                                                  );
                                                },
                                                widget: Center(
                                                  child: LocaleText(
                                                    "Select wms",
                                                    style: textNormalWhiteStyle
                                                        .copyWith(
                                                      fontSize:
                                                          isPhone ? 11 : 14,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: compactSpacing),
                                            if (selectedItems.last.useWms ?? false)
                                              Expanded(
                                                child: ReusableInput(
                                                  onChanged: (v) {
                                                    selectedItems
                                                        .last.wmpPosition = v;
                                                  },
                                                  labelText: "WMS position",
                                                  controller: txtWmsPosition,
                                                ),
                                              ),
                                          ],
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
                                                setState(() {
                                                  if (txtQuantity
                                                      .text.isNotEmpty) {
                                                    if (double.parse(
                                                            txtQuantity.text) >
                                                        1) {
                                                      txtQuantity.text =
                                                          (int.parse(txtQuantity
                                                                      .text) -
                                                                  1)
                                                              .toString();
                                                      selectedItems
                                                              .last.quantity =
                                                          int.parse(txtQuantity
                                                              .text
                                                              .trim());
                                                    }
                                                  }
                                                });
                                              },
                                              widget: Center(
                                                child: Icon(
                                                  Icons.remove,
                                                  color: kWhiteColor,
                                                  size: isPhone ? 14 : 15,
                                                ),
                                              ),
                                            ),
                                          ),
                                        if (qtyPermission)
                                          SizedBox(width: compactSpacing),
                                        Expanded(
                                          child: InkWell(
                                            onTap: () {
                                              if (qtyPermission) {
                                                showQuantityChangeDialog(
                                                  context: context,
                                                  onOkTap: () {
                                                    selectedItems
                                                            .last.quantity =
                                                        int.tryParse(txtQuantity
                                                                .text.isEmpty
                                                            ? "0"
                                                            : txtQuantity.text) ??
                                                        0;
                                                    Navigator.pop(context);
                                                  },
                                                  txtCost: txtQuantity,
                                                  controllerText: 'Quantity',
                                                );
                                              }
                                            },
                                            child: SizedBox(
                                              height: isPhone ? 36 : 38,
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
                                        if (qtyPermission)
                                          SizedBox(width: compactSpacing),
                                        if (qtyPermission)
                                          SizedBox(
                                            width: isPhone ? 40 : 48,
                                            child: CustomButton(
                                              borderRadius: isPhone ? 8 : 10,
                                              padding: isPhone ? 8 : 10,
                                              onTap: () {
                                                if (txtQuantity.text.isEmpty) {
                                                  txtQuantity.text = "1";
                                                } else {
                                                  txtQuantity.text = (int.parse(
                                                              txtQuantity
                                                                  .text) +
                                                          1)
                                                      .toString();
                                                  selectedItems.last.quantity =
                                                      int.parse(txtQuantity.text
                                                          .trim());
                                                }
                                                setState(() {});
                                              },
                                              widget: Center(
                                                child: Icon(
                                                  Icons.add,
                                                  color: kWhiteColor,
                                                  size: isPhone ? 14 : 15,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      )
                : Center(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: getWidth(context) < 600 ? 16.0 : 24.0,
                      ),
                      child: LocaleText(
                        "Scan a barcode or choose a product",
                        style: textNormalBlackStyle.copyWith(
                          fontSize: getWidth(context) < 600 ? 14 : 16,
                        ),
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
                        ? const Center(child: CupertinoActivityIndicator())
                        : CustomButton(
                            onTap: () async {
                              if (!isValidate()) return;
                              setState(() => isSaving = true);
                              final result = await adjustInventory(selectedItems)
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

  Container buildRow({
    required String title,
    required String description,
    bool isPhone = false,
  }) {
    return Container(
      padding: EdgeInsets.all(isPhone ? 4 : 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isPhone ? 8 : 15),
        border: Border.all(width: 1, color: kGreyColor.withValues(alpha: 0.6)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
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
            description,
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

  void addNewLine(Item item) {
    txtQuantity.clear();
    Item newItem = selectedItems.firstWhere(
      (oi) => oi.itemId == item.itemId,
      orElse: () => Item(itemId: ""),
    );

    if (newItem.itemId!.isEmpty) {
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
      newItem.quantity = (newItem.quantity ?? 0) + 1;
      setState(() {
        txtQuantity.text = newItem.quantity.toString();
      });
    }
  }
}
