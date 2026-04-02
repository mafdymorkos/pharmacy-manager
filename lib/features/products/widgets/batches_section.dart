import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/providers/batch_provider.dart';
import 'package:pharmacy_manager/providers/product_stock_provider.dart';
import 'batch_list_item.dart';
import 'package:pharmacy_manager/models/batch_model.dart';

class BatchesSection extends ConsumerWidget {
  final List<BatchModel> batches;
  final String pharmacyId;

  const BatchesSection({
    super.key,
    required this.batches,
    required this.pharmacyId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Batches', style: Theme.of(context).textTheme.titleLarge),

        const SizedBox(height: 8),

        ...batches.map((b) {
          final isExpired = b.expiryDate.isBefore(now);

          final expiringSoon =
              !isExpired && b.expiryDate.difference(now).inDays < 60;

          final isOutOfStock = b.quantity <= 0;

          final isPaused = b.isPaused;

          return BatchListItem(
            batch: b,
            expiry: b.expiryDate,
            quantity: b.quantity.toDouble(),
            cost: b.costPrice,
            expiringSoon: expiringSoon,
            isExpired: isExpired,
            isOutOfStock: isOutOfStock,
            isPaused: isPaused,
            onTogglePause: (value) async {
              final error = await ref
                  .read(
                    productBatchesProvider((
                      productId: b.productId,
                      pharmacyId: pharmacyId,
                    )).notifier,
                  )
                  .togglePause(b);

              if (error != null) {
                if (context.mounted) {
                  showAppErrorSnackBar(context, error);
                }
                return;
              }

              ref.invalidate(
                productStockProvider((
                  productId: b.productId,
                  pharmacyId: pharmacyId,
                )),
              );

              if (context.mounted) {
                showAppSuccessSnackBar(
                  context,
                  b.isPaused ? 'Batch resumed' : 'Batch paused',
                );
              }
            },
            onClearBatch: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder:
                    (_) => AlertDialog(
                      title: const Text('Clear Batch'),
                      content: const Text(
                        'Are you sure you want to set this batch quantity to 0?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(
                            'Clear',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
              );

              if (confirm != true) return;

              final error = await ref
                  .read(
                    productBatchesProvider((
                      productId: b.productId,
                      pharmacyId: pharmacyId,
                    )).notifier,
                  )
                  .clearBatch(batchId: b.id);

              if (error != null) {
                if (context.mounted) {
                  showAppErrorSnackBar(context, error);
                }
                return;
              }

              ref.invalidate(
                productStockProvider((
                  productId: b.productId,
                  pharmacyId: pharmacyId,
                )),
              );

              if (context.mounted) {
                showAppSuccessSnackBar(context, 'Batch cleared');
              }
            },
          );
        }),
      ],
    );
  }
}
