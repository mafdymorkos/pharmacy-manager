class StocktakingSessionModel {
  final String id;
  final String pharmacyId;
  final String? notes;
  final String status;
  final DateTime createdAt;
  final DateTime? completedAt;

  const StocktakingSessionModel({
    required this.id,
    required this.pharmacyId,
    required this.notes,
    required this.status,
    required this.createdAt,
    required this.completedAt,
  });

  bool get isOpen => status == 'open';
  bool get isCompleted => status == 'completed';

  factory StocktakingSessionModel.fromMap(Map<String, dynamic> map) {
    return StocktakingSessionModel(
      id: map['id'] as String,
      pharmacyId: map['pharmacy_id'] as String,
      notes: map['notes'] as String?,
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      completedAt: map['completed_at'] == null
          ? null
          : DateTime.parse(map['completed_at'] as String),
    );
  }
}