import 'package:pharmacy_manager/data/reports/reports_remote_data_source.dart';
import 'package:pharmacy_manager/models/report_query_model.dart';
import 'package:pharmacy_manager/models/report_summary_model.dart';
import 'package:pharmacy_manager/models/top_selling_product_model.dart';

class ReportsRepository {
  final ReportsRemoteDataSource remote;

  ReportsRepository(this.remote);

  Future<ReportSummaryModel> getSummary(ReportQueryModel query) {
    return remote.getSummary(queryModel: query);
  }

  Future<List<TopSellingProductModel>> getTopSellingProducts(
    ReportQueryModel query,
  ) {
    return remote.getTopSellingProducts(queryModel: query);
  }
}