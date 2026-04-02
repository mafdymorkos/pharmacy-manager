class InvoiceItem {
  final String productId;
  final String productName;
  final String? batchId;
  final String? company;
  final bool? isIncrease;
  final String? sourceInvoiceId;
  final String? sourceInvoiceItemId;
  final String? id;
  final String? invoiceId;

  final int quantity;
  final double? costPrice;
  final double? sellPrice;
  final DateTime? expiry;

  const InvoiceItem({
    required this.productId,
    required this.productName,
    this.id,
    this.invoiceId,
    required this.quantity,
    this.batchId,
    this.costPrice,
    this.sellPrice,
    this.expiry,
    this.company,
    this.isIncrease,
    this.sourceInvoiceId,
    this.sourceInvoiceItemId,
  });

  InvoiceItem copyWith({
    String? productId,
    String? productName,
    String? sourceInvoiceId,
    String? sourceInvoiceItemId,
    String? id,
    String? invoiceId,
    int? quantity,
    double? sellPrice,
    double? costPrice,
    String? batchId,
    DateTime? expiry,
    String? company,
    bool? isIncrease,
  }) {
    return InvoiceItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      sourceInvoiceId: sourceInvoiceId ?? this.sourceInvoiceId,
      sourceInvoiceItemId: sourceInvoiceItemId ?? this.sourceInvoiceItemId,
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      quantity: quantity ?? this.quantity,
      sellPrice: sellPrice ?? this.sellPrice,
      costPrice: costPrice ?? this.costPrice,
      batchId: batchId ?? this.batchId,
      expiry: expiry ?? this.expiry,
      company: company ?? this.company,
      isIncrease: isIncrease ?? this.isIncrease,
    );
  }

  double get totalSell => quantity * (sellPrice ?? 0);

  double get totalCost => quantity * (costPrice ?? 0);

  double get profit {
    if (sellPrice == null || costPrice == null) return 0;
    return (sellPrice! - costPrice!) * quantity;
  }

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      productId: map['product_id'],
      productName: map['product_name'] ?? '',
      batchId: map['batch_id'],
      sourceInvoiceId: map['source_invoice_id'],
      sourceInvoiceItemId: map['source_invoice_item_id'],
      id: map['id'],
      invoiceId: map['invoice_id'],
      quantity: map['quantity'] ?? 0,
      costPrice: (map['cost_price'] as num?)?.toDouble(),
      sellPrice: (map['sell_price'] as num?)?.toDouble(),
      expiry:
          map['expiry_date'] == null
              ? null
              : DateTime.parse(map['expiry_date']),
      company: map['company'],
      isIncrease: map['is_increase'],
    );
  }
}
