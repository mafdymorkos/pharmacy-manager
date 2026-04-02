import 'package:flutter/material.dart';
import 'package:pharmacy_manager/core/widgets/info_card.dart';
import 'package:pharmacy_manager/features/reports/widgets/reports_states.dart';
import 'package:pharmacy_manager/models/top_selling_product_model.dart';

class ReportsTopSellingSection extends StatelessWidget {
  final List<TopSellingProductModel> items;
  final String Function(double) money;
  final ColorScheme colorScheme;

  const ReportsTopSellingSection({
    super.key,
    required this.items,
    required this.money,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child:
          items.isEmpty
              ? const ReportsEmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'No sales data',
                subtitle: 'There are no saved sales in this period.',
              )
              : Column(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final rank = index + 1;

                  return Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(
                                alpha: 0.10,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '$rank',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${item.company ?? 'No company'} • Qty ${item.quantitySold}',
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                money(item.totalSales),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Profit ${money(item.totalProfit)}',
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (index != items.length - 1) ...[
                        const SizedBox(height: 12),
                        Divider(color: Colors.grey[300]),
                        const SizedBox(height: 12),
                      ],
                    ],
                  );
                }),
              ),
    );
  }
}
