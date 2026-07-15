import '../../models/order_line.dart';
import '../../services/log_service.dart';
import 'order_calculation_result.dart';

/// Service responsible for calculating order totals, taxes, discounts, and tips
/// Extracted from UI layer to improve separation of concerns and testability
class OrderCalculatorService {
  /// Safely parses a string to double
  static double? _safeParseDouble(String? value, {double? defaultValue}) {
    if (value == null || value.isEmpty) return defaultValue;
    try {
      return double.parse(value);
    } catch (e) {
      LogService().log('ERROR', 'Failed to parse double: $value',
          stackTrace: e.toString());
      return defaultValue;
    }
  }

  /// Calculates order totals, taxes, discounts, and tips
  ///
  /// [orderLines] - List of order lines to calculate from
  /// [discount] - Discount value (percentage if [isDiscountPercentage] is true, otherwise absolute)
  /// [isDiscountPercentage] - Whether discount is a percentage (true) or absolute amount (false)
  /// [tipInput] - Tip input value (can be percentage or absolute based on [isTipPercentage])
  /// [isTipPercentage] - Whether tip is a percentage (true) or absolute amount (false)
  ///
  /// Returns [OrderCalculationResult] with all calculated values
  static OrderCalculationResult calculateOrderTotals({
    required List<OrderLine> orderLines,
    double discount = 0.0,
    bool isDiscountPercentage = true,
    String? tipInput,
    bool isTipPercentage = false,
  }) {
    double total = 0.0;
    double totalTax = 0.0;

    // Calculate subtotal and tax from order lines
    for (OrderLine item in orderLines) {
      final double price = (item.price ?? 0).toDouble();
      final double quantity = (item.quantity ?? 0).toDouble();
      final double lineTotal = price * quantity;
      total += lineTotal;

      // Parse tax value (can be string or number)
      final double taxValue =
          _safeParseDouble(item.tax, defaultValue: 0.0) ?? 0.0;
      totalTax += taxValue;
    }

    final double subTotal = total;

    // Calculate discount amount
    double discountAmount = 0.0;
    if (discount != 0) {
      if (isDiscountPercentage) {
        discountAmount = total * (discount / 100.0);
      } else {
        discountAmount = discount;
      }
    }

    // Calculate tip amount
    double tip = 0.0;
    if (tipInput != null && tipInput.isNotEmpty) {
      final double? parsedTip = _safeParseDouble(tipInput.trim());
      if (parsedTip != null && parsedTip != 0) {
        if (isTipPercentage) {
          tip = total * (parsedTip / 100.0);
        } else {
          tip = parsedTip;
        }
      }
    }

    // Calculate total order: (subTotal - discount) + tax + tip
    final double totalOrder = (total - discountAmount) + totalTax + tip;

    return OrderCalculationResult(
      subTotal: subTotal,
      totalTax: totalTax,
      totalOrder: totalOrder,
      tip: tip,
      discountAmount: discountAmount,
    );
  }

  /// Calculates order totals with simple discount percentage (legacy support)
  /// This method matches the original calculateTotalAndSubTotal behavior
  ///
  /// [orderLines] - List of order lines to calculate from
  /// [discount] - Discount percentage (0-100)
  /// [tipInput] - Optional tip input string for calculation
  ///
  /// Returns [OrderCalculationResult] with all calculated values
  static OrderCalculationResult calculateOrderTotalsSimple({
    required List<OrderLine> orderLines,
    double discount = 0.0,
    String? tipInput,
  }) {
    return calculateOrderTotals(
      orderLines: orderLines,
      discount: discount,
      isDiscountPercentage: true,
      tipInput: tipInput,
      isTipPercentage: false, // Legacy behavior: tip is absolute if provided
    );
  }
}
