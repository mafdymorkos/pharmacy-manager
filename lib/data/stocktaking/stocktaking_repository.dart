import 'package:pharmacy_manager/data/stocktaking/stocktaking_remote_data_source.dart';
import 'package:pharmacy_manager/models/stocktaking_history_item_model.dart';
import 'package:pharmacy_manager/models/stocktaking_record_model.dart';
import 'package:pharmacy_manager/models/stocktaking_session_model.dart';

class StocktakingRepository {
  final StocktakingRemoteDataSource remote;

  StocktakingRepository(this.remote);

  Future<StocktakingSessionModel> getOrCreateOpenSession({
    required String pharmacyId,
    String? notes,
  }) async {
    final existing = await remote.getOpenSession(pharmacyId);
    if (existing != null) return existing;

    return remote.createSession(
      pharmacyId: pharmacyId,
      notes: notes,
    );
  }

  Future<List<StocktakingHistoryItemModel>> getSessionsByPharmacy(
    String pharmacyId,
  ) {
    return remote.getSessionsByPharmacy(pharmacyId);
  }

  Future<StocktakingSessionModel> getSessionById(String sessionId) {
    return remote.getSessionById(sessionId);
  }

  Future<List<StocktakingRecordModel>> getRecordsBySession(String sessionId) {
    return remote.getRecordsBySession(sessionId);
  }

  Future<StocktakingRecordModel> upsertCount({
    required String sessionId,
    required String pharmacyId,
    required String productId,
    required int systemQuantity,
    required int actualQuantity,
    String? notes,
  }) {
    return remote.upsertCount(
      sessionId: sessionId,
      pharmacyId: pharmacyId,
      productId: productId,
      systemQuantity: systemQuantity,
      actualQuantity: actualQuantity,
      notes: notes,
    );
  }

  Future<void> markRecordAdjusted({
    required String recordId,
    required String adjustmentInvoiceId,
  }) {
    return remote.markRecordAdjusted(
      recordId: recordId,
      adjustmentInvoiceId: adjustmentInvoiceId,
    );
  }

  Future<void> completeSession(String sessionId) {
    return remote.completeSession(sessionId);
  }
}