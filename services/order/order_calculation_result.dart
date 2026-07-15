/// Result model for order calculations
/// Contains all calculated values for an order
class OrderCalculationResult {
  /// Subtotal (sum of all order line prices * quantities)
  final double subTotal;

  /// Total tax amount
  final double totalTax;

  /// Total order amount (subTotal - discount + totalTax + tip)
  final double totalOrder;

  /// Calculated tip amount (if applicable)
  final double tip;

  /// Calculated discount amount (if applicable)
  final double discountAmount;

  const OrderCalculationResult({
    required this.subTotal,
    required this.totalTax,
    required this.totalOrder,
    this.tip = 0.0,
    this.discountAmount = 0.0,
  });

  /// Creates a copy with updated values
  OrderCalculationResult copyWith({
    double? subTotal,
    double? totalTax,
    double? totalOrder,
    double? tip,
    double? discountAmount,
  }) {
    return OrderCalculationResult(
      subTotal: subTotal ?? this.subTotal,
      totalTax: totalTax ?? this.totalTax,
      totalOrder: totalOrder ?? this.totalOrder,
      tip: tip ?? this.tip,
      discountAmount: discountAmount ?? this.discountAmount,
    );
  }

  @override
  String toString() {
    return 'OrderCalculationResult(subTotal: $subTotal, totalTax: $totalTax, totalOrder: $totalOrder, tip: $tip, discountAmount: $discountAmount)';
  }
}
