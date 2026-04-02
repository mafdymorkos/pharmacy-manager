import 'package:pharmacy_manager/domain/invoices/invoice_type.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';

const _sentinel = Object();

class InvoiceState {
  final List<InvoiceItem> items;
  final InvoiceType type;
  final bool isLoading;

  final String? fromPharmacyId;
  final String? toPharmacyId;
  final InvoiceItem? editingItem;

  const InvoiceState({
    this.items = const [],
    this.type = InvoiceType.sale,
    this.isLoading = false,
    this.fromPharmacyId,
    this.toPharmacyId,
    this.editingItem,
  });

  double get total {
    switch (type) {
      case InvoiceType.purchase:
        return items.fold(0, (sum, e) => sum + e.totalCost);

      case InvoiceType.returnInvoice:
        return -items.fold<double>(0, (sum, e) => sum + e.totalSell);

      case InvoiceType.sale:
        return items.fold(0, (sum, e) => sum + e.totalSell);

      case InvoiceType.transfer:
      case InvoiceType.adjustment:
        return 0;
    }
  }

  int get totalQty => items.fold(0, (sum, e) => sum + e.quantity);

  double get totalProfit {
    switch (type) {
      case InvoiceType.sale:
        return items.fold(0, (sum, e) => sum + e.profit);

      case InvoiceType.returnInvoice:
        return -items.fold<double>(0, (sum, e) => sum + e.profit);

      case InvoiceType.purchase:
      case InvoiceType.transfer:
      case InvoiceType.adjustment:
        return 0;
    }
  }

  InvoiceState copyWith({
    List<InvoiceItem>? items,
    InvoiceType? type,
    bool? isLoading,
    Object? fromPharmacyId = _sentinel,
    Object? toPharmacyId = _sentinel,
    Object? editingItem = _sentinel,
  }) {
    return InvoiceState(
      items: items ?? this.items,
      type: type ?? this.type,
      isLoading: isLoading ?? this.isLoading,
      fromPharmacyId:
          identical(fromPharmacyId, _sentinel)
              ? this.fromPharmacyId
              : fromPharmacyId as String?,
      toPharmacyId:
          identical(toPharmacyId, _sentinel)
              ? this.toPharmacyId
              : toPharmacyId as String?,
      editingItem:
          identical(editingItem, _sentinel)
              ? this.editingItem
              : editingItem as InvoiceItem?,
    );
  }
}
