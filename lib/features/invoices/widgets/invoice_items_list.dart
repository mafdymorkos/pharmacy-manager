import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_type.dart';
import 'package:pharmacy_manager/features/invoices/widgets/cards/adjustment_item_card.dart';
import 'package:pharmacy_manager/features/invoices/widgets/cards/purchase_item_card.dart';
import 'package:pharmacy_manager/features/invoices/widgets/cards/sale_item_card.dart';
import 'package:pharmacy_manager/features/invoices/widgets/cards/transfer_item_card.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';
import 'package:pharmacy_manager/providers/invoice_provider.dart';

class InvoiceItemsList extends ConsumerWidget {
  final InvoiceType type;
  final List<InvoiceItem> items;
  final double? defaultSellPrice;

  const InvoiceItemsList({
    super.key,
    required this.type,
    required this.items,
    required this.defaultSellPrice,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: Text("No items added yet")),
      );
    }

    final notifier = ref.read(invoiceProvider.notifier);

    switch (type) {
      case InvoiceType.purchase:
      case InvoiceType.returnInvoice:
        return Column(
          children: List.generate(items.length, (index) {
            final item = items[index];

            return PurchaseItemCard(
              item: item,
              onDelete: () => notifier.removeItem(index),
            );
          }),
        );

      case InvoiceType.adjustment:
        return Column(
          children: List.generate(items.length, (index) {
            final item = items[index];

            return AdjustmentItemCard(
              item: item,
              onDelete: () => notifier.removeItem(index),
            );
          }),
        );

      case InvoiceType.transfer:
        final grouped = notifier.groupByProduct(items);

        return Column(
          children:
              grouped.entries.map((entry) {
                final productItems = entry.value;
                final first = productItems.first;

                final totalQty = productItems.fold(
                  0,
                  (sum, e) => sum + e.quantity,
                );

                return TransferItemCard(
                  productName: first.productName,
                  totalQty: totalQty,
                  batches: productItems,
                  onDeleteBatch: (batch) {
                    final index = items.indexOf(batch);
                    if (index != -1) {
                      notifier.removeItem(index);
                    }
                  },
                );
              }).toList(),
        );

      case InvoiceType.sale:
        final grouped = notifier.groupByProduct(items);

        return Column(
          children:
              grouped.entries.map((entry) {
                final productItems = entry.value;
                final first = productItems.first;

                final totalQty = productItems.fold(
                  0,
                  (sum, e) => sum + e.quantity,
                );

                final totalProfit = productItems.fold(
                  0.0,
                  (sum, e) => sum + e.profit,
                );

                return SaleItemCard(
                  defaultSell: defaultSellPrice ?? 0,
                  productName: first.productName,
                  totalQty: totalQty,
                  sellPrice: first.sellPrice ?? 0,
                  totalProfit: totalProfit,
                  batches: productItems,
                  onDeleteBatch: (batch) {
                    final index = items.indexOf(batch);
                    if (index != -1) {
                      notifier.removeItem(index);
                    }
                  },
                );
              }).toList(),
        );
    }
  }
}
