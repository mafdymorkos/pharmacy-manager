import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/providers/batch_provider.dart';
import 'package:pharmacy_manager/providers/product_provider.dart';
import 'package:pharmacy_manager/providers/product_stock_provider.dart';
import 'package:pharmacy_manager/providers/reports_provider.dart';
import 'package:pharmacy_manager/providers/saved_invoices_provider.dart';

void invalidateAfterInvoiceSaved(
  WidgetRef ref, {
  required String pharmacyId,
  required Iterable<String> productIds,
  String? toPharmacyId,
}) {
  final uniqueProductIds = productIds.toSet();

  // invoices list
  ref.invalidate(savedInvoicesProvider(pharmacyId));

  // reports
  ref.invalidate(reportSummaryProvider);
  ref.invalidate(topSellingProductsProvider);

  // current pharmacy products
  ref.invalidate(productListByPharmacyProvider(pharmacyId));

  for (final productId in uniqueProductIds) {
    ref.invalidate(
      productBatchesProvider((
        productId: productId,
        pharmacyId: pharmacyId,
      )),
    );

    ref.invalidate(
      productStockProvider((
        productId: productId,
        pharmacyId: pharmacyId,
      )),
    );
  }

  // transfer destination
  if (toPharmacyId != null &&
      toPharmacyId.isNotEmpty &&
      toPharmacyId != pharmacyId) {
    ref.invalidate(productListByPharmacyProvider(toPharmacyId));

    for (final productId in uniqueProductIds) {
      ref.invalidate(
        productBatchesProvider((
          productId: productId,
          pharmacyId: toPharmacyId,
        )),
      );

      ref.invalidate(
        productStockProvider((
          productId: productId,
          pharmacyId: toPharmacyId,
        )),
      );
    }
  }
}