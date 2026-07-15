
enum PaymentTypeEnum {
  cash(0, 'Cash'),
  creditCard(1, 'Credit Card'),
  check(2, 'Check'),
  account(3, 'Account'),
  debitCard(4, 'Debit Card'),
  receipt(5, 'Receipt'),
  giftCards(6, 'Gift Cards'),
  foodStamp(7, 'Food Stamp'),
  coupons(8, 'Coupons'),
  refunded(9, 'Refunded'),
  creditNote(10, 'Credit Note'),
  loyalityPoints(11, 'Loyalty Points'),
  confirmRequest(12, 'Confirm Request'),
  cashonDelivery(13, 'Cash on Delivery'),
  onlinePayment(14, 'Online Payment'),
  none(15, 'NONE');

  final int value;
  final String label;
  const PaymentTypeEnum(this.value, this.label);

  static PaymentTypeEnum fromValue(int value) {
    return PaymentTypeEnum.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaymentTypeEnum.none,
    );
  }
}

class PaymentType {
  final String paymentTypeId;
  final String name;
  final int paymentType;
  final double maxPaymentAmount;
  final double minPaymentAmount;
  final double chargePercentage;
  final String? cardType;
  final String? bankAccountId;
  final String? photoBase64;
  final bool endDay;
  final bool visible;
  final bool isActive;
  final bool useSignature;
  final int sort;
  final bool showSignature;
  final int keyCode;
  final String? keyCodeText;
  final String? description;
  final String? paymentCode;
  final String? ecommercePaymentCodeType;
  final String? transactionEmployeeId;
  final String? branchId;
  final String? companyId;
  final Map<String, dynamic>? customFields;

  PaymentType({
    required this.paymentTypeId,
    required this.name,
    required this.paymentType,
    this.maxPaymentAmount = 0.0,
    this.minPaymentAmount = 0.0,
    this.chargePercentage = 0.0,
    this.cardType,
    this.bankAccountId,
    this.photoBase64,
    this.endDay = true,
    this.visible = true,
    this.isActive = true,
    this.useSignature = false,
    this.sort = 0,
    this.showSignature = false,
    this.keyCode = 0,
    this.keyCodeText,
    this.description,
    this.paymentCode,
    this.ecommercePaymentCodeType,
    this.transactionEmployeeId,
    this.branchId,
    this.companyId,
    this.customFields,
  });

  PaymentTypeEnum get paymentTypeEnum => PaymentTypeEnum.fromValue(paymentType);

  factory PaymentType.fromMap(Map<String, dynamic> m) => PaymentType(
        paymentTypeId:
            (m['paymentTypeId'] ?? m['payments_type_id'] ?? m['id'] ?? '')
                .toString(),
        name: (m['name'] ?? m['payments_type_name'] ?? '').toString(),
        paymentType: m['paymentType'] is int
            ? m['paymentType']
            : m['payment_type'] is int
                ? m['payment_type']
                : int.tryParse(
                        '${m['paymentType'] ?? m['payment_type'] ?? 0}') ??
                    0,
        maxPaymentAmount: (m['maxPaymentAmount'] is num)
            ? (m['maxPaymentAmount'] as num).toDouble()
            : double.tryParse('${m['maxPaymentAmount'] ?? 0}') ?? 0.0,
        minPaymentAmount: (m['minPaymentAmount'] is num)
            ? (m['minPaymentAmount'] as num).toDouble()
            : double.tryParse('${m['minPaymentAmount'] ?? 0}') ?? 0.0,
        chargePercentage: (m['chargePercentage'] is num)
            ? (m['chargePercentage'] as num).toDouble()
            : double.tryParse('${m['chargePercentage'] ?? 0}') ?? 0.0,
        cardType: m['cardType']?.toString(),
        bankAccountId: m['bankAccountId']?.toString(),
        photoBase64: m['photo'],
        endDay: m['endDay'] ?? true,
        visible: m['visible'] ?? true,
        isActive: m['isActive'] ?? true,
        useSignature: m['useSignature'] ?? false,
        sort: m['sort'] is int
            ? m['sort']
            : int.tryParse('${m['sort'] ?? 0}') ?? 0,
        showSignature: m['showSignature'] ?? false,
        keyCode: m['keyCode'] is int
            ? m['keyCode']
            : int.tryParse('${m['keyCode'] ?? 0}') ?? 0,
        keyCodeText: m['keyCodeText']?.toString(),
        description: m['description']?.toString(),
        paymentCode: m['paymentCode']?.toString(),
        ecommercePaymentCodeType: m['ecommercePaymentCodeType']?.toString(),
        transactionEmployeeId: m['transactionEmployeeId']?.toString(),
        branchId: m['branchId']?.toString(),
        companyId: m['companyId']?.toString(),
        customFields: m['customFields'] as Map<String, dynamic>?,
      );

  Map<String, dynamic> toMap() => {
        'paymentTypeId': paymentTypeId,
        'name': name,
        'paymentType': paymentType,
        'maxPaymentAmount': maxPaymentAmount,
        'minPaymentAmount': minPaymentAmount,
        'chargePercentage': chargePercentage,
        if (cardType != null) 'cardType': cardType,
        if (bankAccountId != null &&
            bankAccountId != '00000000-0000-0000-0000-000000000000')
          'bankAccountId': bankAccountId,
        if (photoBase64 != null) 'photo': photoBase64,
        'endDay': endDay,
        'visible': visible,
        'isActive': isActive,
        'useSignature': useSignature,
        'sort': sort,
        'showSignature': showSignature,
        'keyCode': keyCode,
        if (keyCodeText != null) 'keyCodeText': keyCodeText,
        if (description != null) 'description': description,
        if (paymentCode != null) 'paymentCode': paymentCode,
        if (ecommercePaymentCodeType != null)
          'ecommercePaymentCodeType': ecommercePaymentCodeType,
        if (transactionEmployeeId != null)
          'transactionEmployeeId': transactionEmployeeId,
        if (branchId != null) 'branchId': branchId,
        if (companyId != null) 'companyId': companyId,
        if (customFields != null) 'customFields': customFields,
      };

  PaymentType copyWith({
    String? paymentTypeId,
    String? name,
    int? paymentType,
    double? maxPaymentAmount,
    double? minPaymentAmount,
    double? chargePercentage,
    String? cardType,
    String? bankAccountId,
    String? photoBase64,
    bool? endDay,
    bool? visible,
    bool? isActive,
    bool? useSignature,
    int? sort,
    bool? showSignature,
    int? keyCode,
    String? keyCodeText,
    String? description,
    String? paymentCode,
    String? ecommercePaymentCodeType,
    String? transactionEmployeeId,
    String? branchId,
    String? companyId,
    Map<String, dynamic>? customFields,
  }) {
    return PaymentType(
      paymentTypeId: paymentTypeId ?? this.paymentTypeId,
      name: name ?? this.name,
      paymentType: paymentType ?? this.paymentType,
      maxPaymentAmount: maxPaymentAmount ?? this.maxPaymentAmount,
      minPaymentAmount: minPaymentAmount ?? this.minPaymentAmount,
      chargePercentage: chargePercentage ?? this.chargePercentage,
      cardType: cardType ?? this.cardType,
      bankAccountId: bankAccountId ?? this.bankAccountId,
      photoBase64: photoBase64 ?? this.photoBase64,
      endDay: endDay ?? this.endDay,
      visible: visible ?? this.visible,
      isActive: isActive ?? this.isActive,
      useSignature: useSignature ?? this.useSignature,
      sort: sort ?? this.sort,
      showSignature: showSignature ?? this.showSignature,
      keyCode: keyCode ?? this.keyCode,
      keyCodeText: keyCodeText ?? this.keyCodeText,
      description: description ?? this.description,
      paymentCode: paymentCode ?? this.paymentCode,
      ecommercePaymentCodeType:
          ecommercePaymentCodeType ?? this.ecommercePaymentCodeType,
      transactionEmployeeId:
          transactionEmployeeId ?? this.transactionEmployeeId,
      branchId: branchId ?? this.branchId,
      companyId: companyId ?? this.companyId,
      customFields: customFields ?? this.customFields,
    );
  }
}

class CurrencyChip {
  final String id;
  final String shortName;
  final double actualValue;
  final String? imageBase64;

  CurrencyChip({
    required this.id,
    required this.shortName,
    required this.actualValue,
    this.imageBase64,
  });

  factory CurrencyChip.fromMap(Map<String, dynamic> m) => CurrencyChip(
        id: (m['currency_id'] ?? m['id']).toString(),
        shortName: m['shortname'] ?? '',
        actualValue: (m['actual_value'] is num)
            ? (m['actual_value'] as num).toDouble()
            : double.tryParse('${m['actual_value'] ?? 0}') ?? 0,
        imageBase64: m['image'],
      );
}

class SelectedPayment {
  final PaymentType type;
  final double amount;

  SelectedPayment({required this.type, required this.amount});

  Map<String, dynamic> toMap() => {
        'paymentTypeId': type.paymentTypeId,
        'name': type.name,
        'paymentType': type.paymentType,
        'amount': amount,
      };
}
