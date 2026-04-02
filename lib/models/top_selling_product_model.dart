class TopSellingProductModel {
  final String productId;
  final String productName;
  final String? company;
  final int quantitySold;
  final double totalSales;
  final double totalProfit;

  const TopSellingProductModel({
    required this.productId,
    required this.productName,
    this.company,
    required this.quantitySold,
    required this.totalSales,
    required this.totalProfit,
  });

  TopSellingProductModel copyWith({
    String? productId,
    String? productName,
    String? company,
    int? quantitySold,
    double? totalSales,
    double? totalProfit,
  }) {
    return TopSellingProductModel(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      company: company ?? this.company,
      quantitySold: quantitySold ?? this.quantitySold,
      totalSales: totalSales ?? this.totalSales,
      totalProfit: totalProfit ?? this.totalProfit,
    );
  }
}
