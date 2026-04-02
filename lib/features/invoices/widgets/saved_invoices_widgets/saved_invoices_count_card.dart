import 'package:flutter/material.dart';

class SavedInvoicesCountCard extends StatelessWidget {
  final int visibleCount;
  final int totalCount;

  const SavedInvoicesCountCard({
    super.key,
    required this.visibleCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Visible Invoices: $visibleCount',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('Total: $totalCount'),
          ],
        ),
      ),
    );
  }
}