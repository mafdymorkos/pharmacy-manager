import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/error_mapper.dart';
import 'package:pharmacy_manager/data/batches/batch_remote_data_source.dart';
import 'package:pharmacy_manager/data/batches/batch_repository.dart';
import 'package:pharmacy_manager/domain/batches/allocate_from_batches_usecase.dart';
import 'package:pharmacy_manager/models/batch_model.dart';
import 'package:pharmacy_manager/providers/network/network_status_provider.dart';

/// ================= Remote =================
final batchRemoteDataSourceProvider = Provider<BatchRemoteDataSource>((ref) {
  return BatchRemoteDataSource();
});

/// ================= Repository =================
final batchRepositoryProvider = Provider<BatchRepository>((ref) {
  final remote = ref.read(batchRemoteDataSourceProvider);
  return BatchRepository(remote);
});

/// ================= Use Case =================
final allocateFromBatchesProvider = Provider<AllocateFromBatchesUseCase>((ref) {
  final repo = ref.read(batchRepositoryProvider);
  return AllocateFromBatchesUseCase(repo);
});

/// ================= Batches For Product =================
class ProductBatchesNotifier
    extends StateNotifier<AsyncValue<List<BatchModel>>> {
  final BatchRepository repo;
  final String productId;
  final String pharmacyId;

  ProductBatchesNotifier(
    this.repo, {
    required this.productId,
    required this.pharmacyId,
  }) : super(const AsyncValue.loading()) {
    loadBatches();
  }

  Future<void> loadBatches() async {
    try {
      final data = await repo.getProductBatches(
        productId: productId,
        pharmacyId: pharmacyId,
      );

      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<String?> togglePause(BatchModel batch) async {
    try {
      await repo.togglePause(batch.id, !batch.isPaused);

      final current = state.value ?? [];

      final updated =
          current.map((b) {
            if (b.id == batch.id) {
              return b.copyWith(isPaused: !b.isPaused);
            }
            return b;
          }).toList();

      state = AsyncValue.data(updated);
      return null;
    } catch (e) {
      return getErrorMessage(e);
    }
  }

  Future<String?> clearBatch({required String batchId}) async {
    try {
      await repo.clearBatchStock(batchId);
      await loadBatches();
      return null;
    } catch (e) {
      return getErrorMessage(e);
    }
  }
}

final productBatchesProvider = StateNotifierProvider.family<
  ProductBatchesNotifier,
  AsyncValue<List<BatchModel>>,
  ({String productId, String pharmacyId})
>((ref, params) {
  final repo = ref.read(batchRepositoryProvider);

  final notifier = ProductBatchesNotifier(
    repo,
    productId: params.productId,
    pharmacyId: params.pharmacyId,
  );

  ref.listen<AsyncValue<bool>>(networkStatusProvider, (previous, next) {
    final wasOffline = previous?.valueOrNull == false;
    final isOnline = next.valueOrNull == true;

    if (wasOffline && isOnline) {
      notifier.loadBatches();
    }
  });

  return notifier;
});
