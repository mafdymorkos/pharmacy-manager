import 'package:pharmacy_manager/models/stocktaking_session_model.dart';

class StocktakingHistoryItemModel {
  final StocktakingSessionModel session;
  final int countedProducts;
  final int differenceCount;
  final int adjustedCount;

  const StocktakingHistoryItemModel({
    required this.session,
    required this.countedProducts,
    required this.differenceCount,
    required this.adjustedCount,
  });

  factory StocktakingHistoryItemModel.fromMap(Map<String, dynamic> map) {
    final session = StocktakingSessionModel.fromMap(map);
    final rows = (map['stocktaking'] as List?) ?? const [];

    int countedProducts = rows.length;
    int differenceCount = 0;
    int adjustedCount = 0;

    for (final row in rows) {
      final item = row as Map<String, dynamic>;
      final difference = (item['difference'] as num?)?.toInt() ?? 0;
      final adjusted = (item['adjusted'] as bool?) ?? false;

      if (difference != 0) differenceCount++;
      if (adjusted) adjustedCount++;
    }

    return StocktakingHistoryItemModel(
      session: session,
      countedProducts: countedProducts,
      differenceCount: differenceCount,
      adjustedCount: adjustedCount,
    );
  }
}