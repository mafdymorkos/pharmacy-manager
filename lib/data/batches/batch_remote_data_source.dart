import 'package:pharmacy_manager/core/errors/run_app_guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pharmacy_manager/models/batch_model.dart';

class BatchRemoteDataSource {
  final SupabaseClient _client = Supabase.instance.client;

  // ================= Get Batches For Product =================
  Future<List<BatchModel>> getProductBatches({
    required String productId,
    required String pharmacyId,
  }) {
    return runAppGuard(() async {
      final response = await _client
          .from('product_batches')
          .select()
          .eq('product_id', productId)
          .eq('pharmacy_id', pharmacyId)
          .order('expiry_date', ascending: true); // FEFO ✅

      return (response as List).map((e) => BatchModel.fromMap(e)).toList();
    });
  }

  // ================= Add Batch =================
  Future<void> addBatch(BatchModel batch, String pharmacyId) {
    return runAppGuard(() async {
      await _client.from('product_batches').insert({
        'product_id': batch.productId,
        'pharmacy_id': pharmacyId,
        'expiry_date': batch.expiryDate.toIso8601String(),
        'cost_price': batch.costPrice,
        'quantity': batch.quantity,
        'is_paused': batch.isPaused,
      });
    });
  }

  // ================= Update Batch =================
  Future<void> updateBatch(BatchModel batch) {
    return runAppGuard(() async {
      await _client
          .from('product_batches')
          .update({
            'expiry_date': batch.expiryDate.toIso8601String(),
            'cost_price': batch.costPrice,
            'quantity': batch.quantity,
          })
          .eq('id', batch.id);
    });
  }

  // ================= Delete Batch =================
  Future<void> clearBatchStock(String batchId) {
    return runAppGuard(() async {
      await _client
          .from('product_batches')
          .update({'quantity': 0})
          .eq('id', batchId);
    });
  }

  Future<void> togglePause(String batchId, bool isPaused) {
    return runAppGuard(() async {
      await _client
          .from('product_batches')
          .update({'is_paused': isPaused})
          .eq('id', batchId);
    });
  }
}
