import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/error_mapper.dart';
import 'package:pharmacy_manager/domain/invoices/add_item_usecase.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_state.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_type.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';

class InvoiceItemNotifier extends StateNotifier<InvoiceState> {
  InvoiceItemNotifier({required this.addItemUseCase})
    : super(const InvoiceState());

  void setType(InvoiceType type) {
    state = state.copyWith(type: type, items: []);
  }

  /// add product

  final AddItemUseCase addItemUseCase;

  Future<String?> addProduct({
    required String productId,
    required String productName,
    required int qty,
    double? sellPrice,
    double? costPrice,
    DateTime? expiry,
    bool? isIncrease,
    String? selectedBatchId,
  }) async {
    state = state.copyWith(isLoading: true);

    try {
      final fromPharmacyId = state.fromPharmacyId;

      if (fromPharmacyId == null) {
        throw Exception("fromPharmacy not selected");
      }

      final newItems = await addItemUseCase(
        type: state.type,
        productId: productId,
        productName: productName,
        qty: qty,
        fromPharmacyId: fromPharmacyId,
        toPharmacyId: state.toPharmacyId,
        sellPrice: sellPrice,
        costPrice: costPrice,
        expiry: expiry,
        isIncrease: isIncrease,
        selectedBatchId: selectedBatchId,
        existingItems: state.items,
      );

      state = state.copyWith(
        isLoading: false,
        items:
            _shouldMerge(state.type)
                ? _mergeItems(state.items, newItems)
                : [...state.items, ...newItems],
      );

      return null;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return getErrorMessage(e);
    }
  }

  bool _shouldMerge(InvoiceType type) {
    switch (type) {
      case InvoiceType.sale:
      case InvoiceType.transfer:
        return true;

      case InvoiceType.purchase:
      case InvoiceType.returnInvoice:
      case InvoiceType.adjustment:
        return false;
    }
  }

  List<InvoiceItem> _mergeItems(
    List<InvoiceItem> oldItems,
    List<InvoiceItem> newItems,
  ) {
    final map = {
      for (var item in oldItems)
        '${item.productId}_${item.batchId}_${item.sellPrice}': item,
    };

    for (var newItem in newItems) {
      final key =
          '${newItem.productId}_${newItem.batchId}_${newItem.sellPrice}';

      if (map.containsKey(key)) {
        final existing = map[key]!;

        map[key] = existing.copyWith(
          quantity: existing.quantity + newItem.quantity,
        );
      } else {
        map[key] = newItem;
      }
    }

    return map.values.toList();
  }

  Map<String, List<InvoiceItem>> groupByProduct(List<InvoiceItem> items) {
    final map = <String, List<InvoiceItem>>{};

    for (var item in items) {
      map.putIfAbsent(item.productId, () => []);
      map[item.productId]!.add(item);
    }

    return map;
  }

  void updateItem(InvoiceItem oldItem, InvoiceItem newItem) {
    final index = state.items.indexOf(oldItem);

    if (index == -1) return;

    final updated = [...state.items];
    updated[index] = newItem;

    state = state.copyWith(items: updated);
  }

  /// delete item
  void removeItem(int index) {
    final updated = [...state.items]..removeAt(index);
    state = state.copyWith(items: updated);
  }

  void startEditing(InvoiceItem item) {
    state = state.copyWith(editingItem: item);
  }

  void stopEditing() {
    state = state.copyWith(editingItem: null);
  }

  void updateQuantity(int index, int qty) {
    final updated = [...state.items];

    updated[index] = updated[index].copyWith(quantity: qty);

    state = state.copyWith(items: updated);
  }

  void setToPharmacy(String pharmacyId) {
    state = state.copyWith(toPharmacyId: pharmacyId);
  }

  void setFromPharmacy(String pharmacyId) {
    state = state.copyWith(fromPharmacyId: pharmacyId);
  }

  /// clear invoice
  void clear() {
    state = InvoiceState(type: state.type);
  }

  String? validatePurchase(InvoiceItem item) {
    if (item.productId.isEmpty) {
      return "Choose product";
    }

    if (item.quantity <= 0) {
      return "Quantity must be greater than 0";
    }

    if (item.costPrice == null || item.costPrice! <= 0) {
      return "Enter valid cost price";
    }

    if (item.expiry == null) {
      return "Select expiry date";
    }

    return null;
  }
}
