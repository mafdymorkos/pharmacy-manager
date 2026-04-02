import 'package:pharmacy_manager/models/stocktaking_row_view_model.dart';

class StocktakingSessionSummaryModel {
  final int totalProducts;
  final int counted;
  final int matched;
  final int needAdjustment;

  const StocktakingSessionSummaryModel({
    required this.totalProducts,
    required this.counted,
    required this.matched,
    required this.needAdjustment,
  });

  factory StocktakingSessionSummaryModel.fromRows(
    List<StocktakingRowViewModel> rows,
  ) {
    int counted = 0;
    int matched = 0;
    int needAdjustment = 0;

    for (final row in rows) {
      if (row.isCounted) counted++;
      if (row.isMatch) matched++;
      if (row.needsAdjustment) needAdjustment++;
    }

    return StocktakingSessionSummaryModel(
      totalProducts: rows.length,
      counted: counted,
      matched: matched,
      needAdjustment: needAdjustment,
    );
  }
}