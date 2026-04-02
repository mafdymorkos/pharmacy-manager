import 'package:flutter/material.dart';
import 'package:pharmacy_manager/models/report_summary_model.dart';

class ReportsSummarySection extends StatelessWidget {
  final ReportSummaryModel summary;
  final String Function(double) money;

  const ReportsSummarySection({
    super.key,
    required this.summary,
    required this.money,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      ReportsMetricData(
        title: 'Total Sales',
        value: money(summary.totalSales),
        icon: Icons.point_of_sale_rounded,
      ),
      ReportsMetricData(
        title: 'Total Purchases',
        value: money(summary.totalPurchases),
        icon: Icons.shopping_bag_rounded,
      ),
      ReportsMetricData(
        title: 'Total Profit',
        value: money(summary.totalProfit),
        icon: Icons.trending_up_rounded,
      ),
      ReportsMetricData(
        title: 'Invoice Count',
        value: summary.invoiceCount.toString(),
        icon: Icons.receipt_long_rounded,
      ),
      ReportsMetricData(
        title: 'Inventory Value',
        value: money(summary.inventoryValue),
        icon: Icons.inventory_2_rounded,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        final crossAxisCount = isWide ? 3 : 2;

        return GridView.builder(
          itemCount: items.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
          ),
          itemBuilder: (context, index) {
            return ReportsMetricCard(item: items[index]);
          },
        );
      },
    );
  }
}

class ReportsMetricData {
  final String title;
  final String value;
  final IconData icon;

  const ReportsMetricData({
    required this.title,
    required this.value,
    required this.icon,
  });
}

class ReportsMetricCard extends StatelessWidget {
  final ReportsMetricData item;

  const ReportsMetricCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                fontSize: 13,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
