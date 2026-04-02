class ProductWithStatsModel {
  final String id;
  final String name;
  final String? company;
  final double sellPrice;
  final int reorderLevel;
  final double avgCost;
  final String? notes;

  final int stock;
  final DateTime? nearestExpiry;

  ProductWithStatsModel({
    required this.id,
    required this.name,
    this.company,
    required this.sellPrice,
    required this.reorderLevel,
    this.notes,
    required this.stock,
    this.nearestExpiry,
    required this.avgCost,
  });

  factory ProductWithStatsModel.fromJson(Map<String, dynamic> json) {
    return ProductWithStatsModel(
      id: json['id'],
      name: json['product_name'],
      company: json['company'],
      sellPrice: (json['sell_price'] as num).toDouble(),
      reorderLevel: json['reorder_level'],
      notes: json['notes'],

      stock: json['stock'] ?? 0,
      nearestExpiry:
          json['nearest_expiry'] == null
              ? null
              : DateTime.parse(json['nearest_expiry']),
      avgCost: (json['avg_cost'] ?? 0).toDouble(),
    );
  }
}
