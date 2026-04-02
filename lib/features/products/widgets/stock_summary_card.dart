import 'package:flutter/material.dart';
import '../../../core/widgets/info_card.dart';
import '../../../core/widgets/key_value_row.dart';

class StockSummaryCard extends StatelessWidget {
  final int total;
  final int reorderLevel;

  const StockSummaryCard({
    super.key,
    required this.total,
    required this.reorderLevel,
  });

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Stock Summary',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          KeyValueRow(label: 'Total Quantity', value: total.toString()),
          KeyValueRow(label: 'Reorder Level', value: reorderLevel.toString()),
        ],
      ),
    );
  }
}
