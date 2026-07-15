// ignore_for_file: use_build_context_synchronously

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../../../../constants.dart';
import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import '../../../../services/inventory counting services/i_c_api_services.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../data/wms_entries_data_source.dart';
import 'package:resturantpos/constants.dart';

class SelectWmsEntries extends StatefulWidget {
  const SelectWmsEntries({
    Key? key,
    required this.onSelect,
    required this.itemId,
  }) : super(key: key);
  final Function(Map<String, dynamic>) onSelect;
  final String itemId;

  @override
  State<SelectWmsEntries> createState() => _SelectWmsEntriesState();
}

class _SelectWmsEntriesState extends State<SelectWmsEntries> {
  bool isLoading = true;
  String errorText = "";
  final DataGridController wmsDataGridController = DataGridController();
  final ScrollController wmsScrollController = ScrollController();
  Map<String, dynamic>? selectedWms;
  List wmsEntries = [];
  List allWmsEntries = [];
  final txtSearch = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchWmsEntries();
  }

  Future<void> fetchWmsEntries() async {
    setState(() => isLoading = true);
    try {
      final newWmsEntries = await getWMSEntries(
        selectedInventory?["inventoryListId"] ?? "00000000-0000-0000-0000-000000000000",
        widget.itemId,
      ).catchError((er) {
        errorText = er.toString();
        return null;
      });

      if (newWmsEntries != null && (newWmsEntries["isSuccessful"] ?? false)) {
        wmsEntries = newWmsEntries["data"] ?? [];
        allWmsEntries = newWmsEntries["data"] ?? [];
        wmsEntries.sort();
        allWmsEntries.sort();
      } else {
        errorText = newWmsEntries?["message"] ?? Locales.string(context, "no_wms_found");
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    wmsScrollController.dispose();
    txtSearch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dataSource = WmsEntriesDataSource(
      wmsEntries: wmsEntries,
      context: context,
    );

    return Scaffold(
      appBar: AppBar(
        title: LocaleText('wms_entries'),
        centerTitle: true,
        leading: CupertinoNavigationBarBackButton(
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          SizedBox(
            width: 200,
            child: CupertinoTextField(
              onChanged: (String v) {
                if (v.isEmpty) {
                  setState(() {
                    wmsEntries.clear();
                    wmsEntries.addAll(allWmsEntries);
                  });
                } else {
                  final filtered = allWmsEntries
                      .where((item) =>
                          (item["position"] ?? "")
                              .toString()
                              .toLowerCase()
                              .contains(v.toLowerCase()))
                      .toList();
                  setState(() => wmsEntries = filtered);
                }
              },
              padding: paddingBy10,
              prefix: const Padding(
                padding: EdgeInsets.only(left: 8.0),
                child: Icon(Icons.search, color: kGreyColor),
              ),
              decoration: BoxDecoration(
                borderRadius: roundedRadiusBy30,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              placeholderStyle: const TextStyle(fontSize: 14, color: kGreyColor),
              placeholder: Locales.string(context, 'Position'),
              controller: txtSearch,
            ),
          ),
        ],
      ),
      body: wmsEntries.isEmpty
          ? Center(
              child: isLoading
                  ? const CupertinoActivityIndicator()
                  : Text('${Locales.string(context, "no_positions_found")}! $errorText'),
            )
          : Column(
              children: [
                sizedBoxHeight(12),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(kPaddingMedium),
                          child: SfDataGridTheme(
                            data: SfDataGridThemeData(
                              headerColor: kBlackColor,
                              sortIconColor: kWhiteColor,
                            ),
                            child: SfDataGrid(
                              verticalScrollController: wmsScrollController,
                              controller: wmsDataGridController,
                              highlightRowOnHover: true,
                              allowColumnsResizing: true,
                              columnWidthMode: ColumnWidthMode.lastColumnFill,
                              allowSorting: true,
                              showSortNumbers: true,
                              source: dataSource,
                              onCellTap: (CellDetail) {
                                if (CellDetail.rowColumnIndex.rowIndex > 0) {
                                  final index = CellDetail.rowColumnIndex.rowIndex - 1;
                                  if (index >= 0 && index < wmsEntries.length) {
                                    setState(() {
                                      selectedWms = Map<String, dynamic>.from(
                                        wmsEntries[index] is Map
                                            ? wmsEntries[index] as Map
                                            : {"position": wmsEntries[index].toString()},
                                      );
                                    });
                                  }
                                }
                              },
                              columns: <GridColumn>[
                                GridColumn(
                                  label: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Padding(
                                        padding: EdgeInsets.only(left: 20),
                                        child: LocaleText(
                                          'wms_entries',
                                          style: TextStyle(color: kWhiteColor),
                                        ),
                                      ),
                                    ],
                                  ),
                                  columnName: 'Position',
                                ),
                              ],
                              selectionMode: SelectionMode.single,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: CustomButton(
                          onTap: () {
                            if (selectedWms == null) {
                              showError(Locales.string(context, "please_select_a_wms"), context);
                              return;
                            }
                            widget.onSelect(selectedWms!);
                            Navigator.pop(context);
                          },
                          widget: Center(child: LocaleText("ok")),
                        ),
                      ),
                      sizedBoxWidth20,
                      if (selectedWms != null)
                        Expanded(
                          child: CustomButton(
                            padding: 5,
                            color: kTransparentColor,
                            borderColor: kBlackColor,
                            widget: Center(
                              child: Text(
                                selectedWms!["position"] ?? "",
                                style: const TextStyle(
                                  color: kBlackColor,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            onTap: () {},
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
