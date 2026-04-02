class BatchAllocation {
  final String batchId;
  final int quantity;
  final double costPrice;
  final DateTime expiryDate;

  BatchAllocation({
    required this.batchId,
    required this.quantity,
    required this.costPrice,
    required this.expiryDate,
  });
}
