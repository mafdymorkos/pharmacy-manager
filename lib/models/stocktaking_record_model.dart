class StocktakingRecordModel {
  final String id;
  final String sessionId;
  final String pharmacyId;
  final String productId;
  final int systemQuantity;
  final int actualQuantity;
  final int difference;
  final String? notes;
  final bool adjusted;
  final String? adjustmentInvoiceId;
  final DateTime createdAt;

  const StocktakingRecordModel({
    required this.id,
    required this.sessionId,
    required this.pharmacyId,
    required this.productId,
    required this.systemQuantity,
    required this.actualQuantity,
    required this.difference,
    required this.notes,
    required this.adjusted,
    required this.adjustmentInvoiceId,
    required this.createdAt,
  });

  factory StocktakingRecordModel.fromMap(Map<String, dynamic> map) {
    return StocktakingRecordModel(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      pharmacyId: map['pharmacy_id'] as String,
      productId: map['product_id'] as String,
      systemQuantity: (map['system_quantity'] as num).toInt(),
      actualQuantity: (map['actual_quantity'] as num).toInt(),
      difference: (map['difference'] as num).toInt(),
      notes: map['notes'] as String?,
      adjusted: (map['adjusted'] as bool?) ?? false,
      adjustmentInvoiceId: map['adjustment_invoice_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}