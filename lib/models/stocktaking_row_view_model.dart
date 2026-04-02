import 'package:pharmacy_manager/models/product_with_stats_model.dart';
import 'package:pharmacy_manager/models/stocktaking_record_model.dart';

class StocktakingRowViewModel {
  final String productId;
  final String productName;
  final String? company;
  final int systemQuantity;
  final String? recordId;
  final int? actualQuantity;
  final int? difference;
  final bool adjusted;
  final String? adjustmentInvoiceId;

  const StocktakingRowViewModel({
    required this.productId,
    required this.productName,
    required this.company,
    required this.systemQuantity,
    required this.recordId,
    required this.actualQuantity,
    required this.difference,
    required this.adjusted,
    required this.adjustmentInvoiceId,
  });

  bool get isCounted => actualQuantity != null;
  bool get isMatch => difference == 0 && isCounted;
  bool get isShortage => (difference ?? 0) < 0;
  bool get isExcess => (difference ?? 0) > 0;
  bool get needsAdjustment => isCounted && (difference ?? 0) != 0 && !adjusted;

  String get status {
    if (!isCounted) return 'Not Counted';
    if (adjusted) return 'Adjusted';
    if (isMatch) return 'Match';
    if (isShortage) return 'Shortage';
    if (isExcess) return 'Excess';
    return 'Unknown';
  }

  factory StocktakingRowViewModel.fromProductAndRecord(
    ProductWithStatsModel product,
    StocktakingRecordModel? record,
  ) {
    return StocktakingRowViewModel(
      productId: product.id,
      productName: product.name,
      company: product.company,
      systemQuantity: record?.systemQuantity ?? product.stock,
      recordId: record?.id,
      actualQuantity: record?.actualQuantity,
      difference: record?.difference,
      adjusted: record?.adjusted ?? false,
      adjustmentInvoiceId: record?.adjustmentInvoiceId,
    );
  }
}