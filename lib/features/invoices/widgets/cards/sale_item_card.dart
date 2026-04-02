import 'package:flutter/material.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';

class SaleItemCard extends StatelessWidget {
  final double? defaultSell;
  final String productName;
  final int totalQty;
  final double sellPrice;
  final double totalProfit;
  final List<InvoiceItem> batches;
  final Function(InvoiceItem) onDeleteBatch;

  const SaleItemCard({
    super.key,
    required this.defaultSell,
    required this.productName,
    required this.totalQty,
    required this.sellPrice,
    required this.totalProfit,
    required this.batches,
    required this.onDeleteBatch,
  });

  @override
  Widget build(BuildContext context) {
    final totalQty = batches.fold(0, (sum, e) => sum + e.quantity);

    final totalProfit = batches.fold(0.0, (sum, e) => sum + e.profit);

    final totalSellPrice = batches.fold(
      0.0,
      (sum, e) => sum + (e.sellPrice ?? 0) * e.quantity,
    );

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header
            Text(
              productName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text("Total Qty: $totalQty"),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Default Unit Sell Price: ${defaultSell ?? 0} EGP"),
                Text(
                  "Total Sell price ${totalSellPrice.toStringAsFixed(2)} EGP",
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Text("Total Profit: ${totalProfit.toStringAsFixed(2)} EGP"),

            const Divider(height: 20),

            /// Batches
            Column(
              children:
                  batches
                      .map(
                        (batch) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  "Qty: ${batch.quantity}",
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  "Exp: ${batch.expiry != null ? "${batch.expiry!.day}/${batch.expiry!.month}/${batch.expiry!.year}" : "_"}",
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  "Sell Price: ${batch.sellPrice?.toStringAsFixed(2) ?? 0} EGP",
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  "Cost: ${batch.costPrice ?? 0} EGP",
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  "Profit: ${batch.profit.toStringAsFixed(2)} EGP",
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => onDeleteBatch(batch),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 20),
                            ],
                          ),
                        ),
                      )
                      .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
