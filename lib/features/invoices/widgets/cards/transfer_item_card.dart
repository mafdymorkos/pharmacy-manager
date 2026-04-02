import 'package:flutter/material.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';

class TransferItemCard extends StatelessWidget {
  final String productName;
  final int totalQty;
  final List<InvoiceItem> batches;
  final Function(InvoiceItem batch)? onDeleteBatch;

  const TransferItemCard({
    super.key,
    required this.productName,
    required this.totalQty,
    required this.batches,
    this.onDeleteBatch,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              productName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text('Total Qty: $totalQty'),
            const SizedBox(height: 10),
            const Divider(),
            ...batches.map(
              (batch) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Qty: ${batch.quantity}'),
                          if (batch.batchId != null)
                            Text('Batch: ${batch.batchId}'),
                          if (batch.expiry != null)
                            Text('Exp: ${_formatDate(batch.expiry)}'),
                          if (batch.costPrice != null)
                            Text('Cost: ${batch.costPrice}'),
                        ],
                      ),
                    ),
                    if (onDeleteBatch != null)
                      IconButton(
                        onPressed: () => onDeleteBatch!(batch),
                        icon: const Icon(Icons.delete),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}