// A Riverpod-powered page to Add Position By Noman karimi
import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/pages/management/combo%20management/add_combo_list_group.dart';
import 'package:resturantpos/repositories/combo_repository.dart';
import 'package:resturantpos/widgets/reusable_input.dart';

import '../../../controllers/dinein providers/position_types_provider.dart';
import '../../../global/global_vars.dart';
import '../../../widgets/simple_cupertino_dialog.dart';

// ------------------ PROVIDERS ------------------
final isAddingProvider = StateProvider<bool>((ref) => false);
final selectedCategoryProvider = StateProvider<String?>((ref) => null);


// ------------------ PAGE ------------------
class AddComboPage extends ConsumerStatefulWidget {
  const AddComboPage({super.key});

  @override
  ConsumerState<AddComboPage> createState() => _AddPositionPageState();
}

class _AddPositionPageState extends ConsumerState<AddComboPage> {
  final _formKey = GlobalKey<FormState>();
  final txtDescription = TextEditingController();
  final txtName = TextEditingController();
  final txtBarcode = TextEditingController();
  final txtSku = TextEditingController();
  final txtFromDate = TextEditingController();
  final txtToDate = TextEditingController();
  File? selImage;
  var selectedCategory;
  int selectedColor = 0xFF2196F3; // Default: Material blue

  static const List<int> _comboColorPalette = [
    0xFF2196F3, 0xFF1976D2, 0xFF03A9F4, // Blues
    0xFF009688, 0xFF00897B,             // Teal
    0xFF4CAF50, 0xFF43A047,             // Green
    0xFFFF9800, 0xFFF57C00,             // Orange
    0xFFE53935, 0xFFF44336,             // Red
    0xFF9C27B0, 0xFF7B1FA2,             // Purple
    0xFF3F51B5, 0xFF5C6BC0,             // Indigo
    0xFFFFC107, 0xFFFFB300,              // Amber
    0xFF00BCD4, 0xFF26C6DA,             // Cyan
    0xFFE91E63, 0xFFEC407A,             // Pink
    0xFF8BC34A, 0xFF7CB342,             // Lime
    0xFFFF5722, 0xFF795548,             // Deep orange, Brown
    0xFF607D8B, 0xFF78909C,             // Blue grey
  ];

  Future<void> addCombo() async {
    ref.read(isAddingProvider.notifier).state = true;
    final body = {
      "employeeId": signedUser?.employeeId??nullId,
      "branchId": branchId,
      "companyId": signedBranch?["companyId"]??nullId,
      "name": txtName.text,
      "description": txtDescription.text,
      "barcode": txtBarcode.text,
      "fromDate": txtFromDate.text,
      "toDate": txtToDate.text,
      "menuCategoryId": selectedCategory?["category_id"],
      "color": selectedColor & 0xFFFFFF,
      "sku": txtSku.text,
      "isActive": true,
      "photo": selImage !=null ? base64Encode(selImage!.readAsBytesSync()):null,
    };
    var result = await ComboRepository().createCombo(body).catchError((error) {
      showError(error.toString(), context);
      ref.read(isAddingProvider.notifier).state = false;
      return null;
    });
    if (result == null) return; // Error already shown in catchError
    if (result["isSuccesful"] == true || result["isSuccessful"] == true) {
      ref.read(isAddingProvider.notifier).state = false;
      if (!mounted) return;
      final data = result["data"];
      final comboId = data is Map
          ? data["id"]?.toString()
          : data?.toString();
      if (comboId == null || comboId.isEmpty) {
        showError(
          Locales.string(context, 'failed_to_add_combo'),
          context,
        );
        return;
      }
      final navigator = Navigator.of(context);
      showCupertinoModalPopup(
        context: context,
        builder: (dialogContext) {
          return SimpleCupertinoDialog(
            alertText: 'combo_created_successfully',
            contentText: 'do_you_want_to_move_to_next_level',
            yesPressed: () {
              Navigator.pop(dialogContext);
              Future.microtask(() {
                if (!mounted) return;
                navigator.push(
                  MaterialPageRoute(
                    builder: (_) => AddComboListGroupPage(
                      comboId: comboId,
                      groupId: '',
                    ),
                  ),
                );
              });
            },
            noPressed: () => Navigator.pop(dialogContext),
          );
        },
      );
    } else {
      ref.read(isAddingProvider.notifier).state = false;
      showError(
        result?["message"]?.toString() ??
            Locales.string(context, 'failed_to_add_combo'),
        context,
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    final isAdding = ref.watch(isAddingProvider);
    return Scaffold(
      appBar: AppBar(
        title: LocaleText('add_combo'),
        leading: IconButton(onPressed: (){
          ref.read(isAddingProvider.notifier).state = false;
          Navigator.pop(context);
    }, icon: Icon(Icons.arrow_back_ios),
        ) ),
      body: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              sizedBoxHeight(20),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                      ),
                      controller: txtName,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a Name';
                        }
                        return null;
                      },
                    ),
                  ),
                  sizedBoxWidth10,
                  Expanded(
                    child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Barcode',
                      border: OutlineInputBorder(),
                    ), validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a barcode';
                    }
                    return null;
                  },
                    controller: txtBarcode,
                  ),
                  )
                ],
              ),
              sizedBoxHeight(15),
              Row(
                children: [
                  Expanded(
                      child: ReusableInput(
                        borderRadius: 5,
                          labelText: "Sku", controller: txtSku,)),
                  sizedBoxWidth(10),
                  Expanded(
                      child: categories.isNotEmpty?
                      DropdownButtonFormField<String>(
                        initialValue: selectedCategory,
                        items: categories
                            .map<DropdownMenuItem<String>>((item) => DropdownMenuItem<String>(
                          value: item['category_id'],
                          child: Text(item['category_name'] ?? ''),
                        ))
                            .toList(),
                        onChanged: (value) {
                          ref.read(selectedCategoryProvider.notifier).state = value;
                        },
                        decoration: const InputDecoration(
                          labelText: 'Select Category',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a Category';
                          }
                          return null;
                        },
                      )
                          :SizedBox.shrink()),

                ],
              ),
              sizedBoxHeight(10),
              Row(
                children: [
                  Expanded(
                      child: ReusableInput(
                          onTap: () {
                            showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(DateTime.now().year - 15),
                                lastDate: DateTime(DateTime.now().year + 15))
                                .then((value) => {
                              if (value != null)
                                setState(() {
                                  txtFromDate.text = value.toString().substring(0, 10);
                                })
                            });
                          },
                        borderRadius: 5,
                          labelText: "From Date", controller: txtFromDate,
                      )),
                  sizedBoxWidth(10),
                  Expanded(child: ReusableInput(
                      onTap: () {
                        showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(DateTime.now().year - 15),
                            lastDate: DateTime(DateTime.now().year + 15))
                            .then((value) => {
                          if (value != null)
                            setState(() {
                              txtToDate.text = value.toString().substring(0, 10);
                            })
                        });
                      },
                      borderRadius: 5,
                      labelText: "To Date", controller: txtToDate)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                      child: ReusableInput(
                    maxLines: 10,
                      padding: 20,
                      borderRadius: 5,
                      labelText: "Description", controller: txtDescription)
                  ),
                  sizedBoxWidth(10),
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Material(
                          elevation: 5,
                          borderRadius: roundedRadiusBy15,
                          child: InkWell(
                            onTap: () {
                              showImagePickerOptions();
                            },
                            child: selImage == null
                                ? Row(
                              children: [
                                Expanded(
                                  child: Container(
                                      height: 150,
                                      padding: EdgeInsets.all(5),
                                      child: const Icon(
                                        Icons.add_photo_alternate_outlined,
                                        color: kGreyColor,
                                        size: 80,
                                      )),
                                ),
                              ],
                            )
                                : Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 200,
                                    decoration: BoxDecoration(
                                        borderRadius: roundedRadiusBy15,
                                        image: DecorationImage(
                                            image: FileImage(selImage!),
                                            fit: BoxFit.cover)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          child: selImage == null
                              ? null
                              : Material(
                            elevation: 5,
                            borderRadius: appSurfaceRadius,
                            color: kWhiteColor,
                            child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: appSurfaceRadius,
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    CupertinoIcons.delete,
                                    color: kPrimaryColor,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      selImage = null;
                                    });
                                  },
                                )),
                          ),
                        ),
                      ],
                    ),

                  ),
                  
                ],
              ),
              const SizedBox(height: 24),
              // Combo color picker at end of form
              Text(
                Locales.string(context, "combo_color"),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: EdgeInsets.all(kPaddingMedium),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? kGreyColor.withValues(alpha: 0.85)
                      : kGreyColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _comboColorPalette.map((int colorValue) {
                    final isSelected = selectedColor == colorValue;
                    return GestureDetector(
                      onTap: () => setState(() => selectedColor = colorValue),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Color(colorValue),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(colorValue).withValues(alpha: 0.5),
                              blurRadius: isSelected ? 10 : 4,
                              spreadRadius: isSelected ? 2 : 0,
                            ),
                            BoxShadow(
                              color: kBlackColor.withValues(alpha: 0.15),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                          border: Border.all(
                            color: isSelected ? kWhiteColor : kTransparentColor,
                            width: 3,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check_rounded,
                                color: Color(colorValue).computeLuminance() > 0.5
                                    ? kBlackColor.withValues(alpha: 0.87)
                                    : kWhiteColor,
                                size: 26,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 32),
              isAdding ? Center(child: CupertinoActivityIndicator()) : Center(
                child: ElevatedButton(
                  onPressed: () async{
                    if (_formKey.currentState!.validate()) {
                      if(isAdding) return;
                      ref.read(isAddingProvider.notifier).state = true;
                      await addCombo();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kBlueAccentColor,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: kPaddingMedium),
                  ),
                  child: Text("Save", style: textNormalWhiteStyle),
                ),
              )
            ],
            ),
          ),
        ),
      ),
    );
  }
  Future pickImage(ImageSource source) async{
    PickedFile? pickedFile = await ImagePicker.platform.pickImage(imageQuality: 30,source:source);
    if(pickedFile != null){
      // selImageData = await pickedFile.readAsBytes();
      setState(() {
        selImage = File(pickedFile.path);

      });
    }
  }

  void showImagePickerOptions(){
    showCupertinoModalPopup(
        context: context,
        builder: (context) => Material(
          borderRadius: BorderRadius.vertical(top: appSurfaceRadius.topLeft),
          child: CupertinoActionSheet(
            title: const Text('Select From',style: TextStyle(fontSize: 16),),
            cancelButton: CloseButton(
              onPressed: (){
                Navigator.pop(context);
              },
            ),
            actions: [
              CupertinoActionSheetAction(
                  onPressed: (){
                    pickImage(ImageSource.camera);
                    Navigator.pop(context);
                  },

                  child: const Text("Camera")
              ),
              CupertinoActionSheetAction(
                  onPressed: (){
                    pickImage(ImageSource.gallery);
                    Navigator.pop(context);
                  },
                  child: const Text("Gallery")
              ),
            ],
          ),
        )
    );
  }

}
