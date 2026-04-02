class InvoiceProductSearchModel {
  final String id;
  final String name;
  final String company;
  final double sellPrice;
  final int availableQty;
  final int pausedQty;
  final int expiredQty;

  InvoiceProductSearchModel({
    required this.id,
    required this.name,
    required this.company,
    required this.sellPrice,
    required this.availableQty,
    required this.pausedQty,
    required this.expiredQty,
  });
}
