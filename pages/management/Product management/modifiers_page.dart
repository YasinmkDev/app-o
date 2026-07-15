import 'dart:convert';
import 'package:resturantpos/constants.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/controllers/modifiers/modifiers_provider.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/management/Product%20management/add_modifier.dart';
import 'package:resturantpos/repositories/modifiers_repository.dart';
import 'package:resturantpos/widgets/custom_button.dart';

import '../../../constants.dart';

final selectedModifierProvider = StateProvider<Map?>((ref) => null);

class ModifiersPage extends ConsumerWidget {
  const ModifiersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modifiersAsync = ref.watch(modifiersProvider);
    final modifierNotifier = ref.read(modifiersProvider.notifier);
    final selectedModifier = ref.watch(selectedModifierProvider);

    return Scaffold(
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          selectedModifier != null
              ? Container(
                  width: 100,
                  height: 60,
                  child: CustomButton(
                      color: kBlueColor.withValues(alpha: 0.6),
                      onTap: () async {
                        final mod =
                            Map<String, dynamic>.from(selectedModifier);
                        await Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (_) => AddModifierPage(
                              existingModifier: mod,
                            ),
                          ),
                        );
                        modifierNotifier.refreshData();
                        ref.read(selectedModifierProvider.notifier).state =
                            null;
                      },
                      widget: const Center(
                        child: Icon(Icons.edit, color: kWhiteColor),
                      )),
                )
              : SizedBox.shrink(),
          sizedBoxWidth(10),
          selectedModifier != null
              ? Container(
                  width: 100,
                  height: 60,
                  child: CustomButton(
                      color: kRedColor.withValues(alpha: 0.5),
                      onTap: () {
                        final mod = selectedModifier;
                        showCupertinoDialog<void>(
                          context: context,
                          builder: (dialogContext) {
                            var isDeleting = false;
                            return StatefulBuilder(
                              builder: (context, setModal) {
                                return CupertinoAlertDialog(
                                  title: Text(
                                    Locales.string(
                                      context,
                                      'do_you_want_to_delete_modifier',
                                    ),
                                  ),
                                  actions: [
                                    CupertinoDialogAction(
                                      onPressed: isDeleting
                                          ? null
                                          : () async {
                                              setModal(() => isDeleting = true);
                                              try {
                                                final body =
                                                    await ModifiersRepository()
                                                        .removeModifier(
                                                  mod["modifier_id"],
                                                );
                                                if (!context.mounted) return;
                                                Navigator.of(dialogContext)
                                                    .pop();
                                                if (body["isSuccessful"] ==
                                                    true) {
                                                  showAlert(
                                                    context,
                                                    Locales.string(
                                                      context,
                                                      'modifier_deleted_successfully',
                                                    ),
                                                  );
                                                  final mid = mod["modifier_id"];
                                                  allModifiers.removeWhere(
                                                    (m) =>
                                                        m["modifier_id"] ==
                                                        mid,
                                                  );
                                                  modifierNotifier
                                                      .refreshData();
                                                  ref
                                                      .read(
                                                          selectedModifierProvider
                                                              .notifier)
                                                      .state = null;
                                                } else {
                                                  showError(
                                                    body["message"]
                                                            ?.toString() ??
                                                        Locales.string(
                                                          context,
                                                          'failed_to_delete_modifier',
                                                        ),
                                                    context,
                                                  );
                                                }
                                              } catch (e) {
                                                if (context.mounted) {
                                                  setModal(
                                                      () => isDeleting = false);
                                                  showError(e.toString(),
                                                      context);
                                                }
                                              }
                                            },
                                      child: isDeleting
                                          ? const CupertinoActivityIndicator()
                                          : Text(
                                              Locales.string(context, 'yes'),
                                            ),
                                    ),
                                    CupertinoDialogAction(
                                      onPressed: isDeleting
                                          ? null
                                          : () => Navigator.of(dialogContext)
                                              .pop(),
                                      child: Text(
                                        Locales.string(context, 'cancel'),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        );
                      },
                      widget: Center(
                        child: Icon(
                          Icons.delete,
                          color: kRedColor,
                        ),
                      )),
                )
              : SizedBox.shrink(),
          sizedBoxWidth(10),
          Container(
            width: 160,
            height: 60,
            child: CustomButton(
                onTap: () async {
                  await Navigator.push(context,
                      CupertinoPageRoute(builder: (_) => AddModifierPage()));
                  // Always refresh when coming back, regardless of result
                  modifierNotifier.refreshData();
                },
                widget: Center(
                  child: LocaleText(
                    "add_modifier",
                    style: textNormalWhiteStyle,
                  ),
                )),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Refresh Row
          Padding(
            padding: EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: Locales.string(context, 'Search'),
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: appSurfaceRadius,
                      ),
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark
                          ? kGreyColor.withValues(alpha: 0.8)
                          : kGreyColor.withValues(alpha: 0.1),
                    ),
                    onChanged: modifierNotifier.setSearch,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 50,
                  width: 50,
                  child: CustomButton(
                      padding: 5,
                      onTap: () async {
                        await modifierNotifier.refreshData();
                      },
                      widget: modifiersAsync.when(
                        data: (_) => Icon(
                          Icons.refresh,
                          color: kWhiteColor,
                          size: 24,
                        ),
                        loading: () => SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: kWhiteColor,
                            strokeWidth: 2,
                          ),
                        ),
                        error: (_, __) => Icon(
                          Icons.refresh,
                          color: kWhiteColor,
                          size: 24,
                        ),
                      )),
                ),
              ],
            ),
          ),
          Expanded(
            child: modifiersAsync.when(
              data: (modifiers) {
                if (modifiers.isEmpty) {
                  return Center(
                    child: LocaleText(
                      'No modifiers found',
                      style: textNormalBlackStyle,
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(12),
                  itemCount: modifiers.length,
                  itemBuilder: (context, index) {
                    final modifier = modifiers[index] as Map<String, dynamic>;
                    final bool isSelected = selectedModifier != null &&
                        selectedModifier["modifier_id"] ==
                            modifier["modifier_id"];

                    final String name = (modifier["name"] ?? "").toString();
                    final double price = double.tryParse(
                            (modifier["price"] ?? "0").toString()) ??
                        0.0;
                    final double vat =
                        double.tryParse((modifier["vat"] ?? "0").toString()) ??
                            0.0;
                    final double priceWithTax = double.tryParse(
                            (modifier["pricewithTax"] ?? "0").toString()) ??
                        (price + vat);
                    final String groupName =
                        (modifier["modifier_group_name"] ?? "").toString();
                    final String? imageBase64 = modifier["image"];

                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      elevation: isSelected ? 4 : 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: roundedRadiusBy15,
                        side: BorderSide(
                          color: isSelected
                              ? kPrimaryColor
                              : kGreyColor.withValues(alpha: 0.2),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      color: isSelected
                          ? kPrimaryColor.withValues(alpha: 0.1)
                          : (Theme.of(context).brightness == Brightness.dark
                              ? kGreyColor.withValues(alpha: 0.9)
                              : kWhiteColor),
                      child: InkWell(
                        borderRadius: roundedRadiusBy15,
                        onTap: () {
                          ref.read(selectedModifierProvider.notifier).state =
                              isSelected ? null : modifier;
                        },
                        child: Padding(
                          padding: EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              // Image
                              if (imageBase64 != null && imageBase64.isNotEmpty)
                                ClipRRect(
                                  borderRadius: roundedRadiusBy15,
                                  child: Image.memory(
                                    base64Decode(imageBase64),
                                    fit: BoxFit.cover,
                                    width: 80,
                                    height: 80,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: kGreyColor.withValues(alpha: 0.2),
                                          borderRadius: roundedRadiusBy15,
                                        ),
                                        child: Icon(
                                          Icons.image_not_supported,
                                          color: kGreyColor.withValues(alpha: 0.4),
                                          size: 40,
                                        ),
                                      );
                                    },
                                  ),
                                )
                              else
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: kPrimaryColor.withValues(alpha: 0.1),
                                    borderRadius: roundedRadiusBy15,
                                  ),
                                  child: Icon(
                                    Icons.image,
                                    color: kPrimaryColor,
                                    size: 40,
                                  ),
                                ),
                              const SizedBox(width: 12),
                              // Content
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            name,
                                            style:
                                                textNormalBlackStyle.copyWith(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: isSelected
                                                  ? kPrimaryColor
                                                  : kTextColor,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          isSelected
                                              ? Icons.check_circle
                                              : Icons.radio_button_unchecked,
                                          color: isSelected
                                              ? kPrimaryColor
                                              : kGreyColor.withValues(alpha: 0.4),
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                    if (groupName.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        groupName,
                                        style: textNormalBlackStyle.copyWith(
                                          fontSize: 12,
                                          color: kGreyColor.withValues(alpha: 0.6),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              Locales.string(context, 'Price'),
                                              style:
                                                  textNormalBlackStyle.copyWith(
                                                fontSize: textSmallStyle.fontSize,
                                                color: kGreyColor.withValues(alpha: 0.6),
                                              ),
                                            ),
                                            Text(
                                              doFormat(price),
                                              style:
                                                  textNormalBlackStyle.copyWith(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: kTextColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              'Price with Tax',
                                              style:
                                                  textNormalBlackStyle.copyWith(
                                                fontSize: textSmallStyle.fontSize,
                                                color: kGreyColor.withValues(alpha: 0.6),
                                              ),
                                            ),
                                            Text(
                                              doFormat(priceWithTax),
                                              style:
                                                  textNormalBlackStyle.copyWith(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: kPrimaryColor,
                                              ),
                                            ),
                                          ],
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
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text("Error: $err")),
            ),
          )
        ],
      ),
    );
  }
}
