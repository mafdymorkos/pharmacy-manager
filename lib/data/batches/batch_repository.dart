import 'package:pharmacy_manager/data/batches/batch_remote_data_source.dart';
import 'package:pharmacy_manager/models/batch_model.dart';

class BatchRepository {
  final BatchRemoteDataSource _remote;

  BatchRepository(this._remote);

  // ================= Get Batches =================
  Future<List<BatchModel>> getProductBatches({
    required String productId,
    required String pharmacyId,
  }) {
    return _remote.getProductBatches(
      productId: productId,
      pharmacyId: pharmacyId,
    );
  }

  // ================= Add =================
  Future<void> addBatch(BatchModel batch, String pharmacyId) {
    return _remote.addBatch(batch, pharmacyId);
  }

  // ================= Update =================
  Future<void> updateBatch(BatchModel batch) {
    return _remote.updateBatch(batch);
  }

  // ================= Delete =================
  Future<void> clearBatchStock(String id) {
    return _remote.clearBatchStock(id);
  }

  Future<void> togglePause(String id, bool paused) {
    return _remote.togglePause(id, paused);
  }
}
