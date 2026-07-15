import 'dart:convert';
import 'package:resturantpos/constants.dart';

import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../models/item.dart';
import '../../utils.dart';
import '../custom_button.dart';
import '../number_keyboard.dart';
import '../reusable_input.dart';

showRequireQuantityDialog(
    {context,
    required VoidCallback onTap,
    required txtQuantity,
    // required List<String> measures
    }) {
  // String selectedMeasure = measures.first;
  showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (
      BuildContext dialogContext,
    ) {
      // AlertDialog uses IntrinsicWidth, which breaks NumberKeyboard's LayoutBuilder.
      final screenW = MediaQuery.sizeOf(dialogContext).width;
      final maxW = (screenW - 32).clamp(280.0, 520.0);
      return Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: StatefulBuilder(builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LocaleText(
                          'Enter quantity',
                          style: textNormalStyle.copyWith(
                              fontWeight: FontWeight.w800, fontSize: 18),
                        ),
                      ],
                    ),
                    sizedBoxHeight(10),
                    ReusableInput(
                      borderRadius: 10,
                      controller: txtQuantity,
                      labelText: "Quantity",
                    ),
                    sizedBoxHeight(10),
                    SizedBox(
                      height: 300,
                      width: double.infinity,
                      child: NumberKeyboard(
                        textEditingController: txtQuantity,
                        isLogin: false,
                        onLoginTapped: () {},
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            padding: 10,
                            widget: LocaleText(
                              'Ok',
                              style: textNormalWhiteStyle,
                            ),
                            onTap: onTap,
                          ),
                        ),
                        sizedBoxWidth10,
                        Expanded(
                          child: CustomButton(
                            padding: 10,
                            widget: LocaleText(
                              'Cancel',
                              style: textNormalWhiteStyle,
                            ),
                            onTap: () {
                              Navigator.of(dialogContext).pop();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      );
    },
  );
}

showRequestPriceChangeDialog(
    {context,
    required VoidCallback onTap,
    required txtPrice,
    required txtQuantity,
    required txtReason,
    required Product item,
    required int quantity}) {
  txtPrice.text = item.price.toString();
  txtQuantity.text = quantity.toString();
  showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (
      BuildContext dialogContext,
    ) {
      return AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
        content: StatefulBuilder(builder: (context, setModalState) {
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ReusableInput(
                      borderRadius: 10,
                      controller: txtPrice,
                      labelText: "Price",
                    ),
                  ),
                  sizedBoxWidth(10),
                  Expanded(
                    child: ReusableInput(
                      borderRadius: 10,
                      controller: txtQuantity,
                      labelText: "Quantity",
                    ),
                  ),
                ],
              ),
              sizedBoxHeight(10),
              Row(
                children: [
                  Text(
                    item.barcode ?? "",
                    style: textNormalStyle,
                  ),
                  Text(
                    "-",
                    style: textNormalStyle,
                  ),
                  Text(
                    item.upcSku ?? "",
                    style: textNormalStyle,
                  ),
                  Text(
                    "-",
                    style: textNormalStyle,
                  ),
                  Text(
                    item.maxPrice.toString(),
                    style: textNormalStyle,
                  ),
                  Text(
                    "-",
                    style: textNormalStyle,
                  ),
                  Text(
                    item.minPrice.toString(),
                    style: textNormalStyle,
                  ),
                  sizedBoxWidth(2),
                ],
              ),
              sizedBoxHeight(10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ReusableInput(
                      borderRadius: 10,
                      maxLines: 3,
                      controller: txtReason,
                      labelText: "Reason",
                    ),
                  ),
                ],
              ),
              sizedBoxHeight(10),
              item.image != null
                  ? SizedBox(
                      width: 400,
                      child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(5),
                              bottom: Radius.circular(5)),
                          child: Image.memory(
                            base64Decode(item.image!),
                            fit: BoxFit.cover,
                          )),
                    )
                  : Container(),
            ],
          );
        }),
        actions: <Widget>[
          Padding(
            padding: EdgeInsets.only(left: 10.0, right: 10, bottom: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: !isMobileView
                      ? getWidth(context) / 6
                      : getWidth(context) / 3,
                  child: CustomButton(
                    padding: 10,
                    widget: LocaleText(
                      'Ok',
                      style: textNormalWhiteStyle,
                    ),
                    onTap: onTap,
                  ),
                ),
                sizedBoxWidth10,
                SizedBox(
                  width: !isMobileView
                      ? getWidth(context) / 6
                      : getWidth(context) / 3,
                  child: CustomButton(
                    padding: 10,
                    widget: LocaleText(
                      'Cancel',
                      style: textNormalWhiteStyle,
                    ),
                    onTap: () async {
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}


showSignInDialog({
  context,
  required VoidCallback onTap,
  txtPassword,
  isLogging,
  txtReason,
  TextEditingController? txtUsername,
  bool requirePosAdministrator = false,
}) {
  if (requirePosAdministrator) {
    txtPassword?.clear();
    txtReason?.clear();
    txtUsername?.clear();
  }
  showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (
      BuildContext dialogContext,
    ) {
      final screenW = MediaQuery.sizeOf(dialogContext).width;
      final maxW = (screenW - 32).clamp(280.0, 520.0);
      return Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: StatefulBuilder(builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LocaleText(
                          requirePosAdministrator
                              ? 'pos_administrator_sign_in'
                              : 'Enter password',
                          style: textNormalStyle.copyWith(
                              fontWeight: FontWeight.w800, fontSize: 18),
                        ),
                      ],
                    ),
                    if (requirePosAdministrator) ...[
                      sizedBoxHeight(8),
                      Center(
                        child: LocaleText(
                          'void_printed_line_enter_credentials',
                          style: textNormalStyle.copyWith(
                            fontSize: 13,
                            color: Theme.of(dialogContext)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                    sizedBoxHeight(10),
                    if (requirePosAdministrator && txtUsername != null) ...[
                      ReusableInput(
                        controller: txtUsername,
                        labelText: "username",
                      ),
                      sizedBoxHeight(10),
                    ],
                    ReusableInput(
                      controller: txtPassword,
                      labelText: "password",
                      eyeVisible: true,
                    ),
                    sizedBoxHeight(10),
                    ReusableInput(
                      controller: txtReason,
                      labelText: "Reason",
                    ),
                    sizedBoxHeight(10),
                    SizedBox(
                      height: 300,
                      width: double.infinity,
                      child: NumberKeyboard(
                        textEditingController: txtPassword,
                        isLogin: false,
                        onLoginTapped: () {},
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            padding: 10,
                            widget: LocaleText(
                              isLogging ? "Login" : 'Ok',
                              style: textNormalWhiteStyle,
                            ),
                            onTap: onTap,
                          ),
                        ),
                        sizedBoxWidth10,
                        Expanded(
                          child: CustomButton(
                            padding: 10,
                            widget: LocaleText(
                              'Cancel',
                              style: textNormalWhiteStyle,
                            ),
                            onTap: () {
                              Navigator.of(dialogContext).pop();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      );
    },
  );
}

String _surchargeDialogItemName(dynamic item) {
  if (item is! Map) return '';
  final raw = item['name']?.toString() ?? '';
  return raw.split(',').first.trim();
}

double _surchargeDialogAmount(dynamic item) {
  if (item is! Map) return 0;
  final a = item['amount'];
  if (a is num) return a.toDouble();
  return double.tryParse(a?.toString() ?? '') ?? 0;
}

void showSelectSurchargeDialog({
  required BuildContext context,
  required List surcharges,
  required List selectedSurcharges,
  required void Function(Map<String, dynamic> item) onItemTap,
}) {
  showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final cs = theme.colorScheme;
      final screen = MediaQuery.sizeOf(dialogContext);
      final maxW = (screen.width - 48).clamp(280.0, 520.0);
      final dialogH = (screen.height * 0.58).clamp(320.0, 520.0);

      return Dialog(
        backgroundColor: kTransparentColor,
        insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          width: maxW,
          height: dialogH,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cs.surface,
                Color.lerp(
                      cs.surface,
                      cs.surfaceContainerHighest,
                      0.85,
                    ) ??
                    cs.surfaceContainerHighest,
              ],
            ),
            border: Border.all(
              color: cs.primary.withValues(alpha: 0.35),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: cs.primary.withValues(alpha: 0.14),
                blurRadius: 28,
                spreadRadius: 0,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: kBlackColor.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(18, 16, 8, 16),
                decoration: BoxDecoration(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(21)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      cs.primary.withValues(alpha: 0.28),
                      cs.primary.withValues(alpha: 0.06),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.add_chart_rounded, color: cs.primary, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        Locales.string(dialogContext, 'surcharges'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(dialogContext)
                          .closeButtonLabel,
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: Icon(Icons.close_rounded, color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: cs.outline.withValues(alpha: 0.2)),
              Expanded(
                child: ListView.separated(
                  padding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  itemCount: surcharges.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = surcharges[index];
                    if (item is! Map) return const SizedBox.shrink();
                    final map = Map<String, dynamic>.from(item);
                    final name = _surchargeDialogItemName(map);
                    final amount = _surchargeDialogAmount(map);

                    return Material(
                      color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          final exists = selectedSurcharges.any((surcharge) =>
                              surcharge['surchargeId'] == map['surchargeId']);
                          if (!exists) {
                            onItemTap(map);
                            Navigator.of(dialogContext).pop();
                          } else {
                            showError(
                              Locales.string(
                                  context, 'surcharge_already_exists'),
                              context,
                            );
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      Locales.string(context, 'name'),
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      name.isEmpty ? '—' : name,
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    Locales.string(context, 'amount'),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    Utils.formatPrice(amount),
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: cs.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: OutlinedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cs.onSurface,
                    side: BorderSide(color: cs.outline.withValues(alpha: 0.45)),
                    padding: EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    Locales.string(dialogContext, 'cancel'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}



// void showAddCustomerInfoDialog({
//   required BuildContext context,
//   TextEditingController? txtCustomerName,
//   TextEditingController? txtPhone,
//   TextEditingController? txtEmail,
// }) {
//   showDialog(
//     context: context,
//     builder: (_) => Dialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Container(
//         padding: EdgeInsets.all(kPaddingMedium),
//         constraints:
//             BoxConstraints(minHeight: getHeight(context)/1.5, maxWidth: getWidth(context) / 1.5),
//         child: CustomerInfoPage(
//           txtCustomerName: txtCustomerName,
//         ),
//       ),
//     ),
//   );
// }


getWhiteNormalText(String text){
  return LocaleText(text,style: textNormalWhiteStyle,);
}
getBlackNormalText(String text){
  return LocaleText(text,style: textNormalWhiteStyle,);
}



