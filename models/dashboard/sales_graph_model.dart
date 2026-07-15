class SalesGraphDataPoint {
  final DateTime date;
  final double profit;
  final double cost;
  final double sales;
  final double refunds;
  final double netSales;

  SalesGraphDataPoint({
    required this.date,
    required this.profit,
    required this.cost,
    required this.sales,
    required this.refunds,
    required this.netSales,
  });
}
