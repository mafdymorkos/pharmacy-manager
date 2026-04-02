import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/app_exception.dart';
import 'package:pharmacy_manager/data/reports/reports_remote_data_source.dart';
import 'package:pharmacy_manager/data/reports/reports_repository.dart';
import 'package:pharmacy_manager/models/report_query_model.dart';
import 'package:pharmacy_manager/models/report_summary_model.dart';
import 'package:pharmacy_manager/models/top_selling_product_model.dart';
import 'package:pharmacy_manager/providers/network/network_status_provider.dart'
    show networkStatusProvider;

final reportsRemoteDataSourceProvider = Provider<ReportsRemoteDataSource>((
  ref,
) {
  return ReportsRemoteDataSource();
});

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  final remote = ref.watch(reportsRemoteDataSourceProvider);
  return ReportsRepository(remote);
});

final reportSummaryProvider =
    FutureProvider.family<ReportSummaryModel, ReportQueryModel>((
      ref,
      query,
    ) async {
      final isOnline = ref.watch(networkStatusProvider).valueOrNull;

      if (isOnline == false) {
        throw const NetworkException();
      }

      final repo = ref.watch(reportsRepositoryProvider);
      return repo.getSummary(query);
    });

final topSellingProductsProvider =
    FutureProvider.family<List<TopSellingProductModel>, ReportQueryModel>((
      ref,
      query,
    ) async {
      final isOnline = ref.watch(networkStatusProvider).valueOrNull;

      if (isOnline == false) {
        throw const NetworkException();
      }

      final repo = ref.watch(reportsRepositoryProvider);
      return repo.getTopSellingProducts(query);
    });
