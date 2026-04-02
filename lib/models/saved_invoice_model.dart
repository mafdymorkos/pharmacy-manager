class SavedInvoiceModel {
  final String id;
  final String pharmacyId;
  final String type;
  final String? fromPharmacyId;
  final String? toPharmacyId;
  final double totalAmount;
  final double totalCost;
  final double profit;
  final String? notes;
  final DateTime createdAt;

  const SavedInvoiceModel({
    required this.id,
    required this.pharmacyId,
    required this.type,
    this.fromPharmacyId,
    this.toPharmacyId,
    required this.totalAmount,
    required this.totalCost,
    required this.profit,
    this.notes,
    required this.createdAt,
  });

  factory SavedInvoiceModel.fromMap(Map<String, dynamic> map) {
    return SavedInvoiceModel(
      id: map['id'],
      pharmacyId: map['pharmacy_id'],
      type: map['type'],
      fromPharmacyId: map['from_pharmacy_id'],
      toPharmacyId: map['to_pharmacy_id'],
      totalAmount: (map['total_amount'] as num?)?.toDouble() ?? 0,
      totalCost: (map['total_cost'] as num?)?.toDouble() ?? 0,
      profit: (map['profit'] as num?)?.toDouble() ?? 0,
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}