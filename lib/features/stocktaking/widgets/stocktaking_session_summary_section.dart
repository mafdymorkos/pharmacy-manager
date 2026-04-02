import 'package:flutter/material.dart';
import 'package:pharmacy_manager/models/stocktaking_session_summary_model.dart';

class StocktakingSessionSummarySection extends StatelessWidget {
  final StocktakingSessionSummaryModel summary;

  const StocktakingSessionSummarySection({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final items = [
      _SummaryItem(
        title: 'Total Products',
        value: summary.totalProducts.toString(),
        icon: Icons.inventory_2_rounded,
      ),
      _SummaryItem(
        title: 'Counted',
        value: summary.counted.toString(),
        icon: Icons.fact_check_rounded,
      ),
      _SummaryItem(
        title: 'Match',
        value: summary.matched.toString(),
        icon: Icons.task_alt_rounded,
      ),
      _SummaryItem(
        title: 'Need Adjustment',
        value: summary.needAdjustment.toString(),
        icon: Icons.warning_amber_rounded,
      ),
    ];

    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.45,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return _SummaryCard(item: item);
      },
    );
  }
}

class _SummaryItem {
  final String title;
  final String value;
  final IconData icon;

  const _SummaryItem({
    required this.title,
    required this.value,
    required this.icon,
  });
}

class _SummaryCard extends StatelessWidget {
  final _SummaryItem item;

  const _SummaryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 1.4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, color: colorScheme.primary),
            ),
            const Spacer(),
            Text(
              item.title,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              item.value,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
