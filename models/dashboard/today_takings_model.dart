class TodayTakingsModel {
  final int salesCount;
  final double salesValue;
  final int refundsCount;
  final double refundsValue;
  final int voidsCount;
  final double voidsValue;
  final double netSales;
  final double cost;
  final double profit;
  final double salesTrend; // percentage change
  final double refundsTrend;
  final double voidsTrend;

  TodayTakingsModel({
    required this.salesCount,
    required this.salesValue,
    required this.refundsCount,
    required this.refundsValue,
    required this.voidsCount,
    required this.voidsValue,
    required this.netSales,
    required this.cost,
    required this.profit,
    this.salesTrend = 0.0,
    this.refundsTrend = 0.0,
    this.voidsTrend = 0.0,
  });
}
