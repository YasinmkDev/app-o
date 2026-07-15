import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../reusable_input.dart';

void showCreditCardDetails({
  required BuildContext context,
  required VoidCallback onOkTap,
  required TextEditingController txtCardAutoNo,
  required TextEditingController txtCardNo,
  required TextEditingController txtCardReceiptNo,
  required Function onCardTypeChanged, // (String issuer)
}) {
  final creditCardTypes = getLocalAdministrationByName(creditCardsIssuersKey) != null &&  getLocalAdministrationByName(creditCardsIssuersKey)!.isNotEmpty
      ? getLocalAdministrationByName(creditCardsIssuersKey)!["administrationValue"]
      .toString()
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList()
      : <String>[];

  final debitCardTypes = getLocalAdministrationByName(debitCardIssuerKey) != null && getLocalAdministrationByName(debitCardIssuerKey)!.isNotEmpty
      ? getLocalAdministrationByName(debitCardIssuerKey)!["administrationValue"]
      .toString()
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList()
      : <String>[];

  CardTypes selectedCardType = CardTypes.CreditCard;
  String selectedIssuer = creditCardTypes.isNotEmpty ? creditCardTypes.first : "VISA";

  showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      String? validationError;
      return StatefulBuilder(builder: (context, setState) {
        final theme = Theme.of(context);
        final size = MediaQuery.of(context).size;
        final isWide = size.width >= 720;
        final issuers = selectedCardType == CardTypes.CreditCard ? creditCardTypes : debitCardTypes;

        if (issuers.isNotEmpty && !issuers.contains(selectedIssuer)) {
          selectedIssuer = issuers.first;
        }

        void _notifyIssuer() => onCardTypeChanged(selectedIssuer,selectedCardType);

        Widget _rowOrCol(Widget a, Widget b) {
          if (isWide) {
            return Row(
              children: [
                Expanded(child: a),
                const SizedBox(width: 12),
                Expanded(child: b),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              a,
              const SizedBox(height: 12),
              b,
            ],
          );
        }

        // Pretty “credit card” preview
        Widget _cardPreview() {
          final last4 = txtCardNo.text.trim();
          return Container(
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.primary.withValues(alpha: .85),
                  theme.colorScheme.primaryContainer.withValues(alpha: .85),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: .35),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: EdgeInsets.all(kPaddingMedium),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
                        decoration: BoxDecoration(
                          color: kWhiteColor.withValues(alpha: .15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: kWhiteColor.withValues(alpha: .25)),
                        ),
                        child: Text(
                          selectedIssuer.isEmpty ? "Issuer" : selectedIssuer,
                          style: const TextStyle(color: kWhiteColor, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
                        decoration: BoxDecoration(
                          color: kWhiteColor.withValues(alpha: .25),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: kWhiteColor.withValues(alpha: .4)),
                        ),
                        child: LocaleText(
                          "selected",
                          style: const TextStyle(color: kWhiteColor, fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Row(
                    children: [
                      const Icon(Icons.credit_card, color: kWhiteColor, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        last4.isEmpty ? "••••  ••••  ••••  ••••" : "••••  ••••  ••••  $last4",
                        style: const TextStyle(
                          color: kWhiteColor,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // Issuer “pills”
        Widget _issuerChips() {
          if (issuers.isEmpty) {
            return const SizedBox(height: 40, child: Center(child: LocaleText("No issuers")));
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: issuers.map((issuer) {
                final selected = issuer == selectedIssuer;
                return Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: selected,
                    label: Text(issuer),
                    avatar: Icon(
                      selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      size: 18,
                    ),
                    onSelected: (_) {
                      setState(() => selectedIssuer = issuer);
                      _notifyIssuer();
                    },
                    selectedColor: theme.colorScheme.secondaryContainer,
                    labelStyle: TextStyle(
                      color: selected ? theme.colorScheme.onSecondaryContainer : theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                    backgroundColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: .35),
                    side: BorderSide(
                      color: selected ? theme.colorScheme.secondary : theme.dividerColor,
                      width: selected ? 1.4 : 1,
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }

        return Dialog(
          insetPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.surfaceContainerHighest.withValues(alpha: .75),
                        theme.colorScheme.surfaceContainerHighest.withValues(alpha: .45),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.payments, color: theme.colorScheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LocaleText(
                          "card_details",
                          style: textNormalStyle.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content (no Flexible = dialog shrinks to content, no dead space)
                SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _cardPreview(),
                      const SizedBox(height: 12),

                      // Card type segmented chips
                      LocaleText("type", style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                        Wrap(
                          spacing: 10,
                          children: [
                            FilterChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const LocaleText("credit_card"),
                                  if (selectedCardType == CardTypes.CreditCard) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: LocaleText("selected", style: TextStyle(fontSize: textSmallStyle.fontSize, fontWeight: FontWeight.w600, color: theme.colorScheme.onPrimaryContainer)),
                                    ),
                                  ],
                                ],
                              ),
                              selected: selectedCardType == CardTypes.CreditCard,
                              avatar: Icon(selectedCardType == CardTypes.CreditCard ? Icons.check_circle : Icons.credit_card, size: 20, color: selectedCardType == CardTypes.CreditCard ? theme.colorScheme.primary : null),
                              onSelected: (_) {
                                setState(() {
                                  selectedCardType = CardTypes.CreditCard;
                                  if (creditCardTypes.isNotEmpty) selectedIssuer = creditCardTypes.first;
                                });
                                _notifyIssuer();
                              },
                            ),
                            FilterChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const LocaleText("debit_card"),
                                  if (selectedCardType == CardTypes.DebitCard) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: LocaleText("selected", style: TextStyle(fontSize: textSmallStyle.fontSize, fontWeight: FontWeight.w600, color: theme.colorScheme.onPrimaryContainer)),
                                    ),
                                  ],
                                ],
                              ),
                              selected: selectedCardType == CardTypes.DebitCard,
                              avatar: Icon(selectedCardType == CardTypes.DebitCard ? Icons.check_circle : Icons.payments, size: 20, color: selectedCardType == CardTypes.DebitCard ? theme.colorScheme.primary : null),
                              onSelected: (_) {
                                setState(() {
                                  selectedCardType = CardTypes.DebitCard;
                                  if (debitCardTypes.isNotEmpty) selectedIssuer = debitCardTypes.first;
                                });
                                _notifyIssuer();
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Issuer row
                        LocaleText("issuer", style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        _issuerChips(),
                        const SizedBox(height: 12),

                        // Inputs
                        LocaleText("details", style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),

                        _rowOrCol(
                          ReusableInput(
                            borderRadius: 12,
                            controller: txtCardAutoNo,
                            labelText: "Terminal #",
                            onChanged: (_) => setState(() => validationError = null),
                          ),
                          ReusableInput(
                            borderRadius: 12,
                            controller: txtCardReceiptNo,
                            labelText: "Bank Authorization Ref",
                            onChanged: (_) => setState(() => validationError = null),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Card last 4 + helper (ReusableInput uses LocaleText on labelText, so pass keys not translated strings)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ReusableInput(
                              borderRadius: 12,
                              controller: txtCardNo,
                              maxCharacters: 4,
                              labelText: "card_no",
                              onChanged: (_) => setState(() => validationError = null),
                            ),
                            const SizedBox(height: 4),
                            LocaleText(
                              "enter_only_the_last_4_digits_we_never_store_full_card_numbers",
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                            ),
                          ],
                        ),

                        // Inline validation error (shown inside dialog so it's not hidden behind it)
                        if (validationError != null && validationError!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: theme.colorScheme.error),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline, color: theme.colorScheme.error, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    validationError!,
                                    style: TextStyle(color: theme.colorScheme.onErrorContainer, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 12),

                        // CTAs: Cancel (left), Confirm (right); same size, same border radius; Cancel red
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: ElevatedButton.icon(
                                  onPressed: () => Navigator.pop(dialogContext),
                                  icon: const Icon(Icons.close, size: 18),
                                  label: const LocaleText("Cancel"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: kRedColor,
                                    foregroundColor: kWhiteColor,
                                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: kPaddingMedium),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    if (txtCardReceiptNo.text.isEmpty || txtCardAutoNo.text.isEmpty) {
                                      setState(() {
                                        validationError = Locales.string(context, "please_fill_terminal_and_bank_authorization");
                                      });
                                      return;
                                    }
                                    setState(() => validationError = null);
                                    onOkTap();
                                  },
                                  icon: const Icon(Icons.check, size: 18, color: kWhiteColor),
                                  label: LocaleText('confirm', style: textNormalWhiteStyle),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: theme.colorScheme.primary,
                                    foregroundColor: kWhiteColor,
                                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: kPaddingMedium),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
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
        );
      });
    },
  );
}
