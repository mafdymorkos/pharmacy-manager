class ProductModel {
  final String id;
  final String name;
  final String? company;
  final double sellPrice;
  final int reorderLevel;
  final String? notes;
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.name,
    this.company,
    required this.sellPrice,
    required this.reorderLevel,
    this.notes,
    required this.createdAt,
  });

  // From Supabase
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['product_name'],
      company: json['company'],
      sellPrice: (json['sell_price'] as num).toDouble(),
      reorderLevel: json['reorder_level'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  // To Supabase
  Map<String, dynamic> toJson() {
    return {
      'product_name': name,
      'company': company,
      'sell_price': sellPrice,
      'reorder_level': reorderLevel,
      'notes': notes,
    };
  }

  ProductModel copyWith({
    String? name,
    String? company,
    double? sellPrice,
    int? reorderLevel,
    String? notes,
  }) {
    return ProductModel(
      id: id,
      name: name ?? this.name,
      company: company ?? this.company,
      sellPrice: sellPrice ?? this.sellPrice,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }
}
