import 'package:flutter/material.dart';

class SavedInvoicesDateRangeCard extends StatelessWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final Future<void> Function() onPickStartDate;
  final Future<void> Function() onPickEndDate;
  final VoidCallback onClear;
  final String Function(DateTime) formatDate;

  const SavedInvoicesDateRangeCard({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onPickStartDate,
    required this.onPickEndDate,
    required this.onClear,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Date Range',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onPickStartDate,
                  icon: const Icon(Icons.date_range),
                  label: Text(
                    startDate == null
                        ? 'From'
                        : 'From: ${formatDate(startDate!)}',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onPickEndDate,
                  icon: const Icon(Icons.event),
                  label: Text(
                    endDate == null ? 'To' : 'To: ${formatDate(endDate!)}',
                  ),
                ),
                TextButton.icon(
                  onPressed: onClear,
                  icon: const Icon(Icons.clear),
                  label: const Text('Clear'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}