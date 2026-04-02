import 'package:flutter/material.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';

class AdjustmentItemCard extends StatelessWidget {
  final InvoiceItem item;
  final VoidCallback? onDelete;

  const AdjustmentItemCard({
    super.key,
    required this.item,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIn = item.isIncrease == true;

    return Card(
      child: ListTile(
        title: Text(item.productName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isIn ? 'Adjustment: In' : 'Adjustment: Out'),
            Text('Qty: ${item.quantity}'),
            if (isIn && item.costPrice != null) Text('Cost: ${item.costPrice}'),
            if (isIn && item.expiry != null)
              Text(
                'Exp: ${item.expiry!.year}-${item.expiry!.month.toString().padLeft(2, '0')}-${item.expiry!.day.toString().padLeft(2, '0')}',
              ),
            if (!isIn && item.batchId != null) Text('Batch: ${item.batchId}'),
          ],
        ),
        trailing: onDelete == null
            ? null
            : IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete),
              ),
      ),
    );
  }
}