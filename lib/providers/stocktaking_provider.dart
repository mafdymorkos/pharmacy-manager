import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/app_exception.dart';
import 'package:pharmacy_manager/data/stocktaking/stocktaking_remote_data_source.dart';
import 'package:pharmacy_manager/data/stocktaking/stocktaking_repository.dart';
import 'package:pharmacy_manager/models/stocktaking_history_item_model.dart';
import 'package:pharmacy_manager/models/stocktaking_record_model.dart';
import 'package:pharmacy_manager/models/stocktaking_session_model.dart';
import 'package:pharmacy_manager/providers/network/network_status_provider.dart' show networkStatusProvider;

final stocktakingRemoteDataSourceProvider =
    Provider<StocktakingRemoteDataSource>((ref) {
  return StocktakingRemoteDataSource();
});

final stocktakingRepositoryProvider = Provider<StocktakingRepository>((ref) {
  final remote = ref.watch(stocktakingRemoteDataSourceProvider);
  return StocktakingRepository(remote);
});

final stocktakingSessionsProvider =
    FutureProvider.family<List<StocktakingHistoryItemModel>, String>((ref, pharmacyId) {
  final isOnline = ref.watch(networkStatusProvider).valueOrNull;

  if (isOnline == false) {
    throw const NetworkException();
  }
  
  final repo = ref.watch(stocktakingRepositoryProvider);
  return repo.getSessionsByPharmacy(pharmacyId);
});

final stocktakingSessionProvider =
    FutureProvider.family<StocktakingSessionModel, String>((ref, sessionId) {
  final isOnline = ref.watch(networkStatusProvider).valueOrNull;

  if (isOnline == false) {
    throw const NetworkException();
  }
  
  final repo = ref.watch(stocktakingRepositoryProvider);
  return repo.getSessionById(sessionId);
});

final stocktakingSessionRecordsProvider =
    FutureProvider.family<List<StocktakingRecordModel>, String>((ref, sessionId) {
  final isOnline = ref.watch(networkStatusProvider).valueOrNull;

  if (isOnline == false) {
    throw const NetworkException();
  }
  
  final repo = ref.watch(stocktakingRepositoryProvider);
  return repo.getRecordsBySession(sessionId);
});