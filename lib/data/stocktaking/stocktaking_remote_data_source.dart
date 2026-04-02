import 'package:pharmacy_manager/core/errors/run_app_guard.dart';
import 'package:pharmacy_manager/core/supabase/supabase_client.dart';
import 'package:pharmacy_manager/models/stocktaking_history_item_model.dart';
import 'package:pharmacy_manager/models/stocktaking_record_model.dart';
import 'package:pharmacy_manager/models/stocktaking_session_model.dart';

class StocktakingRemoteDataSource {
  final _client = SupabaseConfig.client;

  Future<StocktakingSessionModel?> getOpenSession(String pharmacyId) {
    return runAppGuard(() async {
      final result = await _client
          .from('stocktaking_sessions')
          .select()
          .eq('pharmacy_id', pharmacyId)
          .eq('status', 'open')
          .order('created_at', ascending: false)
          .limit(1);

      if ((result as List).isEmpty) return null;

      return StocktakingSessionModel.fromMap(result.first);
    });
  }

  Future<StocktakingSessionModel> createSession({
    required String pharmacyId,
    String? notes,
  }) {
    return runAppGuard(() async {
      final result =
          await _client
              .from('stocktaking_sessions')
              .insert({
                'pharmacy_id': pharmacyId,
                'notes': notes,
                'status': 'open',
              })
              .select()
              .single();

      return StocktakingSessionModel.fromMap(result);
    });
  }

  Future<List<StocktakingHistoryItemModel>> getSessionsByPharmacy(
    String pharmacyId,
  ) {
    return runAppGuard(() async {
      final result = await _client
          .from('stocktaking_sessions')
          .select(
            'id, pharmacy_id, notes, status, created_at, completed_at, stocktaking(difference, adjusted)',
          )
          .eq('pharmacy_id', pharmacyId)
          .order('created_at', ascending: false);

      return (result as List)
          .map(
            (e) =>
                StocktakingHistoryItemModel.fromMap(e as Map<String, dynamic>),
          )
          .toList();
    });
  }

  Future<StocktakingSessionModel> getSessionById(String sessionId) {
    return runAppGuard(() async {
      final result =
          await _client
              .from('stocktaking_sessions')
              .select()
              .eq('id', sessionId)
              .single();

      return StocktakingSessionModel.fromMap(result);
    });
  }

  Future<List<StocktakingRecordModel>> getRecordsBySession(String sessionId) {
    return runAppGuard(() async {
      final result = await _client
          .from('stocktaking')
          .select()
          .eq('session_id', sessionId)
          .order('created_at', ascending: true);

      return (result as List)
          .map((e) => StocktakingRecordModel.fromMap(e as Map<String, dynamic>))
          .toList();
    });
  }

  Future<StocktakingRecordModel> upsertCount({
    required String sessionId,
    required String pharmacyId,
    required String productId,
    required int systemQuantity,
    required int actualQuantity,
    String? notes,
  }) {
    return runAppGuard(() async {
      final existing =
          await _client
              .from('stocktaking')
              .select('id, adjusted')
              .eq('session_id', sessionId)
              .eq('product_id', productId)
              .maybeSingle();

      if (existing != null && existing['adjusted'] == true) {
        throw Exception('لا يمكن تعديل منتج تم تطبيق adjustment عليه');
      }

      final difference = actualQuantity - systemQuantity;

      final result =
          await _client
              .from('stocktaking')
              .upsert({
                'session_id': sessionId,
                'pharmacy_id': pharmacyId,
                'product_id': productId,
                'system_quantity': systemQuantity,
                'actual_quantity': actualQuantity,
                'difference': difference,
                'notes': notes,
                'adjusted': false,
                'adjustment_invoice_id': null,
              }, onConflict: 'session_id,product_id')
              .select()
              .single();

      return StocktakingRecordModel.fromMap(result);
    });
  }

  Future<void> markRecordAdjusted({
    required String recordId,
    required String adjustmentInvoiceId,
  }) {
    return runAppGuard(() async {
      await _client
          .from('stocktaking')
          .update({
            'adjusted': true,
            'adjustment_invoice_id': adjustmentInvoiceId,
          })
          .eq('id', recordId);
    });
  }

  Future<void> completeSession(String sessionId) {
    return runAppGuard(() async {
      await _client
          .from('stocktaking_sessions')
          .update({
            'status': 'completed',
            'completed_at': DateTime.now().toIso8601String(),
          })
          .eq('id', sessionId);
    });
  }
}
