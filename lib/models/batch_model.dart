class BatchModel {
  final String id;
  final String productId;
  final DateTime expiryDate;
  final double costPrice;
  final int quantity;
  final DateTime createdAt;
  bool isPaused;


  BatchModel({
    required this.id,
    required this.productId,
    required this.expiryDate,
    required this.costPrice,
    required this.quantity,
    required this.createdAt,
    required this.isPaused,
  });

  // For Supabase later
  factory BatchModel.fromMap(Map<String, dynamic> map) {
  return BatchModel(
    id: map['id'],
    productId: map['product_id'],
    expiryDate: DateTime.parse(map['expiry_date']),
    costPrice: (map['cost_price'] as num).toDouble(),
    quantity: map['quantity'],
    createdAt: DateTime.parse(map['created_at']),
    isPaused: map['is_paused'] ?? false, 
  );
}


  Map<String, dynamic> toMap() {
  return {
    'product_id': productId,
    'expiry_date': expiryDate.toIso8601String(),
    'cost_price': costPrice,
    'quantity': quantity,
    'is_paused': isPaused, 
  };
}
  BatchModel copyWith({
    String? id,
    String? productId,
    DateTime? expiryDate,
    double? costPrice,
    int? quantity,
    DateTime? createdAt,
    bool? isPaused,
  }) {
    return BatchModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      expiryDate: expiryDate ?? this.expiryDate,
      costPrice: costPrice ?? this.costPrice,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt ?? this.createdAt,
      isPaused: isPaused ?? this.isPaused,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'expiryDate': expiryDate.millisecondsSinceEpoch,
      'costPrice': costPrice,
      'quantity': quantity,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'isPaused': isPaused,
    };
  }

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    return BatchModel(
      id: json['id'],
      productId: json['productId'],
      expiryDate: DateTime.fromMillisecondsSinceEpoch(json['expiryDate']),
      costPrice: json['costPrice'],
      quantity: json['quantity'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
      isPaused: json['isPaused'],
    );
  }

  @override
  String toString() {
    return '''BatchModel(id: $id, productId: $productId, expiryDate: $expiryDate, costPrice: $costPrice, quantity: $quantity, createdAt: $createdAt, isPaused: $isPaused)''';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is BatchModel &&
      other.id == id &&
      other.productId == productId &&
      other.expiryDate == expiryDate &&
      other.costPrice == costPrice &&
      other.quantity == quantity &&
      other.createdAt == createdAt &&
      other.isPaused == isPaused;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      productId.hashCode ^
      expiryDate.hashCode ^
      costPrice.hashCode ^
      quantity.hashCode ^
      createdAt.hashCode ^
      isPaused.hashCode;
  }
}
