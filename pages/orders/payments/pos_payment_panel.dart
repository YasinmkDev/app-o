import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../repositories/payments/credit note/credit_note_repository.dart';
import '../../../repositories/payments/gift card/gift_card_repository.dart';
import '../../../services/api_services.dart';
import '../../../services/credibanco_payment_service.dart';
import '../../../services/device_detection_service.dart';
import '../../../services/email_service.dart';
import '../../../widgets/components/payment components/credit_card_details.dart';
import '../../../widgets/components/payment components/payment_summery.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/keyboards/number_keyboard_with_buttons.dart';
import '../../../widgets/payment_type_card.dart';
import '../../../utils.dart';
import '../../../widgets/reusable_input.dart';

final selectedPaymentIndexProvider = StateProvider<int?>((ref) => null);

/// Selected payment type Map (your maps come from `posPaymentTypes`)
final selectedPaymentTypeProvider = StateProvider<Map<String, dynamic>?>(
  (ref) => null,
);

/// Text for the numeric input (pending amount to add as a payment)
final receivedTextProvider = StateProvider<String>((ref) => "");

/// Toggle modes
final tipIsPercentageProvider = StateProvider<bool>((ref) => true);
final showProductionPaymentProvider = StateProvider<bool>((ref) => false);
final discountIsPercentageProvider = StateProvider<bool>((ref) => true);

enum PaymentPanelAction { exactAmount, pay, clear }

class PaymentPanelActionRequest {
  const PaymentPanelActionRequest({
    required this.action,
    required this.id,
  });

  final PaymentPanelAction action;
  final int id;
}

final paymentPanelActionRequestProvider =
    StateProvider<PaymentPanelActionRequest?>((ref) => null);

/// True while a payment is being submitted. The payment panel owns the actual
/// network call; the docked Pay button (rendered by the order/cart component)
/// watches this so it can show a spinner instead of looking inert.
final paymentPanelProcessingProvider = StateProvider<bool>((ref) => false);

/// User-entered values (as text); keep them text to match your TextFields
final tipInputTextProvider = StateProvider<String>((ref) => "");
final discountInputTextProvider = StateProvider<String>((ref) => "");

/// Credit notes list provider (auto-dispose for auto-refresh)
final creditNotesListProvider = FutureProvider.autoDispose
    .family<List<dynamic>, String?>((ref, customerId) async {
  if (customerId == null || customerId.trim().isEmpty) return <dynamic>[];
  final repo = ref.read(creditNoteRepositoryProvider);
  return await repo.getAllCreditNotesByCustomerId(customerId);
});

/// Gift cards list provider (auto-dispose for auto-refresh)
final giftCardsListProvider = FutureProvider.autoDispose
    .family<List<dynamic>, String?>((ref, customerId) async {
  if (customerId == null || customerId.trim().isEmpty) return <dynamic>[];
  final repo = ref.read(giftCardRepositoryProvider);
  return await repo.getAllGiftCardsByCustomerId(customerId);
});

class SelPaymentTypesNotifier extends Notifier<List<Map<String, dynamic>>> {
  @override
  List<Map<String, dynamic>> build() => [];

  void add(
      {required Map<String, dynamic> paymentType, required double amount}) {
    if (amount <= 0) return;
    final next = [
      ...state,
      {
        "name": paymentType["name"],
        "paymentType": paymentType["paymentType"],
        "photo": paymentType["photo"],
        "amount": amount,
      }
    ];
    state = next;
  }

  void removeAt(int index) {
    if (index < 0 || index >= state.length) return;
    final next = [...state]..removeAt(index);
    state = next;
  }

  void clear() {
    state = [];
  }

  double totalPaid() {
    double t = 0;
    for (final m in state) {
      final v = m["amount"];
      t += (v is num) ? v.toDouble() : 0.0;
    }
    return t;
  }
}

final selPaymentTypesProvider =
    NotifierProvider<SelPaymentTypesNotifier, List<Map<String, dynamic>>>(
  SelPaymentTypesNotifier.new,
);

class PaymentPanel extends ConsumerStatefulWidget {
  const PaymentPanel({
    super.key,
    required this.totalOrder,
    required this.posPaymentTypes,
    required this.posCurrencyTypes,
    this.showSalesWithTips = false,
    this.showManualDiscount = false,
    this.onPayAdded,
    this.onFinalize,
    this.customerId,
    this.customerEmail,
  });

  final double totalOrder;
  final List posPaymentTypes;
  final List posCurrencyTypes;

  final void Function(Map<String, dynamic> paymentLine)? onPayAdded;
  final Future<void> Function({
    required List<Map<String, dynamic>> payments,
    required double totalOrder,
    required double totalPaid,
    required double change,
  })? onFinalize;

  final bool showSalesWithTips;
  final bool showManualDiscount;
  final String? customerId;
  final String? customerEmail;

  @override
  ConsumerState<PaymentPanel> createState() => _PaymentPanelState();
}

class _PaymentPanelState extends ConsumerState<PaymentPanel> {
  final txtTotalOrder = TextEditingController();
  final txtReceived = TextEditingController();
  final txtDue = TextEditingController();
  final txtChange = TextEditingController();
  final txtTotalPaid = TextEditingController();
  final txtTip = TextEditingController();
  final txtDiscount = TextEditingController();
  final ScrollController _currencyScroll = ScrollController();
  final ScrollController _paymentTypesScroll = ScrollController();

  // CredibanCo device compatibility
  bool _isCredibanCoAvailable = false;
  bool _isCheckingCredibanCo = false;
  bool _isPaying = false;

  /// payment card details controllers
  var txtCardReceiptNo = TextEditingController();

  var selectedCardType = "VISA";
  var selectedCardAccountType = "Credit";

  var txtCardAutoNo = TextEditingController();
  var txtCardNo = TextEditingController();

  bool paymentGatewayVisible = false;

  Map<String, dynamic>? _selectedCreditNoteData;
  String? _selectedCreditNoteNumber;
  double _selectedCreditNoteAvailable = 0.0;
  int _selectedCreditNoteUsability = 0;

  Map<String, dynamic>? _selectedGiftCardData;
  String? _selectedGiftCardNumber;
  double _selectedGiftCardAvailable = 0.0;

  void _applyDefaultPaymentTypeFromAdministration() {
    final admin = getLocalAdministrationByName(defaultPaymentTypeKey);
    if (admin == null) return;

    final rawValue = admin["administrationValue"] ?? admin["value"];
    if (rawValue == null) return;

    final adminValue = rawValue.toString().trim();
    if (adminValue.isEmpty) return;

    final index = widget.posPaymentTypes.indexWhere((item) {
      final id = item["paymentTypeId"] ?? item["payment_type_id"] ?? item["id"];
      if (id == null) return false;
      return id.toString().trim() == adminValue;
    });

    if (index < 0) return;

    final item = widget.posPaymentTypes[index];
    ref.read(selectedPaymentIndexProvider.notifier).state = index;
    ref.read(selectedPaymentTypeProvider.notifier).state = item;
    txtReceived.clear();
    ref.read(receivedTextProvider.notifier).state = "";
    _recompute();
  }

  @override
  void initState() {
    super.initState();
    txtTotalOrder.text = Utils.formatPrice(widget.totalOrder);

    txtReceived.addListener(() {
      ref.read(receivedTextProvider.notifier).state = txtReceived.text;
      _recompute();
    });
    txtTip.addListener(() {
      ref.read(tipInputTextProvider.notifier).state = txtTip.text;
      _recompute();
    });
    txtDiscount.addListener(() {
      ref.read(discountInputTextProvider.notifier).state = txtDiscount.text;
      _recompute();
    });

    // Defer provider updates until after build (cannot modify providers in initState)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyDefaultPaymentTypeFromAdministration();
      _recompute();
      _checkCredibanCoAvailability();
    });
  }

  @override
  void dispose() {
    txtTotalOrder.dispose();
    txtReceived.dispose();
    txtDue.dispose();
    txtChange.dispose();
    txtTotalPaid.dispose();
    txtTip.dispose();
    txtDiscount.dispose();
    _currencyScroll.dispose();
    _paymentTypesScroll.dispose();
    super.dispose();
  }

  double _parse(String s) => double.tryParse(s.replaceAll(",", "")) ?? 0.0;

  double _tipValue(double base) {
    final asText = ref.read(tipInputTextProvider);
    final isPct = ref.read(tipIsPercentageProvider);
    final v = _parse(asText);
    return isPct ? base * v / 100.0 : v;
  }

  double _discountValue(double base) {
    final asText = ref.read(discountInputTextProvider);
    final isPct = ref.read(discountIsPercentageProvider);
    final v = _parse(asText);
    return isPct ? base * v / 100.0 : v;
  }

  void _resetCreditNoteSelection() {
    _selectedCreditNoteData = null;
    _selectedCreditNoteNumber = null;
    _selectedCreditNoteAvailable = 0.0;
    _selectedCreditNoteUsability = 0;
  }

  void _resetGiftCardSelection() {
    _selectedGiftCardData = null;
    _selectedGiftCardNumber = null;
    _selectedGiftCardAvailable = 0.0;
  }

  double _coerceToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      final normalized = value.replaceAll(RegExp(r'[^0-9\-,\.]'), '');
      return double.tryParse(normalized.replaceAll(',', '.')) ?? 0.0;
    }
    return 0.0;
  }

  String? _extractString(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value == null) continue;
      final str = value.toString().trim();
      if (str.isNotEmpty) return str;
    }
    return null;
  }

  double _extractAvailableAmount(Map<String, dynamic> data) {
    // For credit notes: totalRefunded - totalUsed
    if (data.containsKey('totalRefunded') && data.containsKey('totalUsed')) {
      final refunded = _coerceToDouble(data['totalRefunded']);
      final used = _coerceToDouble(data['totalUsed']);
      final available = refunded - used;
      if (available > 0) return available;
    }

    // For credit notes: totalNetRefunded - totalUsed
    if (data.containsKey('totalNetRefunded') && data.containsKey('totalUsed')) {
      final refunded = _coerceToDouble(data['totalNetRefunded']);
      final used = _coerceToDouble(data['totalUsed']);
      final available = refunded - used;
      if (available > 0) return available;
    }

    // Fallback to other keys
    final keys = [
      'availableAmount',
      'available_amount',
      'balance',
      'remainingBalance',
      'remaining_balance',
      'amountAvailable',
      'amount_available',
      'currentBalance',
      'current_balance',
      'value',
      'amount',
      'remaining',
      'totalAvailable',
      'total_available',
    ];
    for (final key in keys) {
      if (!data.containsKey(key)) continue;
      final amount = _coerceToDouble(data[key]);
      if (amount > 0) return amount;
    }
    return 0.0;
  }

  String? _extractInstrumentId(
      Map<String, dynamic> data, List<String> candidates) {
    for (final key in candidates) {
      if (!data.containsKey(key)) continue;
      final value = data[key];
      if (value == null) continue;
      final str = value.toString().trim();
      if (str.isNotEmpty && str != nullId) return str;
    }
    return null;
  }

  String? _instrumentCustomerId(Map<String, dynamic> data) {
    final keys = [
      'customerId',
      'customer_id',
      'customerID',
      'customer',
      'ownerId',
      'owner_id',
      'clientId',
      'client_id',
    ];
    return _extractString(data, keys);
  }

  bool _instrumentMatchesCustomer(Map<String, dynamic> data) {
    final selectedCustomerId = widget.customerId;
    if (selectedCustomerId == null || selectedCustomerId.trim().isEmpty) {
      return true;
    }
    final instrumentCustomer = _instrumentCustomerId(data);
    if (instrumentCustomer == null || instrumentCustomer.isEmpty) {
      return true;
    }
    return instrumentCustomer.toLowerCase() == selectedCustomerId.toLowerCase();
  }

  void _applyInstrumentSelection(
    Map<String, dynamic> paymentType,
    int index, {
    required String instrumentNumber,
    required double availableAmount,
    int? usability,
  }) {
    final dueAmount = _parse(txtDue.text);
    // Usability 0 = one time full only: suggest full available amount
    final recommended = (usability == 0)
        ? availableAmount
        : (dueAmount > 0 ? math.min(dueAmount, availableAmount) : availableAmount);
    final formatted = recommended.toStringAsFixed(2);

    txtReceived.text = formatted;
    ref.read(receivedTextProvider.notifier).state = formatted;
    ref.read(selectedPaymentIndexProvider.notifier).state = index;
    ref.read(selectedPaymentTypeProvider.notifier).state = {
      ...paymentType,
      "instrumentNumber": instrumentNumber,
      "availableAmount": availableAmount,
      if (usability != null) "creditNoteUsability": usability,
    };
    _recompute();
    setState(() {});
  }

  Future<Map<String, dynamic>?> _fetchCreditNoteByNumber(String number) {
    return ref
        .read(creditNoteRepositoryProvider)
        .findCreditNoteByNumber(number);
  }

  Future<Map<String, dynamic>?> _fetchGiftCardByNumber(String number) {
    return ref.read(giftCardRepositoryProvider).findGiftCardByNumber(number);
  }

  /// Beautiful Credit Note Card Widget
  Widget _buildCreditNoteCard(
    Map<String, dynamic> creditNote,
    VoidCallback onTap,
    bool isSelected,
  ) {
    // Extract credit note number - prioritize creditNoteNo and creditNoteBranchNo
    String? number;
    if (creditNote.containsKey('creditNoteNo')) {
      final noteNo = creditNote['creditNoteNo'];
      final branchNo = creditNote['creditNoteBranchNo'];
      if (branchNo != null && branchNo != 0) {
        number = '$branchNo-$noteNo';
      } else {
        number = noteNo.toString();
      }
    }
    number ??= _extractString(creditNote, [
          'creditNoteNumber',
          'credit_note_number',
          'number',
          'documentNumber',
          'noteNumber',
        ]) ??
        'N/A';
    final available = _extractAvailableAmount(creditNote);
    final date = _extractString(creditNote, [
          'createdOn',
          'created_on',
          'date',
          'issueDate',
        ]) ??
        '';

    return GestureDetector(
      onTap: () {
        // Use a post-frame callback to avoid setState during gesture handling
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onTap();
        });
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 180, maxHeight: 200),
        margin: EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected
                ? [
                    kPrimaryColor,
                    kPrimaryColor,
                  ]
                : [
                    kGreyColor.withValues(alpha: 0.8),
                    kGreyColor.withValues(alpha: 0.9),
                  ],
          ),
          borderRadius: appSurfaceRadius,
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? kPrimaryColor.withValues(alpha: 0.5)
                  : kBlackColor.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color:
                isSelected ? kPrimaryColor : kGreyColor.withValues(alpha: 0.7),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Decorative pattern
              Positioned.fill(
                child: CustomPaint(
                  painter: _CardPatternPainter(
                    color: kWhiteColor.withValues(alpha: 0.05),
                  ),
                ),
              ),
              // Content
              Padding(
                padding: EdgeInsets.all(kPaddingMedium),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          color: kWhiteColor.withValues(alpha: 0.9),
                          size: 32,
                        ),
                        if (isSelected)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: kPaddingSmall,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: kGreenColor,
                              borderRadius: appSurfaceRadius,
                            ),
                            child: const Icon(
                              Icons.check_circle,
                              color: kWhiteColor,
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'CREDIT NOTE',
                      style: TextStyle(
                        color: kWhiteColor.withValues(alpha: 0.7),
                        fontSize: textSmallStyle.fontSize,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Flexible(
                      child: Text(
                        number,
                        style: const TextStyle(
                          color: kWhiteColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Available',
                              style: TextStyle(
                                color: kWhiteColor.withValues(alpha: 0.7),
                                fontSize: textSmallStyle.fontSize,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$${doFormat(available)}',
                              style: const TextStyle(
                                color: kWhiteColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        if (date.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Issued',
                                style: TextStyle(
                                  color: kWhiteColor.withValues(alpha: 0.7),
                                  fontSize: textSmallStyle.fontSize,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                date.length > 10 ? date.substring(0, 10) : date,
                                style: TextStyle(
                                  color: kWhiteColor.withValues(alpha: 0.9),
                                  fontSize: textSmallStyle.fontSize,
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
  }

  /// Beautiful Gift Card Widget
  Widget _buildGiftCardWidget(
    Map<String, dynamic> giftCard,
    VoidCallback onTap,
    bool isSelected,
  ) {
    final number = _extractString(giftCard, [
          'giftCardNumber',
          'gift_card_number',
          'cardNumber',
          'number',
          'code',
        ]) ??
        'N/A';
    final available = _extractAvailableAmount(giftCard);
    final date = _extractString(giftCard, [
          'createdOn',
          'created_on',
          'date',
          'issueDate',
        ]) ??
        '';

    return GestureDetector(
      onTap: () {
        // Use a post-frame callback to avoid setState during gesture handling
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onTap();
        });
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 180, maxHeight: 200),
        margin: EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected
                ? [
                    kOrangeColor,
                    kOrangeColor,
                  ]
                : [
                    kBlueColor,
                    kBlueColor,
                  ],
          ),
          borderRadius: appSurfaceRadius,
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? kOrangeColor.withValues(alpha: 0.5)
                  : kBlueColor.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: isSelected ? kOrangeColor : kBlueColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: appSurfaceRadius,
          child: Stack(
            children: [
              // Decorative pattern
              Positioned.fill(
                child: CustomPaint(
                  painter: _CardPatternPainter(
                    color: kWhiteColor.withValues(alpha: 0.08),
                  ),
                ),
              ),
              // Content
              Padding(
                padding: EdgeInsets.all(kPaddingMedium),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(
                          Icons.card_giftcard,
                          color: kWhiteColor.withValues(alpha: 0.9),
                          size: 32,
                        ),
                        if (isSelected)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: kPaddingSmall,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: kGreenColor,
                              borderRadius: appSurfaceRadius,
                            ),
                            child: const Icon(
                              Icons.check_circle,
                              color: kWhiteColor,
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'GIFT CARD',
                      style: TextStyle(
                        color: kWhiteColor.withValues(alpha: 0.7),
                        fontSize: textSmallStyle.fontSize,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Flexible(
                      child: Text(
                        number,
                        style: const TextStyle(
                          color: kWhiteColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Balance',
                              style: TextStyle(
                                color: kWhiteColor.withValues(alpha: 0.7),
                                fontSize: textSmallStyle.fontSize,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$${doFormat(available)}',
                              style: const TextStyle(
                                color: kWhiteColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        if (date.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Issued',
                                style: TextStyle(
                                  color: kWhiteColor.withValues(alpha: 0.7),
                                  fontSize: textSmallStyle.fontSize,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                date.length > 10 ? date.substring(0, 10) : date,
                                style: TextStyle(
                                  color: kWhiteColor.withValues(alpha: 0.9),
                                  fontSize: textSmallStyle.fontSize,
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
  }

  /// Show dialog with list of credit notes or gift cards
  Future<_InstrumentSelectionResult?> _showInstrumentListDialog({
    required String title,
    required bool isCreditNote,
    required bool showUsability,
    int initialUsability = 0,
  }) async {
    final customerId = widget.customerId;
    if (customerId == null || customerId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No customer selected"),
          backgroundColor: kRedColor,
        ),
      );
      return null;
    }

    return showDialog<_InstrumentSelectionResult>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _InstrumentListDialog(
          title: title,
          isCreditNote: isCreditNote,
          showUsability: showUsability,
          initialUsability: initialUsability,
          customerId: customerId,
          onExtractString: _extractString,
          onExtractAvailableAmount: _extractAvailableAmount,
          buildCreditNoteCard: _buildCreditNoteCard,
          buildGiftCardWidget: _buildGiftCardWidget,
        );
      },
    );
  }

  Future<_InstrumentSelectionResult?> _showInstrumentDialog({
    required String title,
    required String fieldLabel,
    required Future<Map<String, dynamic>?> Function(String) fetcher,
    required String emptyInputError,
    required String notFoundError,
    required String invalidCustomerError,
    required String noBalanceError,
    bool showUsability = false,
    int initialUsability = 0,
    String? initialNumber,
  }) async {
    final controller = TextEditingController(text: initialNumber ?? '');
    int usability = initialUsability;
    Map<String, dynamic>? data;
    double available = 0.0;
    String? errorMessage;
    bool loading = false;

    return showDialog<_InstrumentSelectionResult>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            Widget balanceSection;
            if (loading) {
              balanceSection = Padding(
                padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            } else if (data != null) {
              balanceSection = Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  "Available: ${doFormat(available)}",
                  style: textNormalStyle.copyWith(
                    color: kGreenColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            } else {
              balanceSection = const SizedBox.shrink();
            }

            final usabilityDropdown = showUsability
                ? DropdownButtonFormField<int>(
                    value: usability,
                    items: const [
                      DropdownMenuItem(
                        value: 0,
                        child: Text("One time only (full)"),
                      ),
                      DropdownMenuItem(
                        value: 1,
                        child: Text("One time (partial allowed)"),
                      ),
                      DropdownMenuItem(
                        value: 2,
                        child: Text("Multiple times"),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => usability = value ?? 0),
                    decoration: InputDecoration(
                      labelText: "Credit note usability",
                      border: OutlineInputBorder(
                        borderRadius: appSurfaceRadius,
                      ),
                    ),
                  )
                : const SizedBox.shrink();

            final errorWidget = errorMessage == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      errorMessage!,
                      style: const TextStyle(
                        color: kRedColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );

            return AlertDialog(
              title: Text(
                title,
                style: textNormalStyle.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 320,
                      child: ReusableInput(
                        labelText: fieldLabel,
                        controller: controller,
                        borderRadius: 12,
                        onChanged: (_) {
                          if (errorMessage != null) {
                            setState(() => errorMessage = null);
                          }
                        },
                      ),
                    ),
                    if (showUsability) ...[
                      const SizedBox(height: 12),
                      usabilityDropdown,
                    ],
                    const SizedBox(height: 12),
                    balanceSection,
                    errorWidget,
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: loading
                                ? null
                                : () async {
                                    final entered = controller.text.trim();
                                    if (entered.isEmpty) {
                                      setState(() {
                                        errorMessage = emptyInputError;
                                      });
                                      return;
                                    }
                                    setState(() {
                                      loading = true;
                                      errorMessage = null;
                                    });
                                    try {
                                      final fetched = await fetcher(entered);
                                      if (fetched == null) {
                                        setState(() {
                                          data = null;
                                          available = 0;
                                          errorMessage = notFoundError;
                                          loading = false;
                                        });
                                        return;
                                      }
                                      if (!_instrumentMatchesCustomer(
                                          fetched)) {
                                        setState(() {
                                          data = null;
                                          available = 0;
                                          errorMessage = invalidCustomerError;
                                          loading = false;
                                        });
                                        return;
                                      }
                                      final balance =
                                          _extractAvailableAmount(fetched);
                                      if (balance <= 0) {
                                        setState(() {
                                          data = fetched;
                                          available = balance;
                                          errorMessage = noBalanceError;
                                          loading = false;
                                        });
                                        return;
                                      }
                                      setState(() {
                                        data = fetched;
                                        available = balance;
                                        errorMessage = null;
                                        loading = false;
                                      });
                                    } catch (e) {
                                      setState(() {
                                        data = null;
                                        available = 0;
                                        errorMessage =
                                            "Failed to load information";
                                        loading = false;
                                      });
                                    }
                                  },
                            icon: const Icon(Icons.search),
                            label: const Text("Check balance"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: loading || data == null
                                ? null
                                : () {
                                    Navigator.of(dialogContext).pop(
                                      _InstrumentSelectionResult(
                                        data: data!,
                                        availableAmount: available,
                                        number: controller.text.trim(),
                                        usability:
                                            showUsability ? usability : null,
                                      ),
                                    );
                                  },
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text("Use balance"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPrimaryColor,
                              foregroundColor: kWhiteColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text("Cancel"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Credit note applicability is global (CreditNoteApplicability): 0 = one time full, 1 = one time partial allowed, 2 = multiple times.
  int _creditNoteApplicabilityFromGlobal() {
    final admin = getLocalAdministrationByName(creditNoteApplicabilityKey);
    if (admin == null) return 0;
    final v = admin['administrationValue'] ?? admin['value'] ?? '0';
    final n = int.tryParse(v.toString().trim());
    if (n == null || n < 0 || n > 2) return 0;
    return n;
  }

  Future<bool> _handleCreditNoteSelection(
      Map<String, dynamic> paymentType, int index) async {
    final applicability = _creditNoteApplicabilityFromGlobal();
    final result = await _showInstrumentListDialog(
      title: "Select Credit Note",
      isCreditNote: true,
      showUsability: false,
      initialUsability: applicability,
    );

    if (result == null) {
      return false;
    }

    final creditNoteId = _extractInstrumentId(
      result.data,
      ['creditNoteId', 'credit_note_id', 'id'],
    );

    if (creditNoteId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to determine credit note id"),
          backgroundColor: kRedColor,
        ),
      );
      return false;
    }

    setState(() {
      _selectedCreditNoteData = result.data;
      _selectedCreditNoteNumber = result.number;
      _selectedCreditNoteAvailable = result.availableAmount;
      _selectedCreditNoteUsability = result.usability ?? _creditNoteApplicabilityFromGlobal();
      _resetGiftCardSelection();
    });

    _applyInstrumentSelection(
      paymentType,
      index,
      instrumentNumber: result.number,
      availableAmount: result.availableAmount,
      usability: result.usability,
    );

    return true;
  }

  Future<bool> _handleGiftCardSelection(
      Map<String, dynamic> paymentType, int index) async {
    final result = await _showInstrumentListDialog(
      title: "Select Gift Card",
      isCreditNote: false,
      showUsability: false,
    );

    if (result == null) {
      return false;
    }

    final giftCardId = _extractInstrumentId(
      result.data,
      ['giftCardId', 'gift_card_id', 'id'],
    );

    if (giftCardId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to determine gift card id"),
          backgroundColor: kRedColor,
        ),
      );
      return false;
    }

    setState(() {
      _selectedGiftCardData = result.data;
      _selectedGiftCardNumber = result.number;
      _selectedGiftCardAvailable = result.availableAmount;
      _resetCreditNoteSelection();
    });

    _applyInstrumentSelection(
      paymentType,
      index,
      instrumentNumber: result.number,
      availableAmount: result.availableAmount,
    );

    return true;
  }

  void _recompute() {
    final payments = ref.read(selPaymentTypesProvider);
    final totalPaid = payments.fold<double>(
      0.0,
      (s, e) => s + ((e["amount"] as num?)?.toDouble() ?? 0.0),
    );

    final pending = _parse(ref.read(receivedTextProvider));
    final base = widget.totalOrder;
    final tip = _tipValue(base);
    final disc = _discountValue(base);

    final grandTotal = (base + tip - disc).clamp(0, double.infinity);
    final due = (grandTotal - (totalPaid + pending)).clamp(0, double.infinity);
    final change =
        ((totalPaid + pending) - grandTotal).clamp(0, double.infinity);

    txtTotalPaid.text = Utils.formatPrice(totalPaid);
    txtDue.text = Utils.formatPrice(due.toDouble());
    txtChange.text = Utils.formatPrice(change.toDouble());
  }

  Future<void> _handlePayPressed() async {
    if (_isPaying) return;
    final selected = ref.read(selectedPaymentTypeProvider);
    if (selected == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Locales.string(context, "please_select_payment_type")),
            backgroundColor: kRedColor,
          ),
        );
      }
      return;
    }

    final amount = _parse(ref.read(receivedTextProvider));
    if (amount <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Locales.string(context, "please_enter_received_amount")),
            backgroundColor: kRedColor,
          ),
        );
      }
      return;
    }

    // Check if this is a CredibanCo payment
    final isCredibanCoPayment = _isCredibanCoPayment(selected);

    if (mounted) setState(() => _isPaying = true);
    ref.read(paymentPanelProcessingProvider.notifier).state = true;
    try {
      if (isCredibanCoPayment) {
        await _handleCredibanCoPayment(selected, amount);
      } else {
        await _handleRegularPayment(selected, amount);
      }
    } finally {
      if (mounted) setState(() => _isPaying = false);
      ref.read(paymentPanelProcessingProvider.notifier).state = false;
    }
  }

  /// Check if the selected payment type is CredibanCo
  bool _isCredibanCoPayment(Map<String, dynamic> paymentType) {
    return paymentType['is_credibanco'] == true;
  }

  /// Handle CredibanCo payment processing
  Future<void> _handleCredibanCoPayment(
      Map<String, dynamic> selected, double amount) async {
    try {
      // Show loading indicator
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      // Calculate tax, tip, and IAC
      final base = widget.totalOrder;
      final tip = _tipValue(base);
      final tax = 0.0; // You may need to calculate actual tax
      final iac = 0.0; // You may need to calculate actual IAC

      // Process CredibanCo payment
      final result = await CredibanCoPaymentService.processCardSale(
        amount: CredibanCoPaymentService.formatAmount(amount),
        tax: CredibanCoPaymentService.formatAmount(tax),
        tip: CredibanCoPaymentService.formatAmount(tip),
        iac: CredibanCoPaymentService.formatAmount(iac),
      );

      // Hide loading indicator
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (result['success'] == true) {
        // Payment successful
        final paymentData =
            CredibanCoPaymentService.parsePaymentResponse(result);

        // Add to local payment list
        ref.read(selPaymentTypesProvider.notifier).add(
              paymentType: selected,
              amount: amount,
            );
        ref.read(receivedTextProvider.notifier).state = "";
        txtReceived.text = "";
        _recompute();

        // Call onPayAdded callback
        widget.onPayAdded?.call({
          "name": selected["name"],
          "paymentType": selected["paymentType"],
          "amount": amount,
          "credibanco_data": paymentData, // Include CredibanCo specific data
        });

        // Show success message
        if (mounted) {
          showSuccess(
            "CredibanCo payment successful: ${paymentData['authorizationCode'] ?? 'N/A'}",
            context,
          );
        }

        // Check if fully paid and show summary
        _checkAndShowSummary();
      } else {
        // Payment failed
        final errorMessage = result['message'] ?? 'CredibanCo payment failed';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      // Hide loading indicator
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("CredibanCo payment error: ${e.toString()}"),
            backgroundColor: kRedColor,
          ),
        );
      }
    }
  }

  /// Handle regular payment processing (existing logic)
  Future<void> _handleRegularPayment(
      Map<String, dynamic> selected, double amount) async {
    Map apiResult = {};

    // Check POSShowSummaryForm administration
    final posShowSummaryForm =
        getLocalAdministrationByName(posShowSummaryFormKey);
    final shouldShowSummary = posShowSummaryForm != null &&
        posShowSummaryForm["administrationValue"] == "true";

    // Will this payment fully settle the order? (current payment is added only
    // after the API call succeeds, so the provider holds the prior payments.)
    final alreadyPaid = ref.read(selPaymentTypesProvider).fold<double>(
        0.0, (s, e) => s + ((e["amount"] as num?)?.toDouble() ?? 0.0));
    final base = widget.totalOrder;
    final grandTotal =
        (base + _tipValue(base) - _discountValue(base)).clamp(0, double.infinity);
    final willBeFullyPaid = (alreadyPaid + amount) >= (grandTotal - 0.01);

    // When the summary screen is disabled, close the order immediately
    // (finishOrderAtOnce: true) only on the payment that settles it, so partial
    // payments keep the order open. When the summary screen is enabled, always
    // keep the order open; it is closed later by the explicit FinishOrder call.
    final finishOrderAtOnce = !shouldShowSummary && willBeFullyPaid;

    try {
      final paymentTypeValue = (selected["paymentType"] as num?)?.toInt();
      const double tolerance = 0.01;

      if (paymentTypeValue == 10) {
        if (_selectedCreditNoteData == null ||
            _selectedCreditNoteNumber == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Please validate the credit note before paying."),
              backgroundColor: kRedColor,
            ),
          );
          return;
        }

        if (amount - _selectedCreditNoteAvailable > tolerance) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  "Amount exceeds available credit note balance (${doFormat(_selectedCreditNoteAvailable)})"),
              backgroundColor: kRedColor,
            ),
          );
          return;
        }
        // Applicability 0 = one time full only: amount must equal available (no partial)
        if (_selectedCreditNoteUsability == 0 &&
            (amount - _selectedCreditNoteAvailable).abs() > tolerance) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  "This credit note must be used for the full amount (${doFormat(_selectedCreditNoteAvailable)}) only."),
              backgroundColor: kRedColor,
            ),
          );
          return;
        }

        final creditNoteId = _extractInstrumentId(
          _selectedCreditNoteData!,
          ['creditNoteId', 'credit_note_id', 'id'],
        );

        if (creditNoteId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Unable to determine credit note id."),
              backgroundColor: kRedColor,
            ),
          );
          return;
        }

        apiResult = await addPaymentTypeCreditNote(
          orderId,
          selected["paymentTypeId"],
          cashTrayId,
          amount,
          "Credit note ${_selectedCreditNoteNumber ?? ''}".trim(),
          creditNoteId,
          "CreditNote",
          _selectedCreditNoteUsability,
          finishOrderAtOnce: finishOrderAtOnce,
        );
      } else if (paymentTypeValue == 15) {
        if (_selectedGiftCardData == null || _selectedGiftCardNumber == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Please validate the gift card before paying."),
              backgroundColor: kRedColor,
            ),
          );
          return;
        }

        if (amount - _selectedGiftCardAvailable > tolerance) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  "Amount exceeds available gift card balance (${doFormat(_selectedGiftCardAvailable)})"),
              backgroundColor: kRedColor,
            ),
          );
          return;
        }

        final giftCardId = _extractInstrumentId(
          _selectedGiftCardData!,
          ['giftCardId', 'gift_card_id', 'id'],
        );

        if (giftCardId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Unable to determine gift card id."),
              backgroundColor: kRedColor,
            ),
          );
          return;
        }

        apiResult = await addPaymentTypeGiftCard(
          orderId,
          selected["paymentTypeId"],
          cashTrayId,
          amount,
          "Gift card ${_selectedGiftCardNumber ?? ''}".trim(),
          giftCardId,
          null,
          0,
          finishOrderAtOnce: finishOrderAtOnce,
        );
      } else {
        final idx = ref.read(selectedPaymentIndexProvider);
        if (idx == 1) {
          apiResult = await addPaymentTypeCash(
              orderId, selected["paymentTypeId"], cashTrayId, amount,
              finishOrderAtOnce: finishOrderAtOnce);
        } else if (idx == 0) {
          apiResult = await addPaymentTypeCreditCard(
              orderId,
              selected["paymentTypeId"],
              cashTrayId,
              amount,
              txtCardReceiptNo.text,
              txtCardAutoNo.text,
              selectedCardType,
              txtCardNo.text,
              selectedCardAccountType,
              finishOrderAtOnce: finishOrderAtOnce);
        } else if (idx == 2) {
          apiResult = await addPaymentTypeOnCustomerAccount(
              orderId,
              selected["paymentTypeId"],
              cashTrayId,
              amount,
              "payment from customer account",
              finishOrderAtOnce: finishOrderAtOnce);
        }
      }
    } catch (e) {
      apiResult = {"isSuccessful": false, "message": e.toString()};
    }

    final bool ok = (apiResult["isSuccessful"] == true);
    if (!ok) {
      final msg = (apiResult["message"]?.toString() ?? "Payment failed");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: kRedColor,
          ),
        );
      }
      return;
    }

    ref.read(selPaymentTypesProvider.notifier).add(
          paymentType: selected,
          amount: amount,
        );
    ref.read(receivedTextProvider.notifier).state = "";
    txtReceived.text = "";
    _recompute();

    // Confirm the payment was recorded — previously this path was silent for
    // regular payments, so partial payments gave the user no success feedback.
    if (mounted) {
      final remainingDue = _parse(txtDue.text);
      final change = _parse(txtChange.text);
      final paidMsg = "Payment of \$${doFormat(amount)} received";
      final statusMsg = remainingDue <= 0.01
          ? (change > 0.01
              ? " · Order fully paid (change \$${doFormat(change)})"
              : " · Order fully paid")
          : " · \$${doFormat(remainingDue)} due";
      showSuccess(paidMsg + statusMsg, context);
    }

    widget.onPayAdded?.call({
      "name": selected["name"],
      "paymentType": selected["paymentType"],
      "amount": amount,
      if (selected["paymentType"] == 10) ...{
        "creditNoteNumber": _selectedCreditNoteNumber,
        "creditNoteId": _extractInstrumentId(
            _selectedCreditNoteData ?? {}, ['creditNoteId', 'id']),
        "creditNoteUsability": _selectedCreditNoteUsability,
      },
      if (selected["paymentType"] == 15) ...{
        "giftCardNumber": _selectedGiftCardNumber,
        "giftCardId": _extractInstrumentId(
            _selectedGiftCardData ?? {}, ['giftCardId', 'id']),
      },
    });

    if (selected["paymentType"] == 10) {
      _resetCreditNoteSelection();
    } else if (selected["paymentType"] == 15) {
      _resetGiftCardSelection();
    }

    // Check if fully paid and show summary
    _checkAndShowSummary();
  }

  /// Check if fully paid and show summary
  void _checkAndShowSummary() async {
    final payments = ref.read(selPaymentTypesProvider);
    final totalPaid = payments.fold<double>(
        0.0, (s, e) => s + ((e["amount"] as num?)?.toDouble() ?? 0.0));
    final base = widget.totalOrder;
    final tip = _tipValue(base);
    final disc = _discountValue(base);
    final grandTotal = (base + tip - disc).clamp(0, double.infinity);

    if (totalPaid >= grandTotal) {
      // Check POSShowSummaryForm administration
      final posShowSummaryForm =
          getLocalAdministrationByName(posShowSummaryFormKey);
      final shouldShowSummary = posShowSummaryForm != null &&
          posShowSummaryForm["administrationValue"] == "true";

      if (shouldShowSummary) {
        // Show existing payment summary form with finish order functionality
        final validOrderId = orderId ?? nullId;
        if (validOrderId == nullId) {
          showError("Invalid order ID", context);
          return;
        }

        // Get the payment type ID for finishOrder
        final selectedPayment = ref.read(selectedPaymentTypeProvider);
        final paymentTypeId = selectedPayment?['paymentTypeId'] ?? nullId;

        // Show the existing summary dialog but with modified onOkPressed to call finishOrder
        _showSummaryWithFinishOrder(
          validOrderId: validOrderId,
          paymentTypeId: paymentTypeId,
          payments: payments,
          totalPaid: totalPaid,
        );
      } else {
        // POSShowSummaryForm = false: the order was already closed by the
        // backend via finishOrderAtOnce: true (set in _handleRegularPayment),
        // so there is NO separate FinishOrder call here and NO summary screen.
        // We simply print the receipt and settle the order.
        final validOrderId = orderId ?? nullId;
        if (validOrderId == nullId) {
          showError("Invalid order ID for printing receipt", context);
          return;
        }

        try {
          var pdfResult = await printReceipt(validOrderId);
          if (pdfResult != null && pdfResult.toString().isNotEmpty) {
            await printInvoiceReceipt(pdfResult, context);
          } else {
            showError("Failed to generate receipt data", context);
          }
        } catch (e) {
          showError("Error printing receipt: ${e.toString()}", context);
          print("Print receipt error: $e");
        }

        // Settle the order (reset cart). Printing already handled above.
        final change = _parse(txtChange.text);
        await widget.onFinalize?.call(
          payments: payments,
          totalOrder: widget.totalOrder,
          totalPaid: totalPaid,
          change: change,
        );
      }
    }
  }

  void _handleExactPressed() {
    // Compute the outstanding due directly from the numeric values instead of
    // re-parsing txtDue.text. txtDue is formatted with the device locale via
    // Utils.formatPrice (NumberFormat.currency), so in locales whose grouping
    // / decimal separators are not the en-US comma+dot, _parse fails and the
    // Exact button would silently set Received to 0.
    final payments = ref.read(selPaymentTypesProvider);
    final totalPaid = payments.fold<double>(
        0.0, (s, e) => s + ((e["amount"] as num?)?.toDouble() ?? 0.0));
    final base = widget.totalOrder;
    final grandTotal =
        (base + _tipValue(base) - _discountValue(base)).clamp(0, double.infinity);
    final due = (grandTotal - totalPaid).clamp(0, double.infinity).toDouble();
    final formatted = due.toStringAsFixed(2);
    txtReceived.text = formatted;
    ref.read(receivedTextProvider.notifier).state = formatted;
    _recompute();
    if (mounted) setState(() {});
  }

  /// Clear the pending received amount back to empty.
  void _handleClearPressed() {
    txtReceived.clear();
    ref.read(receivedTextProvider.notifier).state = "";
    _recompute();
    if (mounted) setState(() {});
  }

  /// Check if CredibanCo is available on this device
  Future<void> _checkCredibanCoAvailability() async {
    if (_isCheckingCredibanCo) return;
    setState(() {
      _isCheckingCredibanCo = true;
    });

    try {
      final isAvailable = await DeviceDetectionService.isCredibancoSupported();
      if (mounted) {
        setState(() {
          _isCredibanCoAvailable = isAvailable;
          _isCheckingCredibanCo = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCredibanCoAvailable = false;
          _isCheckingCredibanCo = false;
        });
      }
    }
  }

  /// Handle CredibanCo payment button press
  Future<void> _handleCredibanCoPaymentButton() async {
    final amount = _parse(ref.read(receivedTextProvider));
    if (amount <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Locales.string(context, "please_enter_received_amount")),
            backgroundColor: kRedColor,
          ),
        );
      }
      return;
    }

    // Create a mock payment type for CredibanCo
    final credibanCoPaymentType = {
      "name": "CredibanCo",
      "paymentType": 3,
      "is_credibanco": true,
    };

    await _handleCredibanCoPayment(credibanCoPaymentType, amount);
  }

  /// Show CredibanCo option dialog when credit card is selected
  void _showCredibanCoOptionDialog(
      Map<String, dynamic> originalItem, int originalIndex) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Payment Method"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Choose your payment method:"),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Use regular credit card processing
                        ref.read(selectedPaymentIndexProvider.notifier).state =
                            originalIndex;
                        ref.read(selectedPaymentTypeProvider.notifier).state =
                            originalItem;
                        txtReceived.clear();
                        ref.read(receivedTextProvider.notifier).state = "";
                        _recompute();
                      },
                      icon: const Icon(Icons.credit_card),
                      label: const Text("Regular\nCredit Card"),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: kPaddingMedium),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Use CredibanCo processing
                        final credibanCoItem = {
                          ...originalItem,
                          "name": "CredibanCo",
                          "is_credibanco": true,
                        };
                        ref.read(selectedPaymentTypeProvider.notifier).state =
                            credibanCoItem;
                        txtReceived.clear();
                        ref.read(receivedTextProvider.notifier).state = "";
                        _recompute();
                      },
                      icon: const Icon(Icons.payment, color: kBlueColor),
                      label: const Text("CredibanCo\nPayment"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kBlueColor.withValues(alpha: 0.1),
                        foregroundColor: kBlueColor,
                        padding: EdgeInsets.symmetric(vertical: kPaddingMedium),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
          ],
        );
      },
    );
  }

  /// Prints the receipt for [validOrderId] using the currently selected
  /// printer (the summary dialog persists that selection to PrinterStore).
  Future<void> _printReceiptFor(String validOrderId) async {
    try {
      var pdfResult = await printReceipt(validOrderId);
      if (pdfResult != null && pdfResult.toString().isNotEmpty) {
        await printInvoiceReceipt(pdfResult, context);
      } else if (mounted) {
        showError("Failed to generate receipt data", context);
      }
    } catch (e) {
      if (mounted) {
        showError("Error printing receipt: ${e.toString()}", context);
      }
      print("Print receipt error: $e");
    }
  }

  /// Fetches the receipt PDF and emails it to [email]. Returns true on success.
  Future<bool> _sendReceiptEmail(String validOrderId, String email) async {
    try {
      final pdfResult = await printReceipt(validOrderId);
      final base64 = extractBase64FromPrintResult(pdfResult);
      return await EmailService().sendReceiptEmail(
        to: email,
        orderId: validOrderId,
        orderNo: orderNo ?? validOrderId,
        pdfBase64: base64,
      );
    } catch (e) {
      print("Send receipt email error: $e");
      return false;
    }
  }

  // Show summary with finish order functionality when POSShowSummaryForm is true
  void _showSummaryWithFinishOrder({
    required String validOrderId,
    required String paymentTypeId,
    required List<Map<String, dynamic>> payments,
    required double totalPaid,
  }) async {
    final change = _parse(txtChange.text);

    showPaymentSummaryDialog(
      context: context,
      totalOrder: widget.totalOrder,
      totalPaid: totalPaid,
      change: change,
      payments: payments
          .map((p) => {
                'payments_type_name': p['name'] ?? 'Payment',
                'amount': (p['amount'] ?? 0.0).toDouble(),
              })
          .toList(),
      // Task 1: printer dropdown (defaults to saved printer, includes No Print).
      showPrinterSelector: true,
      // Task 2: email receipt button.
      showEmailButton: true,
      customerEmail: widget.customerEmail,
      onSendEmail: (email) => _sendReceiptEmail(validOrderId, email),
      onPrintPressed: () async {
        // Manual Print button (POSShowSummaryForm = true). Print to the
        // selected printer; keep the dialog open so the user can still finish.
        await _printReceiptFor(validOrderId);
      },
      onOkPressed: () => Navigator.of(context)
          .maybePop(), // Not used when onFinishOrder is provided
      onFinishOrder: (shouldPrint) async {
        Navigator.of(context).maybePop(); // Close the dialog first

        try {
          // POSShowSummaryForm = true: the order stayed open (finishOrderAtOnce:
          // false), so closing it requires this explicit FinishOrder call.
          final finishResult =
              await finishOrder(validOrderId, paymentTypeId, cashTrayId);
          if (finishResult["isSuccessful"] == true) {
            // Only print when a printer is selected (not "No Print").
            if (shouldPrint) {
              await _printReceiptFor(validOrderId);
            }
            // Call onFinalize callback and await so settlement completes before returning
            await widget.onFinalize?.call(
              payments: payments,
              totalOrder: widget.totalOrder,
              totalPaid: totalPaid,
              change: change,
            );
          } else {
            showError(
                finishResult["message"] ?? "Failed to finish order", context);
          }
        } catch (e) {
          showError("Error finishing order: ${e.toString()}", context);
        }
      },
      onCancel: () => Navigator.of(context).maybePop(), // Go back to payments
    );
  }

  // ---------- Responsive helpers ----------
  int _calcCrossCount(double w) {
    if (w < 360) return 2;
    if (w < 520) return 3;
    if (w < 760) return 4;
    if (w < 1024) return 5;
    return 6;
  }

  double _fieldWidth(double totalWidth,
      {required bool narrow, double min = 150, double grow = 0}) {
    if (!narrow) return min + grow;
    // On narrow screens, make inputs half-width (two per row)
    final half = (totalWidth - 32) / 2; // minus padding/gaps
    return half.clamp(130, 420);
  }

  SizedBox _gap({required bool narrow}) =>
      SizedBox(width: narrow ? 12 : 20, height: narrow ? 12 : 20);

  /// Opens a futuristic quick-amounts dialog (used on narrow/small screens to avoid overflow).
  void _showQuickAmountsDialog(BuildContext context) {
    final list = widget.posCurrencyTypes;
    if (list.isEmpty) return;
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: kBlackColor.withValues(alpha: 0.54),
      builder: (ctx) => _QuickAmountsDialog(
        currencyTypes: list,
        onAmountSelected: (value) {
          final prev = double.tryParse(txtReceived.text) ?? 0.0;
          final total = prev + value;
          txtReceived.text = total.toStringAsFixed(2);
          _recompute();
          if (ctx.mounted) Navigator.of(ctx).pop();
        },
        onClose: () {
          if (ctx.mounted) Navigator.of(ctx).pop();
        },
      ),
    );
  }

  /// Premium read-only summary tile (label + live value) for the totals row.
  /// [onlyWhenNonZero] keeps the accent neutral until the value is non-zero
  /// (so "Due"/"Change" only light up when they actually matter).
  Widget _summaryStat({
    required String label,
    required TextEditingController controller,
    required double width,
    bool currency = true,
    Color? accent,
    bool emphasize = false,
    bool onlyWhenNonZero = false,
  }) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (_, v, __) {
        final raw = v.text.trim();
        final val = double.tryParse(raw.replaceAll(',', '')) ?? 0.0;
        final active = !onlyWhenNonZero || val != 0;
        final c = accent ?? kPrimaryColor;
        final tinted = active && (emphasize || accent != null);
        final display = (currency ? "\$ " : "") + (raw.isEmpty ? "0.00" : raw);
        return Container(
          width: width,
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: tinted
                ? c.withValues(alpha: 0.06)
                : kBlackColor.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: tinted
                  ? c.withValues(alpha: 0.30)
                  : kBlackColor.withValues(alpha: 0.12),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LocaleText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: kTextColor.withValues(alpha: 0.55),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                display,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: emphasize ? 18 : 15,
                  fontWeight: emphasize ? FontWeight.w800 : FontWeight.w700,
                  color: tinted ? c : kTextColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedPayment = ref.watch(selectedPaymentTypeProvider);
    final selPayments = ref.watch(selPaymentTypesProvider);
    ref.listen<PaymentPanelActionRequest?>(
      paymentPanelActionRequestProvider,
      (previous, next) {
        if (!mounted || next == null || previous?.id == next.id) return;
        switch (next.action) {
          case PaymentPanelAction.exactAmount:
            _handleExactPressed();
            break;
          case PaymentPanelAction.clear:
            _handleClearPressed();
            break;
          case PaymentPanelAction.pay:
            _handlePayPressed();
            break;
        }
      },
    );
    return Material(
      elevation: 10,
      child: Padding(
        padding: EdgeInsets.all(kPaddingSmall),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            final narrow = w < 900; // switches to column
            final veryNarrow = w < 600; // tighter heights
            final short = h < 540; // compact keypad
            final paymentsListHeight =
                narrow ? (veryNarrow ? 90.0 : 110.0) : 150.0;
            // Fits PaymentTypeCard; mobile + order-using-cart uses square cards.
            var typesHeight = narrow ? (veryNarrow ? 110.0 : 120.0) : 140.0;
            final squareMobilePaymentCards = isMobileView &&
                getLocalAdministrationByName(orderUsingCartKey)?[
                        "administrationValue"] ==
                    "true";
            if (squareMobilePaymentCards) {
              typesHeight = math.max(typesHeight, 92.w + 12);
            }

            // ---------- Left: Payments list ----------
            Widget paymentsListSection = selPayments.isEmpty
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        LocaleText("Payments List",
                            style: textNormalStyle.copyWith(
                                fontSize: veryNarrow ? 12 : null))
                      ]),
                      sizedBox5,
                      ConstrainedBox(
                        constraints:
                            BoxConstraints(maxHeight: paymentsListHeight),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: selPayments.length,
                          itemBuilder: (context, index) {
                            final item = selPayments[index];
                            return Container(
                              margin: EdgeInsets.only(bottom: 5),
                              child: ChipTheme(
                                data: ChipThemeData(
                                  side: BorderSide.none,
                                  backgroundColor:
                                      kPrimaryColor.withValues(alpha: 0.12),
                                ),
                                child: Chip(
                                  label: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item["name"]?.toString() ?? "",
                                          overflow: TextOverflow.ellipsis,
                                          style: textNormalBlackStyle.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: kTextColor,
                                            fontSize: textSmallStyle.fontSize,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        Utils.formatPrice((item["amount"] as num).toDouble()),
                                        style: TextStyle(
                                            color: kPrimaryColor, fontSize: textSmallStyle.fontSize),
                                      ),
                                    ],
                                  ),
                                  onDeleted: () async {
                                    await showCupertinoModalPopup(
                                      context: context,
                                      builder: (_) => CupertinoActionSheet(
                                        title: const Text("Delete payment?"),
                                        actions: [
                                          CupertinoActionSheetAction(
                                            onPressed: () {
                                              ref
                                                  .read(selPaymentTypesProvider
                                                      .notifier)
                                                  .removeAt(index);
                                              Navigator.pop(context);
                                              _recompute();
                                            },
                                            isDestructiveAction: true,
                                            child: const Text("Delete"),
                                          ),
                                        ],
                                        cancelButton:
                                            CupertinoActionSheetAction(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text("Cancel"),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );

            // ---------- Right: Payment types + selection ----------
            Widget paymentTypesSection = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  LocaleText("Payment Types",
                      style: textNormalStyle.copyWith(
                          fontSize: veryNarrow ? 12 : null))
                ]),
                SizedBox(
                  height: typesHeight,
                  child: Row(
                    children: [
                      // Left scroll button
                      Container(
                        width: 40,
                        height: typesHeight,
                        decoration: BoxDecoration(
                          color: kPrimaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.only(
                            topLeft: appSurfaceRadius.topLeft,
                            bottomLeft: appSurfaceRadius.topLeft,
                          ),
                          border: Border.all(
                            color: kPrimaryColor.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Material(
                          color: kTransparentColor,
                          child: InkWell(
                            onTap: () {
                              _paymentTypesScroll.animateTo(
                                _paymentTypesScroll.offset - 200,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            borderRadius: BorderRadius.only(
                              topLeft: appSurfaceRadius.topLeft,
                              bottomLeft: appSurfaceRadius.topLeft,
                            ),
                            child: Icon(
                              Icons.chevron_left,
                              color: kPrimaryColor,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                      // Payment types list
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.symmetric(
                              horizontal: BorderSide(
                                color: kPrimaryColor.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                          ),
                          child: ListView.separated(
                            controller: _paymentTypesScroll,
                            padding: EdgeInsets.symmetric(
                                vertical: 6, horizontal: 2),
                            scrollDirection: Axis.horizontal,
                            itemCount: widget.posPaymentTypes.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final item = widget.posPaymentTypes[index];
                              final isSelected =
                                  ref.watch(selectedPaymentIndexProvider) ==
                                      index;
                              return PaymentTypeCard(
                                name: item["name"] ?? "",
                                img: item["photo"],
                                selected: isSelected,
                                onPressed: () async {
                                  final paymentTypeValue =
                                      (item["paymentType"] as num?)?.toInt();

                                  if (paymentTypeValue == 10) {
                                    final success =
                                        await _handleCreditNoteSelection(
                                            Map<String, dynamic>.from(item),
                                            index);
                                    if (!success) {
                                      return;
                                    }
                                    return;
                                  }

                                  if (paymentTypeValue == 15) {
                                    final success =
                                        await _handleGiftCardSelection(
                                            Map<String, dynamic>.from(item),
                                            index);
                                    if (!success) {
                                      return;
                                    }
                                    return;
                                  }

                                  _resetCreditNoteSelection();
                                  _resetGiftCardSelection();

                                  final requiresCardDetails =
                                      (paymentTypeValue == 1);

                                  // Check if this is a credit card payment and CredibanCo is available
                                  final isCreditCard = requiresCardDetails;
                                  if (isCreditCard && _isCredibanCoAvailable) {
                                    // Show CredibanCo option dialog
                                    _showCredibanCoOptionDialog(item, index);
                                  } else if (requiresCardDetails) {
                                    showCreditCardDetails(
                                        onOkTap: () {
                                          ref
                                              .read(selectedPaymentIndexProvider
                                                  .notifier)
                                              .state = index;
                                          ref
                                              .read(selectedPaymentTypeProvider
                                                  .notifier)
                                              .state = item;
                                          setState(() {
                                            txtReceived.clear();
                                          });
                                          Navigator.pop(context);
                                          // Only select payment type (credit card); do not open production payment panel for now
                                          // ref
                                          //     .read(
                                          //         showProductionPaymentProvider
                                          //             .notifier)
                                          //     .state = true;
                                        },
                                        txtCardReceiptNo: txtCardReceiptNo,
                                        txtCardAutoNo: txtCardAutoNo,
                                        txtCardNo: txtCardNo,
                                        context: context,
                                        onCardTypeChanged:
                                            (value, selectedCardType) {
                                          selectedCardType = value!;
                                          selectedCardAccountType =
                                              selectedCardType.name;
                                        });
                                  } else {
                                    ref
                                        .read(selectedPaymentIndexProvider
                                            .notifier)
                                        .state = index;
                                    ref
                                        .read(selectedPaymentTypeProvider
                                            .notifier)
                                        .state = item;
                                    txtReceived.clear();
                                    ref
                                        .read(receivedTextProvider.notifier)
                                        .state = "";
                                    _recompute();
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      // Right scroll button
                      Container(
                        width: 40,
                        height: typesHeight,
                        decoration: BoxDecoration(
                          color: kPrimaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.only(
                            topRight: appSurfaceRadius.topLeft,
                            bottomRight: appSurfaceRadius.topLeft,
                          ),
                          border: Border.all(
                            color: kPrimaryColor.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Material(
                          color: kTransparentColor,
                          child: InkWell(
                            onTap: () {
                              _paymentTypesScroll.animateTo(
                                _paymentTypesScroll.offset + 200,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            borderRadius: BorderRadius.only(
                              topRight: appSurfaceRadius.topLeft,
                              bottomRight: appSurfaceRadius.topLeft,
                            ),
                            child: Icon(
                              Icons.chevron_right,
                              color: kPrimaryColor,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (selectedPayment != null)
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: kPrimaryColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: kPrimaryColor.withValues(alpha: 0.20)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_rounded,
                                size: 15, color: kPrimaryColor),
                            const SizedBox(width: 6),
                            Text(
                              selectedPayment["name"]?.toString() ?? "",
                              style: textSmallStyle.copyWith(
                                  color: kPrimaryColor,
                                  fontWeight: FontWeight.w700),
                            ),
                            if ((selectedPayment["instrumentNumber"] ?? "")
                                .toString()
                                .isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Text(
                                "#${selectedPayment["instrumentNumber"]}",
                                style: textSmallStyle.copyWith(
                                  color: kPrimaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            const SizedBox(width: 8),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color: kPrimaryColor.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              txtReceived.text.isEmpty ? "0" : txtReceived.text,
                              style: textSmallStyle.copyWith(
                                  color: kPrimaryColor,
                                  fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 8),
                      if (((selectedPayment["paymentType"] as num?)?.toInt() ??
                              -1) ==
                          1)
                        TextButton.icon(
                          onPressed: _handleCredibanCoPaymentButton,
                          icon: const Icon(Icons.payment, color: kBlueColor),
                          label: const Text("CredibanCo",
                              style: TextStyle(color: kBlueColor)),
                          style: TextButton.styleFrom(
                            backgroundColor: kBlueColor.withValues(alpha: 0.1),
                            padding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: kPaddingSmall),
                          ),
                        ),
                    ],
                  ),
              ],
            );

            // ---------- Top composition (always row layout) ----------
            Widget top = Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (selPayments.isNotEmpty)
                  Expanded(flex: 1, child: paymentsListSection),
                if (selPayments.isNotEmpty) _gap(narrow: narrow),
                Expanded(flex: 3, child: paymentTypesSection),
              ],
            );

            // ---------- Totals row ----------
            // One shared width so the tiles read as a single aligned group:
            // they fill the row evenly on wide screens and go two-per-line
            // (half width) on narrow ones.
            final int summaryTileCount = 5 +
                (widget.showSalesWithTips ? 1 : 0) +
                (widget.showManualDiscount ? 1 : 0);
            final double summaryTileW = narrow
                ? _fieldWidth(w, narrow: narrow, min: 160)
                : ((w - (summaryTileCount - 1) * 10 - 2) / summaryTileCount)
                    .clamp(140, double.infinity)
                    .toDouble();

            final showCurrencyGrid = (widget.posCurrencyTypes.isNotEmpty &&
                selectedPayment != null &&
                (selectedPayment["paymentType"] == 0));
            final showCurrencyToggle = showCurrencyGrid && narrow;

            Widget totals = Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _summaryStat(
                  label: "Total Order",
                  controller: txtTotalOrder,
                  width: summaryTileW,
                  emphasize: true,
                  accent: kPrimaryColor,
                ),
                _summaryStat(
                  label: "Received",
                  controller: txtReceived,
                  width: summaryTileW,
                  accent: kPrimaryColor,
                ),
                _summaryStat(
                  label: "Due",
                  controller: txtDue,
                  width: summaryTileW,
                  accent: kRedColor,
                  onlyWhenNonZero: true,
                ),
                _summaryStat(
                  label: "Change",
                  controller: txtChange,
                  width: summaryTileW,
                  emphasize: true,
                  accent: kPayGreenColor,
                  onlyWhenNonZero: true,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _summaryStat(
                      label: "Total Paid",
                      controller: txtTotalPaid,
                      width: summaryTileW,
                    ),
                    if (showCurrencyToggle) ...[
                      const SizedBox(width: 6),
                      SizedBox(
                        height: 44,
                        child: Material(
                          color: kTransparentColor,
                          child: InkWell(
                            onTap: () => _showQuickAmountsDialog(context),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: kPaddingSmall, vertical: 0),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: kPrimaryColor.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: kPrimaryColor.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_circle_outline,
                                    color: kWhiteColor,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  LocaleText(
                                    "quick_amounts",
                                    style: textSmallStyle.copyWith(
                                      color: kWhiteColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: textSmallStyle.fontSize,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (widget.showSalesWithTips)
                  SizedBox(
                    width: summaryTileW,
                    height: 64,
                    child: TextFormField(
                      controller: txtTip,
                      onChanged: (_) => _recompute(),
                      style: TextStyle(fontSize: 12, color: kGreyColor.withValues(alpha: 0.7)),
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, top: 0),
                        enabledBorder: outlineInputBorder.copyWith(
                            borderRadius: appSurfaceRadius),
                        disabledBorder: outlineInputBorder.copyWith(
                            borderRadius: appSurfaceRadius),
                        focusedBorder: outlineInputBorder.copyWith(
                            borderSide: const BorderSide(color: kPrimaryColor),
                            borderRadius: appSurfaceRadius),
                        border: OutlineInputBorder(
                            borderSide: const BorderSide(color: kGreyColor),
                            borderRadius: appSurfaceRadius),
                        label: LocaleText("Tip",
                            style: TextStyle(color: kTextColor)),
                        suffixIcon: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            final cur = ref.read(tipIsPercentageProvider);
                            ref.read(tipIsPercentageProvider.notifier).state =
                                !cur;
                            _recompute();
                          },
                          icon: Icon(
                              ref.watch(tipIsPercentageProvider)
                                  ? Icons.percent
                                  : Icons.numbers,
                              color: kPrimaryColor,
                              size: 15),
                        ),
                      ),
                    ),
                  ),
                if (widget.showManualDiscount)
                  SizedBox(
                    width: summaryTileW,
                    height: 64,
                    child: TextFormField(
                      controller: txtDiscount,
                      onChanged: (_) => _recompute(),
                      style: TextStyle(fontSize: 12, color: kGreyColor.withValues(alpha: 0.7)),
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(left: 10, top: 0),
                        enabledBorder: outlineInputBorder.copyWith(
                            borderRadius: appSurfaceRadius),
                        disabledBorder: outlineInputBorder.copyWith(
                            borderRadius: appSurfaceRadius),
                        focusedBorder: outlineInputBorder.copyWith(
                            borderSide: const BorderSide(color: kPrimaryColor),
                            borderRadius: appSurfaceRadius),
                        border: OutlineInputBorder(
                            borderSide: const BorderSide(color: kGreyColor),
                            borderRadius: appSurfaceRadius),
                        label: LocaleText("Discount",
                            style: TextStyle(color: kTextColor)),
                        suffixIcon: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            final cur = ref.read(discountIsPercentageProvider);
                            ref
                                .read(discountIsPercentageProvider.notifier)
                                .state = !cur;
                            _recompute();
                          },
                          icon: Icon(
                              ref.watch(discountIsPercentageProvider)
                                  ? Icons.percent
                                  : Icons.numbers,
                              color: kPrimaryColor,
                              size: 15),
                        ),
                      ),
                    ),
                  ),
              ],
            );

            // ---------- Bottom: keypad + currency grid (responsive) ----------
            // Reuse the same keypad as the create-order flow for consistency.
            Widget keypad = (selectedPayment != null)
                ? NumberKeyboardWithButton(
                    textEditingController: txtReceived,
                    onChanged: _recompute,
                    margin: 0,
                    fontSize: short ? 20 : 24,
                  )
                : const SizedBox.shrink();

            Widget currencyGrid = showCurrencyGrid
                ? LayoutBuilder(
                    builder: (ctx, cs) {
                      final cross = _calcCrossCount(cs.maxWidth);
                      return GridView.builder(
                        controller: _currencyScroll,
                        padding: EdgeInsets.zero,
                        itemCount: widget.posCurrencyTypes.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cross,
                          childAspectRatio: 1,
                        ),
                        itemBuilder: (context, index) {
                          final c = widget.posCurrencyTypes[index];
                          final hasImg = c["image"] != null;
                          return GestureDetector(
                            onTap: () {
                              final value =
                                  (c["exchangeRate"] as num?)?.toDouble() ??
                                      0.0;
                              final prev =
                                  double.tryParse(txtReceived.text) ?? 0.0;
                              final total = prev + value;
                              txtReceived.text = total.toStringAsFixed(2);
                              _recompute();
                            },
                            child: Container(
                              margin: const EdgeInsets.all(6),
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: isDarkMode
                                    ? const Color(0xFF2D2D2D)
                                    : kWhiteColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color:
                                        kBlackColor.withValues(alpha: 0.08)),
                                boxShadow: [
                                  BoxShadow(
                                    color: kBlackColor.withValues(alpha: 0.04),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  if (hasImg)
                                    Expanded(
                                      flex: 3,
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            8, 8, 8, 2),
                                        child: Image.memory(
                                          base64Decode(c["image"]),
                                          fit: BoxFit.contain,
                                          filterQuality: FilterQuality.low,
                                          gaplessPlayback: true,
                                        ),
                                      ),
                                    ),
                                  Expanded(
                                    flex: hasImg ? 1 : 2,
                                    child: Center(
                                      child: Text(
                                        c["code"]?.toString() ?? "",
                                        textAlign: TextAlign.center,
                                        style: textSmallStyle.copyWith(
                                          color: kTextColor,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  )
                : const SizedBox.shrink();

            final useDockedActionButtons = !isMobileView;
            Widget bottom;
            if (!narrow && selectedPayment != null) {
              bottom = Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fixed, compact keypad so the buttons stay reasonably sized
                  // instead of stretching to fill half the panel; the cash
                  // denominations get the remaining width.
                  SizedBox(
                    width: 360,
                    child: Column(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (ctx, c) {
                              // 3 columns x 4 rows — size the keypad so the keys
                              // stay roughly square instead of stretching to
                              // fill the full panel height.
                              double kw = c.maxWidth;
                              double kh = kw * 4 / 3;
                              if (kh > c.maxHeight) {
                                kh = c.maxHeight;
                                kw = kh * 3 / 4;
                              }
                              return Align(
                                alignment: Alignment.topLeft,
                                child: SizedBox(
                                  width: kw,
                                  height: kh,
                                  child: keypad,
                                ),
                              );
                            },
                          ),
                        ),
                        if (!useDockedActionButtons) ...[
                          sizedBoxHeight(10),
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 42,
                                  child: CustomButton(
                                    color: isDarkMode
                                        ? kBlackColor
                                        : kWhiteColor,
                                    borderColor: kGreyColor.withValues(alpha: 0.6),
                                    padding: 0,
                                    onTap: _handleClearPressed,
                                    widget: LocaleText("clear",
                                        style: textNormalStyle),
                                  ),
                                ),
                              ),
                              sizedBoxWidth(10),
                              Expanded(
                                child: SizedBox(
                                  height: 42,
                                  child: CustomButton(
                                    color: isDarkMode
                                        ? kBlackColor
                                        : kWhiteColor,
                                    borderColor: kGreyColor.withValues(alpha: 0.6),
                                    padding: 0,
                                    onTap: _handleExactPressed,
                                    widget: LocaleText("exact_amount",
                                        style: textNormalStyle),
                                  ),
                                ),
                              ),
                              sizedBoxWidth(10),
                              Expanded(
                                child: SizedBox(
                                  height: 42,
                                  child: CustomButton(
                                    color: kPayGreenColor,
                                    borderColor: kPayGreenColor,
                                    padding: 0,
                                    onTap: _handlePayPressed,
                                    widget: _isPaying
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                      kWhiteColor),
                                            ),
                                          )
                                        : LocaleText("pay",
                                            style: textNormalStyle.copyWith(
                                                color: kWhiteColor)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  _gap(narrow: false),
                  Expanded(child: currencyGrid),
                ],
              );
            } else {
              // Stacked on narrow screens
              bottom = Column(
                children: [
                  Flexible(flex: 3, fit: FlexFit.tight, child: keypad),
                  sizedBoxHeight(10),
                  if (selectedPayment != null && !useDockedActionButtons)
                    Flexible(
                      flex: 1,
                      fit: FlexFit.loose,
                      child: Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 42,
                              child: CustomButton(
                                color: isDarkMode ? kBlackColor : kWhiteColor,
                                borderColor: kGreyColor.withValues(alpha: 0.6),
                                padding: 0,
                                onTap: _handleClearPressed,
                                widget: LocaleText("clear",
                                    style: textNormalStyle),
                              ),
                            ),
                          ),
                          sizedBoxWidth(10),
                          Expanded(
                            child: SizedBox(
                              height: 42,
                              child: CustomButton(
                                color: isDarkMode ? kBlackColor : kWhiteColor,
                                borderColor: kGreyColor.withValues(alpha: 0.6),
                                padding: 0,
                                onTap: _handleExactPressed,
                                widget: LocaleText("exact_amount",
                                    style: textNormalStyle),
                              ),
                            ),
                          ),
                          sizedBoxWidth(10),
                          Expanded(
                            child: SizedBox(
                              height: 42,
                              child: CustomButton(
                                color: kPayGreenColor,
                                borderColor: kPayGreenColor,
                                padding: 0,
                                onTap: _handlePayPressed,
                                widget: _isPaying
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  kWhiteColor),
                                        ),
                                      )
                                    : LocaleText("pay",
                                        style: textNormalStyle.copyWith(
                                            color: kWhiteColor)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                top,
                sizedBoxHeight(12),
                totals,
                sizedBoxHeight(12),
                Expanded(child: bottom),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Quick-amounts dialog for small screens (avoids overflow).
class _QuickAmountsDialog extends StatelessWidget {
  final List currencyTypes;
  final void Function(double value) onAmountSelected;
  final VoidCallback onClose;

  const _QuickAmountsDialog({required this.currencyTypes, required this.onAmountSelected, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    final crossCount = w < 360 ? 2 : (w < 520 ? 3 : 4);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? kGreyColor.withValues(alpha: 0.85) : kWhiteColor;
    final surfaceBg = isDark ? kGreyColor.withValues(alpha: 0.9) : kGreyColor.withValues(alpha: 0.05);
    return Dialog(
      backgroundColor: kTransparentColor,
      insetPadding: EdgeInsets.symmetric(horizontal: w > 400 ? 24 : 16, vertical: h * 0.08),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            constraints: BoxConstraints(maxHeight: h * 0.6),
            decoration: BoxDecoration(
              color: surfaceBg.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: kPrimaryColor.withValues(alpha: 0.25), width: 1.5),
              boxShadow: [BoxShadow(color: kPrimaryColor.withValues(alpha: 0.15), blurRadius: 24, offset: Offset(0, 8))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: kPaddingMedium),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [kPrimaryColor.withValues(alpha: 0.12), kPrimaryColor.withValues(alpha: 0.05)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.touch_app_rounded, color: kPrimaryColor, size: 28),
                      const SizedBox(width: 12),
                      Expanded(child: LocaleText("quick_amounts", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kTextColor, letterSpacing: 0.3))),
                      Material(color: kTransparentColor, child: InkWell(onTap: onClose, borderRadius: BorderRadius.circular(20), child: Padding(padding: EdgeInsets.all(kPaddingSmall), child: Icon(Icons.close_rounded, color: kTextColor.withValues(alpha: 0.7), size: 24)))),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(kPaddingMedium),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: currencyTypes.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: crossCount, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.05),
                      itemBuilder: (context, index) {
                        final c = currencyTypes[index];
                        final hasImg = c["image"] != null;
                        final value = (c["exchangeRate"] as num?)?.toDouble() ?? 0.0;
                        final code = c["code"]?.toString() ?? "";
                        return Material(
                          color: kTransparentColor,
                          child: InkWell(
                            onTap: () => onAmountSelected(value),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: kPrimaryColor.withValues(alpha: 0.2), width: 1), boxShadow: [BoxShadow(color: kBlackColor.withValues(alpha: 0.06), blurRadius: 8, offset: Offset(0, 2))]),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (hasImg) Expanded(flex: 2, child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(15)), child: Image.memory(base64Decode(c["image"]), fit: BoxFit.cover, width: double.infinity, filterQuality: FilterQuality.low, gaplessPlayback: true))),
                                  if (hasImg) const Divider(height: 1, color: kGreyColor),
                                  Expanded(child: Center(child: Text(code, textAlign: TextAlign.center, style: textSmallStyle.copyWith(color: kTextColor, fontWeight: FontWeight.bold, fontSize: 14)))),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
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
}

class _InstrumentSelectionResult {
  const _InstrumentSelectionResult({
    required this.data,
    required this.availableAmount,
    required this.number,
    this.usability,
  });

  final Map<String, dynamic> data;
  final double availableAmount;
  final String number;
  final int? usability;
}

/// Dialog widget for selecting credit notes or gift cards
class _InstrumentListDialog extends ConsumerStatefulWidget {
  final String title;
  final bool isCreditNote;
  final bool showUsability;
  final int initialUsability;
  final String customerId;
  final String? Function(Map<String, dynamic>, List<String>)? onExtractString;
  final double Function(Map<String, dynamic>)? onExtractAvailableAmount;
  final Widget Function(Map<String, dynamic>, VoidCallback, bool)?
      buildCreditNoteCard;
  final Widget Function(Map<String, dynamic>, VoidCallback, bool)?
      buildGiftCardWidget;

  const _InstrumentListDialog({
    required this.title,
    required this.isCreditNote,
    required this.showUsability,
    required this.initialUsability,
    required this.customerId,
    this.onExtractString,
    this.onExtractAvailableAmount,
    this.buildCreditNoteCard,
    this.buildGiftCardWidget,
  });

  @override
  ConsumerState<_InstrumentListDialog> createState() =>
      _InstrumentListDialogState();
}

class _InstrumentListDialogState extends ConsumerState<_InstrumentListDialog> {
  Map<String, dynamic>? selectedData;
  int? selectedUsability;
  String? selectedNumber;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedUsability = widget.showUsability ? widget.initialUsability : null;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesSearch(Map<String, dynamic> item, String query) {
    if (query.trim().isEmpty) return true;

    final lowerQuery = query.toLowerCase().trim();

    if (widget.isCreditNote) {
      // Search by creditNoteNo
      if (item.containsKey('creditNoteNo')) {
        final noteNo = item['creditNoteNo']?.toString().toLowerCase() ?? '';
        if (noteNo.contains(lowerQuery)) return true;
      }

      // Search by creditNoteBranchNo
      if (item.containsKey('creditNoteBranchNo')) {
        final branchNo =
            item['creditNoteBranchNo']?.toString().toLowerCase() ?? '';
        if (branchNo.contains(lowerQuery)) return true;
      }

      // Search by combined format (branchNo-noteNo)
      if (item.containsKey('creditNoteNo') &&
          item.containsKey('creditNoteBranchNo')) {
        final noteNo = item['creditNoteNo'];
        final branchNo = item['creditNoteBranchNo'];
        if (branchNo != null && branchNo != 0) {
          final combined = '$branchNo-$noteNo'.toLowerCase();
          if (combined.contains(lowerQuery)) return true;
        }
      }
    } else {
      // For gift cards, search by similar fields
      final giftCardNo = item['giftCardNo']?.toString().toLowerCase() ?? '';
      final giftCardBranchNo =
          item['giftCardBranchNo']?.toString().toLowerCase() ?? '';
      final giftCardNumber =
          item['giftCardNumber']?.toString().toLowerCase() ?? '';
      final giftCardNumberAlt =
          item['gift_card_number']?.toString().toLowerCase() ?? '';

      if (giftCardNo.contains(lowerQuery) ||
          giftCardBranchNo.contains(lowerQuery) ||
          giftCardNumber.contains(lowerQuery) ||
          giftCardNumberAlt.contains(lowerQuery)) {
        return true;
      }
    }

    // Fallback: search by extracted number
    final extractedNumber = _extractNumberFromItem(item).toLowerCase();
    return extractedNumber.contains(lowerQuery);
  }

  void _refresh() {
    if (widget.isCreditNote) {
      ref.invalidate(creditNotesListProvider(widget.customerId));
    } else {
      ref.invalidate(giftCardsListProvider(widget.customerId));
    }
  }

  String _extractNumberFromItem(Map<String, dynamic> item) {
    if (widget.isCreditNote) {
      // For credit notes: use creditNoteNo and creditNoteBranchNo
      if (item.containsKey('creditNoteNo')) {
        final noteNo = item['creditNoteNo'];
        final branchNo = item['creditNoteBranchNo'];
        if (branchNo != null && branchNo != 0) {
          return '$branchNo-$noteNo';
        } else {
          return noteNo.toString();
        }
      }
    }
    // Fallback to extractString
    return widget.onExtractString?.call(item, [
          widget.isCreditNote ? 'creditNoteNumber' : 'giftCardNumber',
          widget.isCreditNote ? 'credit_note_number' : 'gift_card_number',
          'number',
          'cardNumber',
          'code',
        ]) ??
        'N/A';
  }

  @override
  Widget build(BuildContext context) {

    final creditNotesListAsync = widget.isCreditNote
        ? ref.watch(creditNotesListProvider(widget.customerId))
        : ref.watch(giftCardsListProvider(widget.customerId));

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        // Responsive: max 5 columns on largest, then 4, 3, 2, 1 as screen gets smaller
        final int crossAxisCount;
        final double dialogWidth;
        if (w >= 1800) {
          dialogWidth = math.min(1800.0, w - 48);
          crossAxisCount = 5;
        } else if (w >= 1400) {
          dialogWidth = math.min(1400.0, w - 48);
          crossAxisCount = 4;
        } else if (w >= 1100) {
          dialogWidth = math.min(1100.0, w - 48);
          crossAxisCount = 3;
        } else if (w >= 800) {
          dialogWidth = math.min(800.0, w - 48);
          crossAxisCount = 2;
        } else {
          dialogWidth = math.min(400.0, w - 24);
          crossAxisCount = 1;
        }
        final isLargeScreen = crossAxisCount >= 2;
        // Shorter aspect ratio for more columns so cards don't get too wide
        final childAspectRatio = const {1: 2.0, 2: 1.8, 3: 1.5, 4: 1.35, 5: 1.2}[crossAxisCount] ?? 1.5;
        final isCreditNote = widget.isCreditNote;

        String _applicabilityLabel(int v) {
          switch (v) {
            case 1:
              return "One time (partial allowed)";
            case 2:
              return "Multiple times";
            default:
              return "One time only (full)";
          }
        }

        final dialogContent = Material(
          color: kTransparentColor,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                width: dialogWidth,
                constraints: BoxConstraints(maxWidth: dialogWidth, maxHeight: constraints.maxHeight * 0.85),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isCreditNote
                        ? kPrimaryColor.withValues(alpha: 0.4)
                        : kOrangeColor.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isCreditNote ? kPrimaryColor : kOrangeColor).withValues(alpha: 0.15),
                      blurRadius: 32,
                      spreadRadius: 0,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isCreditNote
                              ? [
                                  kBlueColor,
                                  kPrimaryColor,
                                ]
                              : [
                                  kOrangeColor,
                                  kOrangeColor,
                                ],
                        ),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(kPaddingSmall),
                            decoration: BoxDecoration(
                              color: kWhiteColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              isCreditNote ? Icons.receipt_long_rounded : Icons.card_giftcard_rounded,
                              color: kWhiteColor,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.title,
                                  style: const TextStyle(
                                    color: kWhiteColor,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                if (isCreditNote && !widget.showUsability) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: kWhiteColor.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      _applicabilityLabel(widget.initialUsability),
                                      style: TextStyle(
                                        color: kWhiteColor.withValues(alpha: 0.95),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StatefulBuilder(
                              builder: (context, setSearchState) {
                                return TextField(
                                  controller: _searchController,
                                  decoration: InputDecoration(
                                    hintText: isCreditNote
                                        ? "Search by note number or branch number..."
                                        : "Search by card number...",
                                    prefixIcon: Icon(
                                      Icons.search_rounded,
                                      color: isCreditNote ? kPrimaryColor : kOrangeColor,
                                    ),
                                    suffixIcon: _searchController.text.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(Icons.clear_rounded),
                                            onPressed: () {
                                              _searchController.clear();
                                              setSearchState(() {});
                                              setState(() {
                                                selectedData = null;
                                                selectedNumber = null;
                                              });
                                            },
                                          )
                                        : null,
                                    filled: true,
                                    fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(
                                        color: (isCreditNote ? kPrimaryColor : kOrangeColor).withValues(alpha: 0.3),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(
                                        color: isCreditNote ? kPrimaryColor : kOrangeColor,
                                        width: 2,
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: kPaddingMedium,
                                      vertical: kPaddingMedium,
                                    ),
                                  ),
                                  onChanged: (value) {
                                    setSearchState(() {});
                                    setState(() {
                                      if (value.isNotEmpty) {
                                        selectedData = null;
                                        selectedNumber = null;
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 20),
                  creditNotesListAsync.when(
                    data: (items) {
                      // Filter items based on search query
                      final filteredItems = items.where((item) {
                        return _matchesSearch(
                          item as Map<String, dynamic>,
                          _searchController.text,
                        );
                      }).toList();

                      if (filteredItems.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _searchController.text.isNotEmpty
                                      ? Icons.search_off
                                      : Icons.inbox,
                                  size: 48,
                                  color: kGreyColor.withValues(alpha: 0.4),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _searchController.text.isNotEmpty
                                      ? "No ${widget.isCreditNote ? 'credit notes' : 'gift cards'} found"
                                      : "No ${widget.isCreditNote ? 'credit notes' : 'gift cards'} available",
                                  style: TextStyle(
                                    color: kGreyColor.withValues(alpha: 0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (isLargeScreen) {
                        // Grid: shrinkWrap + no scroll so parent SingleChildScrollView scrolls all cards
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            childAspectRatio: childAspectRatio,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item =
                                filteredItems[index] as Map<String, dynamic>;
                            final number = _extractNumberFromItem(item);
                            final isSelected = selectedData == item;

                            return widget.isCreditNote
                                ? widget.buildCreditNoteCard?.call(
                                      item,
                                      () {
                                        setState(() {
                                          selectedData = item;
                                          selectedNumber = number;
                                        });
                                      },
                                      isSelected,
                                    ) ??
                                    const SizedBox.shrink()
                                : widget.buildGiftCardWidget?.call(
                                      item,
                                      () {
                                        setState(() {
                                          selectedData = item;
                                          selectedNumber = number;
                                        });
                                      },
                                      isSelected,
                                    ) ??
                                    const SizedBox.shrink();
                          },
                        );
                      } else {
                        // List: shrinkWrap + no scroll so parent SingleChildScrollView scrolls all cards
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item =
                                filteredItems[index] as Map<String, dynamic>;
                            final number = _extractNumberFromItem(item);
                            final isSelected = selectedData == item;

                            return widget.isCreditNote
                                ? widget.buildCreditNoteCard?.call(
                                      item,
                                      () {
                                        setState(() {
                                          selectedData = item;
                                          selectedNumber = number;
                                        });
                                      },
                                      isSelected,
                                    ) ??
                                    const SizedBox.shrink()
                                : widget.buildGiftCardWidget?.call(
                                      item,
                                      () {
                                        setState(() {
                                          selectedData = item;
                                          selectedNumber = number;
                                        });
                                      },
                                      isSelected,
                                    ) ??
                                    const SizedBox.shrink();
                          },
                        );
                      }
                    },
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (error, stack) => Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: kRedColor,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "Failed to load: ${error.toString()}",
                              style: TextStyle(
                                color: kRedColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _refresh,
                              icon: const Icon(Icons.refresh),
                              label: const Text("Retry"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryColor,
                                foregroundColor: kWhiteColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            "Cancel",
                            style: TextStyle(
                              color: (isCreditNote ? kPrimaryColor : kOrangeColor).withValues(alpha: 0.7),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: selectedData == null
                              ? null
                              : () {
                                  final available = widget.onExtractAvailableAmount
                                          ?.call(selectedData!) ??
                                      0.0;
                                  final usability = widget.showUsability
                                      ? selectedUsability
                                      : widget.initialUsability;
                                  Navigator.of(context).pop(
                                    _InstrumentSelectionResult(
                                      data: selectedData!,
                                      availableAmount: available,
                                      number: selectedNumber ?? '',
                                      usability: usability,
                                    ),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: selectedData != null
                                ? (isCreditNote ? kPrimaryColor : kOrangeColor)
                                : kGreyColor.withValues(alpha: 0.4),
                            foregroundColor: kWhiteColor,
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text("Select"),
                        ),
                      ],
                    ),
                  ],
                ),
            ),
          ),
        ),
        );
        return Dialog(
          backgroundColor: kTransparentColor,
          child: Center(child: dialogContent),
        );
      },
    );
  }
}

/// Custom painter for card decorative pattern
class _CardPatternPainter extends CustomPainter {
  final Color color;

  _CardPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw subtle grid pattern
    const spacing = 20.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }

    // Draw circles in corners
    final circlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
        Offset(size.width * 0.1, size.height * 0.1), 30, circlePaint);
    canvas.drawCircle(
        Offset(size.width * 0.9, size.height * 0.9), 40, circlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/*

   PaymentPanel(
     totalOrder: totalOrder, // double
     posPaymentTypes: posPaymentTypes, // List<Map>
     posCurrencyTypes: posCurrencyTypes, // List<Map>
     showSalesWithTips: getLocalAdministrationByName(showSalesWithTipsKey)?['value'] == 'true',
     showManualDiscount: getLocalAdministrationByName(defaultManualDiscountMethodKey)?['value'] == 'true',
     onRequestCardDetails: () async {
       // Open your existing `showCreditCardDetails(...)` and return true if OK
       // await showCreditCardDetails(...); return true;
       return true;
     },
     onFinalize: ({required payments, required totalOrder, required totalPaid, required change}) {
       // Post to API / finalize order / print receipt, as you already do
     },
   )

3) Remove the old payment UI from the order screen to keep things clean.

4) Styling respects your global constants (kPrimaryColor, kTextColor, textNormalStyle, LocaleText, etc.).
*/
