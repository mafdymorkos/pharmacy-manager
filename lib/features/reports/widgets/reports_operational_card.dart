import 'package:flutter/material.dart';
import 'package:pharmacy_manager/core/widgets/info_card.dart';
import 'package:pharmacy_manager/features/reports/widgets/reports_states.dart';

class ReportsOperationalCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final int count;
  final Color accentColor;
  final String emptyText;
  final List<ReportsPreviewItem> previewItems;
  final VoidCallback onOpenPressed;

  const ReportsOperationalCard({
    super.key,
    required this.title,
    required this.icon,
    required this.count,
    required this.accentColor,
    required this.emptyText,
    required this.previewItems,
    required this.onOpenPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (previewItems.isEmpty)
            ReportsEmptyState(icon: icon, title: title, subtitle: emptyText)
          else
            Column(
              children: List.generate(previewItems.length, (index) {
                final item = previewItems[index];

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == previewItems.length - 1 ? 0 : 10,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        margin: const EdgeInsets.only(top: 6),
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.subtitle,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        item.trailing,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onOpenPressed,
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Open Products'),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsPreviewItem {
  final String title;
  final String subtitle;
  final String trailing;

  const ReportsPreviewItem({
    required this.title,
    required this.subtitle,
    required this.trailing,
  });
}
