class ReportSummaryModel {
  final double totalSales;
  final double totalPurchases;
  final double totalProfit;
  final int invoiceCount;
  final double inventoryValue;

  const ReportSummaryModel({
    required this.totalSales,
    required this.totalPurchases,
    required this.totalProfit,
    required this.invoiceCount,
    required this.inventoryValue,
  });
}