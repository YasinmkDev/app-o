// A Riverpod-powered page to Add Position By Noman karimi
import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/controllers/modifiers/modifier_groups_provider.dart';
import 'package:resturantpos/controllers/tax_provider.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/repositories/modifiers_repository.dart';
import 'package:resturantpos/widgets/reusable_input.dart';

import '../../../global/global_vars.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/tax/async_tax_map_dropdown.dart';
import '../../catalogs/choose_products.dart';

// ------------------ PROVIDERS ------------------
final isAddingProvider = StateProvider<bool>((ref) => false);
final selectedItemProvider = StateProvider<String?>((ref) => null);
final selectedModifierGroupProvider = StateProvider<Map?>((ref) => null);
final selectedTaxProvider = StateProvider<Map?>((ref) => null);


// ------------------ PAGE ------------------
class AddModifierPage extends ConsumerStatefulWidget {
  const AddModifierPage({
    super.key,
    this.initialProduct,
    this.existingModifier,
  });

  /// Optional: pre-selected product to use as the modifier's base item.
  final Map<String, dynamic>? initialProduct;

  /// When set, page is in edit mode and calls [ModifiersRepository.updateModifier].
  final Map<String, dynamic>? existingModifier;

  @override
  ConsumerState<AddModifierPage> createState() => _AddPositionPageState();
}

class _AddPositionPageState extends ConsumerState<AddModifierPage> {
  final _formKey = GlobalKey<FormState>();
  final txtName = TextEditingController();
  final txtPrice = TextEditingController();
  final txtSelectedItem = TextEditingController();
  final txtAmount = TextEditingController(text: '1');
  final txtItemQuantity = TextEditingController(text: '0');
  File? selImage;
  String? _existingImageBase64;
  var selectedCategory;

  var selectedItem;

  bool get _isEditMode => widget.existingModifier != null;

  @override
  void initState() {
    super.initState();
    if (widget.existingModifier != null) {
      _fillFormFromModifier(widget.existingModifier!);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scheduleSyncProviders();
      });
    } else if (widget.initialProduct != null) {
      selectedItem = widget.initialProduct;
      txtSelectedItem.text =
          widget.initialProduct!["name"]?.toString() ?? "";
    }
  }

  void _fillFormFromModifier(Map<String, dynamic> m) {
    txtName.text = m['name']?.toString() ?? '';
    txtPrice.text = (m['price'] ?? '').toString();
    txtAmount.text = (m['amount'] ?? 1).toString();
    txtItemQuantity.text = (m['item_quantity'] ?? 0).toString();
    hasPrice = m['has_price'] == true;
    isActive = m['is_active'] != false;
    isPercentage = m['is_percentage'] == true;
    multipleOption = m['multiple_option'] != false;
    multipleOptionUnique = m['multiple_option_unique'] == true;
    uniqueOption = m['unique_option'] == true;
    modifierGroupUniqueOption = m['modifier_group_unique_option'] != false;
    final img = m['image'];
    if (img is String && img.isNotEmpty) {
      _existingImageBase64 = img;
    }
    final iid = m['item_id']?.toString();
    if (iid != null && iid.isNotEmpty) {
      Map<String, dynamic>? found;
      for (final e in items) {
        if (e is Map && e['item_id']?.toString() == iid) {
          found = Map<String, dynamic>.from(e);
          break;
        }
      }
      if (found != null) {
        selectedItem = found;
        txtSelectedItem.text = found['name']?.toString() ?? '';
      } else {
        final stub = <String, dynamic>{
          'item_id': iid,
          'name': m['item_name'] ?? m['product_name'] ?? '',
        };
        selectedItem = stub;
        txtSelectedItem.text = stub['name']?.toString() ?? '';
      }
    }
  }

  void _scheduleSyncProviders({int attempt = 0}) {
    if (!_isEditMode || attempt > 50 || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final groups = ref.read(modifierGroupsProvider).valueOrNull;
      final taxes = ref.read(taxProvider).valueOrNull;
      if (groups != null &&
          taxes != null &&
          groups.isNotEmpty &&
          taxes.isNotEmpty) {
        final m = widget.existingModifier!;
        final gid = m['modifier_group_id']?.toString();
        for (final g in groups) {
          if (g is Map &&
              g['modifier_group_id']?.toString() == gid) {
            // Use the same Map instance as [items] so DropdownButtonFormField
            // matches [value] to an entry in [items].
            ref.read(selectedModifierGroupProvider.notifier).state = g;
            break;
          }
        }
        final tid = m['tax_id']?.toString();
        for (final t in taxes) {
          if (t is Map && t['tax_id']?.toString() == tid) {
            ref.read(selectedTaxProvider.notifier).state = t;
            break;
          }
        }
        setState(() {});
      } else {
        _scheduleSyncProviders(attempt: attempt + 1);
      }
    });
  }

  // Boolean fields (with same defaults as current body)
  bool isActive = true;
  bool hasPrice = false; // will be overridden by price > 0 when building body; user can set explicitly
  bool isPercentage = false;
  bool multipleOption = true;
  bool multipleOptionUnique = false;
  bool uniqueOption = false;
  bool modifierGroupUniqueOption = true;
  Future<void> submitModifier() async {
    if (selectedItem == null) {
      showError('Please select a product', context);
      return;
    }
    final selectedGroup = ref.read(selectedModifierGroupProvider);
    final selectedTax = ref.read(selectedTaxProvider);
    if (selectedGroup == null) {
      showError('Please select a modifier group', context);
      return;
    }
    if (selectedTax == null) {
      showError('Please select a tax', context);
      return;
    }

    ref.read(isAddingProvider.notifier).state = true;
    try {
      final priceValue = double.tryParse(txtPrice.text) ?? 0.0;
      final amountValue = int.tryParse(txtAmount.text) ?? 1;
      final itemQuantityValue = double.tryParse(txtItemQuantity.text) ?? 0.0;
      double taxRate = 0.0;
      final rateRaw = selectedTax['rate'];
      if (rateRaw != null) {
        taxRate = double.tryParse(rateRaw.toString()) ?? 0.0;
      }
      final pricewithTax = priceValue * (1 + taxRate / 100);
      final vatAmount = pricewithTax - priceValue;

      String? imagePayload;
      if (selImage != null) {
        imagePayload = base64Encode(selImage!.readAsBytesSync());
      } else if (_existingImageBase64 != null &&
          _existingImageBase64!.isNotEmpty) {
        imagePayload = _existingImageBase64;
      }

      final body = <String, dynamic>{
        "name": txtName.text,
        "item_id": selectedItem!["item_id"],
        "has_price": hasPrice || priceValue > 0,
        "amount": amountValue,
        "price": priceValue,
        "pricewithTax": pricewithTax,
        "vat": vatAmount,
        "item_quantity": itemQuantityValue,
        "modifier_group_id": selectedGroup["modifier_group_id"],
        "modifier_group_name": selectedGroup["name"],
        "is_active": isActive,
        "employeeId": signedUser?.employeeId ?? nullId,
        "companyId": signedBranch?["companyId"] ?? nullId,
        "branchId": signedBranch?["branchId"] ?? nullId,
        "tax_id": selectedTax["tax_id"],
        "image": imagePayload,
        "is_percentage": isPercentage,
        "multiple_option": multipleOption,
        "multiple_option_unique": multipleOptionUnique,
        "unique_option": uniqueOption,
        "modifier_group_unique_option": modifierGroupUniqueOption,
      };
      if (_isEditMode) {
        body["modifier_id"] = widget.existingModifier!["modifier_id"];
      }

      final repo = ModifiersRepository();
      final Map<String, dynamic> result = _isEditMode
          ? await repo.updateModifier(body)
          : await repo.createModifier(body);

      if (!mounted) return;
      if (result["isSuccessful"] == true) {
        showAlert(
          context,
          _isEditMode
              ? 'Modifier updated successfully'
              : 'Modifier Created Successfully',
        );
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) Navigator.pop(context, true);
        });
      } else {
        showError(
          result["message"]?.toString() ??
              (_isEditMode ? 'Failed to update modifier' : 'Failed to add Modifier'),
          context,
        );
      }
    } catch (e) {
      if (mounted) showError(e.toString(), context);
    } finally {
      if (mounted) {
        ref.read(isAddingProvider.notifier).state = false;
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    // Navigator.pop(context);
    final isAdding = ref.watch(isAddingProvider);
    final modifierGroupsAsync = ref.watch(modifierGroupsProvider);
    final taxesAsync = ref.watch(taxProvider);
    final selectedGroup = ref.watch(selectedModifierGroupProvider);
    final selectedTax = ref.watch(selectedTaxProvider);

    return Scaffold(
      appBar: AppBar(
        title: LocaleText(_isEditMode ? 'edit_modifier' : 'add_modifier'),
        leading: IconButton(
          onPressed: () {
            ref.read(isAddingProvider.notifier).state = false;
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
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
                          labelText: 'Price',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter Price';
                          }
                          return null;
                        },
                        controller: txtPrice,
                      ),
                    ),
                  ],
                ),
              sizedBoxHeight(15),
              Row(
                children: [

                  Expanded(
                    child: modifierGroupsAsync.when(
                      data: (groups)
                      {
                        return DropdownButtonFormField<Map>(
                          value: selectedGroup,
                          isExpanded: true,
                          items: groups
                              .map<DropdownMenuItem<Map>>(
                                  (item) => DropdownMenuItem<Map>(
                                        value: item,
                                        child: Text(
                                          item['name'] ?? '',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ))
                              .toList(),
                          onChanged: (value) {
                            ref.read(selectedModifierGroupProvider.notifier)
                                .state = value;
                          },
                          decoration: const InputDecoration(
                            labelText: 'Modifier Groups',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a modifiers group';
                            }
                            return null;
                          },
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Row(
                        children: [
                          Expanded(child: Text('Error loading groups: $e')),
                          sizedBoxWidth5,
                          SizedBox(height:30,width:70,child: CustomButton(
                              padding: 0,onTap: (){
                            ref.read(modifierGroupsProvider.notifier).refresh();
                          }, widget: Center(child: LocaleText("Retry"),)))
                        ],
                      ),
                    ),
                  ),
                  sizedBoxWidth(10),
                  Expanded(
                    child: AsyncTaxMapDropdown(
                      taxesAsync: taxesAsync,
                      selectedTax: selectedTax,
                      onChanged: (value) {
                        ref.read(selectedTaxProvider.notifier).state = value;
                      },
                      onRetry: () => ref.read(taxProvider.notifier).refresh(),
                      validator: (value) {
                        if (value == null) {
                          return Locales.string(
                            context,
                            'please_select_a_tax',
                          );
                        }
                        return null;
                      },
                    ),
                  ),

                ],
              ),
              sizedBoxHeight(10),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ReusableInput(
                      borderRadius: 5,
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (_) => ChooseProducts(
                              onSelect: (product) {
                                setState(() {
                                  selectedItem = product;
                                  txtSelectedItem.text =
                                      product['name'] ?? '';
                                });
                              },
                            ),
                          ),
                        );
                      },
                      padding: 5,
                      labelText: 'Product',
                      controller: txtSelectedItem,
                    ),
                  ),
                ],
              ),
                sizedBoxHeight(10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Amount',
                          border: OutlineInputBorder(),
                          hintText: '1',
                        ),
                        controller: txtAmount,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    sizedBoxWidth(10),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Item quantity',
                          border: OutlineInputBorder(),
                          hintText: '0',
                        ),
                        controller: txtItemQuantity,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ),
                sizedBoxHeight(10),
                // Boolean options (one per body field)
                SwitchListTile(
                  title: const Text('Has price'),
                  value: hasPrice,
                  onChanged: (v) => setState(() => hasPrice = v),
                ),
                SwitchListTile(
                  title: LocaleText('is_active'),
                  value: isActive,
                  onChanged: (v) => setState(() => isActive = v),
                ),
                SwitchListTile(
                  title: const Text('Is percentage'),
                  value: isPercentage,
                  onChanged: (v) => setState(() => isPercentage = v),
                ),
                SwitchListTile(
                  title: const Text('Multiple option'),
                  value: multipleOption,
                  onChanged: (v) => setState(() => multipleOption = v),
                ),
                SwitchListTile(
                  title: const Text('Multiple option unique'),
                  value: multipleOptionUnique,
                  onChanged: (v) => setState(() => multipleOptionUnique = v),
                ),
                SwitchListTile(
                  title: const Text('Unique option'),
                  value: uniqueOption,
                  onChanged: (v) => setState(() => uniqueOption = v),
                ),
                SwitchListTile(
                  title: const Text('Modifier group unique option'),
                  value: modifierGroupUniqueOption,
                  onChanged: (v) => setState(() => modifierGroupUniqueOption = v),
                ),
                sizedBoxHeight(10),
                Row(children: [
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
                          child: _buildModifierImagePreview(),
                        ),
                      ),
                      Container(
                        child: (selImage == null &&
                                (_existingImageBase64 == null ||
                                    _existingImageBase64!.isEmpty))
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
                                    _existingImageBase64 = null;
                                  });
                                },
                              )),
                        ),
                      ),
                    ],
                  ),

                ),

              ],),
              const SizedBox(height: 32),
              Center(
                child: ElevatedButton(
                  onPressed: isAdding
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            await submitModifier();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kBlueAccentColor,
                    padding: EdgeInsets.symmetric(
                        horizontal: 40, vertical: kPaddingMedium),
                    minimumSize: const Size(200, 48),
                  ),
                  child: isAdding
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: kWhiteColor,
                          ),
                        )
                      : LocaleText(
                          _isEditMode ? 'update' : 'save',
                          style: textNormalWhiteStyle,
                        ),
                ),
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModifierImagePreview() {
    if (selImage != null) {
      return Row(
        children: [
          Expanded(
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: roundedRadiusBy15,
                image: DecorationImage(
                  image: FileImage(selImage!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      );
    }
    if (_existingImageBase64 != null && _existingImageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(_existingImageBase64!);
        return Row(
          children: [
            Expanded(
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: roundedRadiusBy15,
                  image: DecorationImage(
                    image: MemoryImage(bytes),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ],
        );
      } catch (_) {
        // fall through to placeholder
      }
    }
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 150,
            padding: EdgeInsets.all(5),
            child: const Icon(
              Icons.add_photo_alternate_outlined,
              color: kGreyColor,
              size: 80,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> pickImage(ImageSource source) async {
    final x = await ImagePicker().pickImage(
      source: source,
      imageQuality: 30,
    );
    if (x != null) {
      setState(() {
        selImage = File(x.path);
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
