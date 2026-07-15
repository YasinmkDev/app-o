import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../../constants.dart';
import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import '../../../../services/inventory counting services/i_c_api_services.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/reusable_input.dart';
import '../../models/item.dart';
import '../wms/select_wms_entries.dart';
import 'package:resturantpos/constants.dart';

class CountingInfoPage extends StatefulWidget {
  final Map inventoryCounting;

  const CountingInfoPage({
    Key? key,
    required this.inventoryCounting,
  }) : super(key: key);

  @override
  State<CountingInfoPage> createState() => _CountingInfoPageState();
}

class _CountingInfoPageState extends State<CountingInfoPage> {
  final ScrollController scrollController = ScrollController();
  List<Item> selectedItems = [];
  bool isLoadingInfo = true;

  @override
  void initState() {
    super.initState();
    getCountingLines();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void getCountingLines() async {
    final lines = await getInventoryCountingLinesByCountingId(
            widget.inventoryCounting["inventoryCountingId"])
        .catchError((error) {
      setState(() => isLoadingInfo = false);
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
        selectedItems.add(item);
      }
    }
    setState(() => isLoadingInfo = false);
  }

  void updateItem(Item item) {
    final idx = selectedItems.indexOf(item);
    if (idx >= 0) selectedItems[idx] = item;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isPhone = getWidth(context) < 600;
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.only(
              left: 12,
              right: 12,
              top: MediaQuery.paddingOf(context).top + 8,
              bottom: 14,
            ),
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(isPhone ? 28 : 50)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: [
                    CupertinoNavigationBarBackButton(color: cs.onPrimary),
                    Expanded(
                      child: Center(
                        child: LocaleText(
                          "count",
                          style: textLargeStyle.copyWith(
                            color: cs.onPrimary,
                            fontSize: isPhone ? 16 : 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _HeaderChip(
                      icon: Icons.confirmation_number_outlined,
                      label: "${Locales.string(context, "inventory_no")}: ${(widget.inventoryCounting["inventoryNo"] ?? "").toString()}",
                    ),
                    _HeaderChip(
                      icon: Icons.event,
                      label: "${Locales.string(context, "date")}: ${(widget.inventoryCounting["inventoryDate"] ?? "").toString()}",
                    ),
                    _HeaderChip(
                      icon: Icons.subject,
                      label: "${Locales.string(context, "description")}: ${(widget.inventoryCounting["description"] ?? "").toString()}",
                    ),
                  ],
                ),
              ],
            ),
          ),
          isLoadingInfo
              ? const Center(child: CupertinoActivityIndicator())
              : Expanded(
                  child: Scrollbar(
                    controller: scrollController,
                    thumbVisibility: true,
                    interactive: true,
                    trackVisibility: true,
                    thickness: 10,
                    radius: const Radius.circular(10),
                    child: ListView(
                      controller: scrollController,
                      padding: EdgeInsets.all(kPaddingSmall),
                      children: [
                        selectedItems.isNotEmpty
                            ? Padding(
                                padding: EdgeInsets.symmetric(vertical: 5),
                                child: ListView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount: selectedItems.length,
                                  itemBuilder: (context, index) {
                                    return InfoCustomItem(
                                      item: selectedItems[index],
                                      onCount: (item) => updateItem(item),
                                      onDelete: () {
                                        selectedItems.remove(selectedItems[index]);
                                        setState(() {});
                                      },
                                    );
                                  },
                                ),
                              )
                            : Center(child: LocaleText("no_lines")),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isPhone = getWidth(context) < 600;
    return Container(
      constraints: BoxConstraints(maxWidth: isPhone ? double.infinity : 520),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
      decoration: BoxDecoration(
        color: cs.onPrimary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.onPrimary.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: cs.onPrimary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label.isEmpty ? '—' : label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: cs.onPrimary, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoCustomItem extends StatefulWidget {
  final Item item;
  final Function(Item) onCount;
  final VoidCallback onDelete;

  const InfoCustomItem({
    Key? key,
    required this.item,
    required this.onCount,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<InfoCustomItem> createState() => _InfoCustomItemState();
}

class _InfoCustomItemState extends State<InfoCustomItem> {
  final txtQuantity = TextEditingController();
  final txtReason = TextEditingController();
  final txtLotNo = TextEditingController();
  final txtWmsPosition = TextEditingController(text: selectedWmsEntry?["position"] ?? "");

  @override
  void initState() {
    super.initState();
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
    final showItemImage =
        getLocalAdministrationByName(showInventoryCountingItemImageKey)?["administrationValue"] == "true";
    final enableReason =
        getLocalAdministrationByName(inventoryCountingEnableReasonKey)?["administrationValue"] == "true";

    return Container(
      height: 130,
      width: getWidth(context),
      margin: EdgeInsets.only(bottom: 5),
      child: Material(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
        child: Padding(
          padding: EdgeInsets.all(5.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              widget.item.image != null && showItemImage
                  ? Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                        child: Image.memory(
                          base64Decode(widget.item.image!),
                          fit: BoxFit.cover,
                          height: 100,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
              sizedBoxWidth5,
              Expanded(
                flex: 2,
                child: Column(
                  children: <Widget>[
                    _buildText(Locales.string(context, "item"), widget.item.name ?? "", color: kBlackColor, fontSize: 12),
                    _buildText(Locales.string(context, "barcode"), widget.item.barcode ?? "", color: kBlackColor, fontSize: 12),
                    _buildText(Locales.string(context, "description"), widget.item.description ?? "", color: kBlackColor, fontSize: 12),
                    if (widget.item.balance != null)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
LocaleText(
                              'balance',
                            style: textNormalBlackStyle.copyWith(
                              fontSize: getWidth(context) < 600 ? 10 : 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const Text(": "),
                          sizedBox5,
                          Expanded(
                            child: Text(
                              (widget.item.balance ?? 0).toString(),
                              style: textNormalBlackStyle.copyWith(
                                fontSize: getWidth(context) < 600 ? 10 : 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (selectedInventory?["wmsInventory"] == true && (widget.item.useWms ?? false))
                          Expanded(
                            child: CustomButton(
                              padding: 10,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  CupertinoPageRoute(
                                    builder: (_) => SelectWmsEntries(
                                      onSelect: (wms) {
                                        selectedWmsEntry = wms;
                                        setState(() {
                                          txtWmsPosition.text = wms["position"];
                                          widget.item.wmpPosition = wms["position"];
                                        });
                                      },
                                      itemId: widget.item.itemId!,
                                    ),
                                  ),
                                );
                              },
                              widget: Center(
                                child: LocaleText(
                                  "select_wms",
                                  style: textNormalWhiteStyle.copyWith(fontSize: 12),
                                ),
                              ),
                            ),
                          ),
                        sizedBoxWidth5,
                        if (widget.item.useWms == true)
                          Expanded(
                            child: ReusableInput(
                              enabled: false,
                              labelSize: 10,
                              onChanged: (v) => widget.item.wmpPosition = v,
                              labelText: Locales.string(context, "wms_position"),
                              controller: txtWmsPosition,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 5),
                height: getWidth(context) / 3,
                color: kBlackColor.withValues(alpha: 0.54),
                width: 1,
              ),
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 38,
                      child: ReusableInput(
                        labelText: Locales.string(context, "quantity"),
                        borderRadius: 10,
                        enabled: false,
                        controller: txtQuantity,
                      ),
                    ),
                    sizedBox10,
                    Row(
                      children: [
                        if (widget.item.useLotNo == true)
                          Expanded(
                            flex: 3,
                            child: ReusableInput(
                              onChanged: (v) => widget.item.lotNo = v,
                              labelSize: 10,
                              enabled: false,
                              labelText: Locales.string(context, "lot_number"),
                              controller: txtLotNo,
                            ),
                          ),
                        sizedBoxWidth5,
                        if (enableReason)
                          Expanded(
                            flex: 3,
                            child: ReusableInput(
                              onChanged: (v) => widget.item.reason = v,
                              labelSize: 10,
                              enabled: false,
                              labelText: Locales.string(context, "reason"),
                              controller: txtReason,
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

  Widget _buildText(String title, String value, {Color? color, double? fontSize}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            color: color ?? kBlackColor,
            fontSize: fontSize ?? 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          " ${value.isEmpty ? "—" : value}",
          style: TextStyle(color: color ?? kBlackColor, fontSize: fontSize ?? 12),
        ),
      ],
    );
  }
}
