import 'package:pharmacy_manager/domain/invoices/invoice_type.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';

class CompleteInvoiceRequest {
  final InvoiceType type;
  final String pharmacyId;
  final String? fromPharmacyId;
  final String? toPharmacyId;
  final String? notes;
  final List<InvoiceItem> items;

  const CompleteInvoiceRequest({
    required this.type,
    required this.pharmacyId,
    this.fromPharmacyId,
    this.toPharmacyId,
    this.notes,
    required this.items,
  });

  Map<String, dynamic> toRpcMap() {
    return {
      'p_type': _mapInvoiceType(type),
      'p_pharmacy_id': pharmacyId,
      'p_from_pharmacy_id': fromPharmacyId,
      'p_to_pharmacy_id': toPharmacyId,
      'p_notes': notes,
      'p_items': items.map((e) => _itemToMap(e)).toList(),
    };
  }

  Map<String, dynamic> _itemToMap(InvoiceItem e) {
    return {
      'product_id': e.productId,
      'product_name': e.productName,
      'company': e.company,
      'batch_id': e.batchId,
      'source_invoice_id': e.sourceInvoiceId,
      'source_invoice_item_id': e.sourceInvoiceItemId,
      'quantity': e.quantity,
      'cost_price': e.costPrice,
      'sell_price': e.sellPrice,
      'expiry_date': e.expiry?.toIso8601String(),
      'is_increase': e.isIncrease,
      'unit_price': _resolveUnitPrice(e),
      'line_total': _resolveLineTotal(e),
      'line_cost': _resolveLineCost(e),
      'line_profit': _resolveLineProfit(e),
    };
  }

  double _resolveLineCost(InvoiceItem e) {
    switch (type) {
      case InvoiceType.returnInvoice:
        return -e.totalCost;

      case InvoiceType.sale:
      case InvoiceType.purchase:
        return e.totalCost;

      case InvoiceType.transfer:
      case InvoiceType.adjustment:
        return 0;
    }
  }

  double _resolveLineProfit(InvoiceItem e) {
    switch (type) {
      case InvoiceType.sale:
        return e.profit;

      case InvoiceType.returnInvoice:
        return -e.profit;

      case InvoiceType.purchase:
      case InvoiceType.transfer:
      case InvoiceType.adjustment:
        return 0;
    }
  }

  double _resolveUnitPrice(InvoiceItem e) {
    switch (type) {
      case InvoiceType.sale:
        return e.sellPrice ?? 0;

      case InvoiceType.purchase:
      case InvoiceType.returnInvoice:
      case InvoiceType.transfer:
      case InvoiceType.adjustment:
        return e.costPrice ?? 0;
    }
  }

  double _resolveLineTotal(InvoiceItem e) {
    switch (type) {
      case InvoiceType.sale:
        return e.totalSell;

      case InvoiceType.returnInvoice:
        return -e.totalSell;

      case InvoiceType.purchase:
        return e.totalCost;

      case InvoiceType.transfer:
      case InvoiceType.adjustment:
        return 0;
    }
  }

  String _mapInvoiceType(InvoiceType type) {
    switch (type) {
      case InvoiceType.purchase:
        return 'in';
      case InvoiceType.sale:
        return 'out';
      case InvoiceType.transfer:
        return 'transfer';
      case InvoiceType.returnInvoice:
        return 'return';
      case InvoiceType.adjustment:
        return 'adjustment';
    }
  }
}
