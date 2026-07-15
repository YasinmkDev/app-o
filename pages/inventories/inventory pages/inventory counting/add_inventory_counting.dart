import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:uuid/uuid.dart';

import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import '../../../../services/inventory counting services/i_c_api_services.dart';
import '../../../../utils.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/reusable_input.dart';
import 'package:resturantpos/constants.dart';

class AddInventoryCounting extends StatefulWidget {
  const AddInventoryCounting({Key? key}) : super(key: key);

  @override
  State<AddInventoryCounting> createState() => _AddInventoryCountingState();
}

class _AddInventoryCountingState extends State<AddInventoryCounting> {
  final TextEditingController txtReason = TextEditingController();
  final TextEditingController txtDate = TextEditingController();
  final TextEditingController txtDescription = TextEditingController();
  final TextEditingController txtEmployee = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    txtEmployee.text = signedUser?.username ?? '';
  }

  Future<void> selectDateTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(txtDate.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate == null) return;
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
          DateTime.tryParse(txtDate.text) ?? DateTime.now()),
    );
    if (pickedTime == null) return;
    setState(() {
      txtDate.text = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      ).toString();
    });
  }

  Future<bool> validate() async {
    return formKey.currentState?.validate() ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20),
            width: getWidth(context),
            height: getHeight(context),
            child: Form(
              key: formKey,
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.only(
                    bottom: 50, right: 10, left: 10, top: 20),
                children: [
                  Row(
                    children: [
                      const CupertinoNavigationBarBackButton(color: kBlackColor),
                      LocaleText(
                        'add_new_inventory_counting',
                        style: TextStyle(
                            color: kBlackColor,
                            fontSize: 28,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.start,
                      ),
                    ],
                  ),
                  sizedBoxHeight(20),
                  Row(
                    children: [
                      Expanded(
                        child: ReusableInput(
                          controller: txtReason,
                          labelText: Locales.string(context, 'reason'),
                          errorText: Locales.string(context, "value_cant_be_empty"),
                          keyboardType: TextInputType.text,
                        ),
                      ),
                      sizedBoxWidth(10),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: InkWell(
                            onTap: selectDateTime,
                            child: ReusableInput(
                              enabled: false,
                              errorText: Locales.string(context, "value_cant_be_empty"),
                              labelText: Locales.string(context, 'date'),
                              controller: txtDate,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  sizedBoxHeight(20),
                  Row(
                    children: [
                      Expanded(
                        child: ReusableInput(
                          controller: txtEmployee,
                          enabled: false,
                          labelText: Locales.string(context, 'employee'),
                          errorText: Locales.string(context, "value_cant_be_empty"),
                          keyboardType: TextInputType.text,
                        ),
                      ),
                    ],
                  ),
                  sizedBoxHeight(20),
                  Row(
                    children: [
                      Expanded(
                        child: ReusableInput(
                          controller: txtDescription,
                          maxLines: 5,
                          labelText: Locales.string(context, 'description'),
                          errorText: Locales.string(context, "value_cant_be_empty"),
                          keyboardType: TextInputType.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 80),
                  if (!isSaving)
                    CustomButton(
                      onTap: () async {
                        if (!await validate()) return;
                        setState(() => isSaving = true);
                        final String newGuid = const Uuid().v4();
                        final Map<String, dynamic> counting = {
                          'inventoryCountingId': newGuid,
                          'inventoryNo': 0,
                          'inventoryDate': Utils.formatDateTimeToISO8601(
                              DateTime.parse(txtDate.text)),
                          'inventoryListId': selectedInventory?['inventoryListId'] ??
                              '00000000-0000-0000-0000-000000000000',
                          'branchId': branchId,
                          'employeeId': signedUser?.employeeId ??
                              '00000000-0000-0000-0000-000000000000',
                          'transactionEmployeeId': signedUser?.employeeId ??
                              '00000000-0000-0000-0000-000000000000',
                          'companyId': signedBranch?['companyId'] ??
                              '00000000-0000-0000-0000-000000000000',
                          'description': txtDescription.text,
                          'reason': txtReason.text,
                          'status': 0,
                          'differenceCostWithTax': 0,
                          'differenceCost': 0,
                          'differencePriceWithTax': 0,
                          'differencePrice': 0,
                        };
                        try {
                          final Map<String, dynamic>? body =
                              await addInventoryCounting(counting);
                          if (!mounted) return;
                          if (body?['isSuccessful'] == true) {
                            showAlert(context,
                                Locales.string(context, 'record_updated_successfully'));
                            setState(() => isSaving = false);
                            Navigator.pop(context);
                          } else {
                            showError(
                                body?['message'] ?? 'Failed to add inventory counting',
                                context);
                            setState(() => isSaving = false);
                          }
                        } catch (error) {
                          if (!mounted) return;
                          showError(error.toString(), context);
                          setState(() => isSaving = false);
                        }
                      },
                      margin: 15,
                      borderRadius: 30,
                      widget: LocaleText(
                      'save',
                        style: TextStyle(
                            color: kBlackColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    const Center(child: CupertinoActivityIndicator()),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
