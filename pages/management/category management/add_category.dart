import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resturantpos/models/category.dart';
import 'package:resturantpos/controllers/items/category_providers.dart';
import 'package:uuid/uuid.dart';
import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/reusable_input.dart';

Uint8List? _decodeCategoryImageBase64(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final cleaned =
        raw.contains(',') ? raw.split(',').last.trim() : raw.trim();
    if (cleaned.isEmpty) return null;
    return base64Decode(cleaned);
  } catch (_) {
    return null;
  }
}

class AddOrEditCategory extends ConsumerStatefulWidget {
  final ItemCategory? category; // For edit functionality

  const AddOrEditCategory({Key? key, this.category}) : super(key: key);

  @override
  ConsumerState<AddOrEditCategory> createState() => _AddOrEditCategoryState();
}

class _AddOrEditCategoryState extends ConsumerState<AddOrEditCategory> {
  late TextEditingController txtCategoryName = TextEditingController();
  late TextEditingController txtDescription = TextEditingController();
  late TextEditingController txtSkuCode = TextEditingController();
  late TextEditingController txtSort = TextEditingController();

  File? selImage;
  final formKey = GlobalKey<FormState>();
  Uint8List? selImageData;
  String? selectedParentCategoryId;
  bool isActive = true;
  bool isMenu = true;
  bool showGrid = true;
  bool _isSaving = false;
  /// In edit mode, user removed the image (must not fall back to [widget.category!.image] on save).
  bool _clearedImage = false;

  bool get isUpdateMode => widget.category != null;

  bool get _hasImagePreview =>
      selImage != null ||
      (selImageData != null && selImageData!.isNotEmpty);

  /// Value must match exactly one [DropdownMenuItem] (same string as [items]).
  String? _parentCategoryDropdownValue() {
    final normalized = normalizeCategoryParentId(selectedParentCategoryId);
    if (normalized == null) return null;
    for (final cat in categories) {
      if (isUpdateMode) {
        final selfId =
            widget.category?.categoryId?.toString().toLowerCase();
        final rowId = cat['category_id']?.toString().toLowerCase();
        if (selfId != null && rowId != null && selfId == rowId) {
          continue;
        }
      }
      final id = cat['category_id']?.toString();
      if (id != null &&
          id.toLowerCase() == normalized.toLowerCase()) {
        return id;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    if (isUpdateMode) {
      _populateFieldsForUpdate();
    }
  }

  @override
  void dispose() {
    txtCategoryName.dispose();
    txtDescription.dispose();
    txtSkuCode.dispose();
    txtSort.dispose();
    super.dispose();
  }

  void _populateFieldsForUpdate() {
    final category = widget.category!;
    txtCategoryName.text = category.categoryName ?? '';
    txtDescription.text = category.description ?? '';
    txtSkuCode.text = category.skuCode ?? '';
    txtSort.text = category.sort?.toString() ?? '0';
    selectedParentCategoryId =
        normalizeCategoryParentId(category.parentCategoryId);
    isActive = category.isActive ?? true;
    isMenu = category.isMenu ?? true;
    showGrid = category.showGrid ?? true;
    selImageData = _decodeCategoryImageBase64(category.image);
    _clearedImage = false;
  }

  @override
  Widget build(BuildContext context) {
    final categoriesNotifier = ref.read(categoriesProvider.notifier);
    ref.watch(categoriesProvider);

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
                      CupertinoNavigationBarBackButton(
                        color: kTextColor,
                      ),
                      LocaleText(
                        isUpdateMode ? 'edit_category' : 'add_category',
                        style: TextStyle(
                            color: kTextColor,
                            fontSize: 28,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.start,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Material(
                        elevation: 1,
                        borderRadius: appSurfaceRadius,
                        child: InkWell(
                          onTap: () {
                            showImagePickerOptions();
                          },
                          child: !_hasImagePreview
                              ? Container(
                                  padding: EdgeInsets.all(20),
                                  child: const Icon(
                                    Icons.add_photo_alternate_outlined,
                                    color: kGreyColor,
                                    size: 80,
                                  ))
                              : ClipOval(
                                  child: SizedBox(
                                    width: 150,
                                    height: 150,
                                    child: selImage != null
                                        ? Image.file(
                                            selImage!,
                                            fit: BoxFit.cover,
                                            gaplessPlayback: true,
                                            errorBuilder: (_, __, ___) =>
                                                _imagePlaceholderIcon(),
                                          )
                                        : Image.memory(
                                            selImageData!,
                                            fit: BoxFit.cover,
                                            gaplessPlayback: true,
                                            errorBuilder: (_, __, ___) =>
                                                _imagePlaceholderIcon(),
                                          ),
                                  ),
                                ),
                        ),
                      ),
                      Container(
                        child: !_hasImagePreview
                            ? null
                            : Material(
                                elevation: 5,
                                borderRadius: appSurfaceRadius,
                                color: kTextColor,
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
                                          selImageData = null;
                                          if (isUpdateMode) {
                                            _clearedImage = true;
                                          }
                                        });
                                      },
                                    )),
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  ReusableInput(
                    controller: txtCategoryName,
                    labelText: 'category_name',
                    errorText: 'required',
                    keyboardType: TextInputType.text,
                  ),
                  sizedBox20,
                  // Parent Category Dropdown
                  DropdownButtonFormField<String>(
                    value: _parentCategoryDropdownValue(),
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText:
                          Locales.string(context, 'parent_category'),
                      border: OutlineInputBorder(
                        borderRadius: appButtonRadius,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: appButtonRadius,
                        borderSide: const BorderSide(color: kGreyColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: appButtonRadius,
                        borderSide: const BorderSide(
                            color: kPrimaryColor, width: 1.4),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark
                          ? kGreyColor.withValues(alpha: 0.8)
                          : kGreyColor.withValues(alpha: 0.1),
                    ),
                    items: [
                      DropdownMenuItem<String>(
                        value: null,
                        child: LocaleText('none'),
                      ),
                      ...categories.where((cat) {
                        if (!isUpdateMode) return true;
                        final selfId =
                            widget.category?.categoryId?.toString().toLowerCase();
                        final rowId =
                            cat['category_id']?.toString().toLowerCase();
                        if (selfId != null &&
                            rowId != null &&
                            selfId == rowId) {
                          return false;
                        }
                        return true;
                      }).map((cat) {
                        return DropdownMenuItem<String>(
                          value: cat['category_id']?.toString(),
                          child: Text(cat['category_name'] ?? ''),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedParentCategoryId = value;
                      });
                    },
                  ),
                  sizedBox20,
                  ReusableInput(
                    controller: txtDescription,
                    labelText: 'description',
                    keyboardType: TextInputType.text,
                    maxLines: 3,
                  ),
                  sizedBox20,
                  Row(
                    children: [
                      Expanded(
                        child: ReusableInput(
                          controller: txtSkuCode,
                          labelText: 'sku_code',
                          keyboardType: TextInputType.text,
                        ),
                      ),
                      sizedBoxWidth(10),
                      Expanded(
                        child: ReusableInput(
                          controller: txtSort,
                          labelText: 'sort',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  sizedBox20,
                  // Switches
                  Row(
                    children: [
                      Expanded(
                        child: SwitchListTile(
                          title: LocaleText('is_active'),
                          value: isActive,
                          onChanged: (value) {
                            setState(() {
                              isActive = value;
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: SwitchListTile(
                          title: LocaleText('is_menu'),
                          value: isMenu,
                          onChanged: (value) {
                            setState(() {
                              isMenu = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    title: LocaleText('show_grid'),
                    value: showGrid,
                    onChanged: (value) {
                      setState(() {
                        showGrid = value;
                      });
                    },
                  ),
                  sizedBox20,
                  const SizedBox(
                    height: 80,
                  ),
                  CustomButton(
                    onTap: () async {
                      if (!(formKey.currentState?.validate() ?? false)) {
                        return;
                      }
                      setState(() => _isSaving = true);
                      try {
                        await _handleSave(categoriesNotifier);
                      } finally {
                        if (mounted) {
                          setState(() => _isSaving = false);
                        }
                      }
                    },
                    margin: 15,
                    borderRadius: appButtonRadiusValue,
                    widget: _isSaving
                        ? const Center(
                            child:
                                CupertinoActivityIndicator(color: kWhiteColor),
                          )
                        : LocaleText(
                            isUpdateMode
                                ? 'update_category'
                                : 'create_category',
                            style: TextStyle(
                                color: kTextColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _imagePayloadForSave() {
    if (selImage != null) {
      return base64Encode(selImage!.readAsBytesSync());
    }
    if (selImageData != null && selImageData!.isNotEmpty) {
      return base64Encode(selImageData!);
    }
    if (isUpdateMode && _clearedImage) {
      return null;
    }
    if (isUpdateMode) {
      return widget.category!.image;
    }
    return null;
  }

  Widget _imagePlaceholderIcon() {
    return const Icon(
      Icons.broken_image_outlined,
      color: kGreyColor,
      size: 64,
    );
  }

  Future<void> _handleSave(CategoriesNotifier categoriesNotifier) async {
    try {
      String categoryId =
          isUpdateMode ? widget.category!.categoryId! : const Uuid().v4();

      // Get values from global vars
      final inventoryListIdValue = selectedInventory?["inventoryListId"] ?? "";
      final employeeIdValue = signedUser?.employeeId ?? "";
      final companyIdValue =
          signedBranch?["companyId"] ?? defaultCompany?["companyId"] ?? "";
      final branchIdValue = branchId.isNotEmpty ? branchId : "";
      final transactionEmployeeIdValue = signedUser?.employeeId ?? "";

      ItemCategory category = ItemCategory(
        categoryId: categoryId,
        categoryName: txtCategoryName.text.trim(),
        parentCategoryId:
            normalizeCategoryParentId(selectedParentCategoryId),
        color: 0,
        image: _imagePayloadForSave(),
        isActive: isActive,
        description: txtDescription.text.trim().isEmpty
            ? null
            : txtDescription.text.trim(),
        isMenu: isMenu,
        skuCode: txtSkuCode.text.trim().isEmpty ? null : txtSkuCode.text.trim(),
        inventoryListId:
            inventoryListIdValue.isEmpty ? null : inventoryListIdValue,
        sort: int.tryParse(txtSort.text.trim()) ?? 0,
        showGrid: showGrid,
        employeeId: employeeIdValue.isEmpty ? null : employeeIdValue,
        companyId: companyIdValue.isEmpty ? null : companyIdValue,
        branchId: branchIdValue.isEmpty ? null : branchIdValue,
        transactionEmployeeId: transactionEmployeeIdValue.isEmpty
            ? null
            : transactionEmployeeIdValue,
      );

      Map<String, dynamic> result;
      if (isUpdateMode) {
        result = await categoriesNotifier.updateCategory(category);
      } else {
        result = await categoriesNotifier.addCategory(category);
      }

      if (result["isSuccessful"] == true) {
        // Show success message
        final successMsg = result["message"] != null
            ? result["message"].toString()
            : Locales.string(
                context,
                isUpdateMode
                    ? 'category_updated_successfully'
                    : 'category_created_successfully');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMsg),
            backgroundColor: kGreenColor,
          ),
        );
        // Navigate back with true to trigger refresh
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        // Show error message
        final errorMsg = result["message"] != null
            ? result["message"].toString()
            : Locales.string(
                context,
                isUpdateMode
                    ? 'failed_to_update_category'
                    : 'failed_to_create_category');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: kRedColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showError("${Locales.string(context, 'error')}: $e", context);
      }
    }
  }

  Future pickImage(ImageSource source) async {
    XFile? pickedFile =
        await ImagePicker().pickImage(imageQuality: 30, source: source);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        selImageData = bytes;
        selImage = File(pickedFile.path);
        _clearedImage = false;
      });
    }
  }

  void showImagePickerOptions() {
    showCupertinoModalPopup(
        context: context,
        builder: (context) => Material(
              borderRadius:
                  BorderRadius.vertical(top: appSurfaceRadius.topLeft),
              child: CupertinoActionSheet(
                title: LocaleText(
                  'select_from',
                  style: const TextStyle(fontSize: 16),
                ),
                cancelButton: CloseButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                actions: [
                  CupertinoActionSheetAction(
                      onPressed: () {
                        pickImage(ImageSource.camera);
                        Navigator.pop(context);
                      },
                      child: LocaleText('camera')),
                  CupertinoActionSheetAction(
                      onPressed: () {
                        pickImage(ImageSource.gallery);
                        Navigator.pop(context);
                      },
                      child: LocaleText('gallery')),
                ],
              ),
            ));
  }

  uploadImage() {
    return "";
  }
}
