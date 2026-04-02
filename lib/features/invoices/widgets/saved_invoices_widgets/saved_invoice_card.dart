import 'package:flutter/material.dart';
import 'package:pharmacy_manager/models/saved_invoice_model.dart';

class SavedInvoiceCard extends StatelessWidget {
  final SavedInvoiceModel invoice;
  final String typeLabel;
  final IconData icon;
  final String formattedDate;
  final VoidCallback onTap;

  const SavedInvoiceCard({
    super.key,
    required this.invoice,
    required this.typeLabel,
    required this.icon,
    required this.formattedDate,
    required this.onTap,
  });

  @override
  @override
Widget build(BuildContext context) {
  final showProfit = invoice.type == 'out' || invoice.type == 'return';
  final profitColor = invoice.profit < 0 ? Colors.red : Colors.green;

  return Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    typeLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Date: $formattedDate'),
                  const SizedBox(height: 8),
                  Text('Total Amount: ${invoice.totalAmount}'),
                  Text('Total Cost: ${invoice.totalCost}'),
                  if (showProfit)
                    Text(
                      'Profit: ${invoice.profit}',
                      style: TextStyle(color: profitColor),
                    ),
                  if (invoice.notes?.isNotEmpty == true) ...[
                    const SizedBox(height: 6),
                    Text('Notes: ${invoice.notes}'),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    ),
  );
}
}