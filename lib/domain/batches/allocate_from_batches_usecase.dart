import 'dart:math';

import 'package:pharmacy_manager/models/invoice_item_model.dart';

import '../../data/batches/batch_repository.dart';
import 'batch_allocation.dart';

class AllocateFromBatchesUseCase {
  final BatchRepository repository;

  AllocateFromBatchesUseCase(this.repository);

  Future<List<BatchAllocation>> call({
    required String productId,
    required String pharmacyId,
    required int requiredQty,
    required List<InvoiceItem> reservedItems,
  }) async {
    // 1. هات batches
    final batches = await repository.getProductBatches(
      productId: productId,
      pharmacyId: pharmacyId,
    );

    int remaining = requiredQty;

    final result = <BatchAllocation>[];
    batches.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    final reservedMap = <String, int>{};

    for (final item in reservedItems.where((e) => e.batchId != null)) {
      reservedMap.update(
        item.batchId!,
        (value) => value + item.quantity,
        ifAbsent: () => item.quantity,
      );
    }
    // 2. loop (FEFO)
    for (final batch in batches) {
      if (remaining == 0) break;
      final reserved = reservedMap[batch.id] ?? 0;
      final available = batch.quantity - reserved;
      // skip paused or empty
      final today = DateTime.now();
      if (batch.isPaused ||
          batch.expiryDate.isBefore(today) ||
          available <= 0) {
        continue;
      }

      final take = min(available, remaining);

      result.add(
        BatchAllocation(
          batchId: batch.id,
          quantity: take,
          costPrice: batch.costPrice,
          expiryDate: batch.expiryDate,
        ),
      );

      remaining -= take;
    }

    // 3. validation
    if (remaining > 0) {
      throw Exception("الكمية غير متوفرة");
    }

    return result;
  }
}
