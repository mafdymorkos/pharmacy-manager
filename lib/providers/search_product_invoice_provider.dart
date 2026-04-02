import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/models/batch_model.dart';
import 'package:pharmacy_manager/models/invoice_product_search_model.dart';
import 'package:pharmacy_manager/providers/batch_provider.dart';
import 'package:pharmacy_manager/providers/product_provider.dart';

final searchProductsInvoiceProvider = Provider.family<
  AsyncValue<List<InvoiceProductSearchModel>>,
  ({String query, String pharmacyId})
>((ref, params) {
  final query = params.query.trim().toLowerCase();

  if (query.isEmpty) {
    return const AsyncValue.data([]);
  }

  final productsAsync = ref.watch(allProductsProvider);

  DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  final today = dateOnly(DateTime.now());

  return productsAsync.when(
    data: (products) {
      final filtered =
          products.where((p) {
            final name = p.name.toLowerCase();
            final company = (p.company ?? '').toLowerCase();
            return name.contains(query) || company.contains(query);
          }).toList();

      final result = <InvoiceProductSearchModel>[];

      for (final p in filtered) {
        final batchesAsync = ref.watch(
          productBatchesProvider((
            productId: p.id,
            pharmacyId: params.pharmacyId,
          )),
        );

        final List<BatchModel> batches =
            batchesAsync.asData?.value ?? <BatchModel>[];

        int available = 0;
        int paused = 0;
        int expired = 0;

        for (final b in batches) {
          final expiry = dateOnly(b.expiryDate);

          if (expiry.isBefore(today)) {
            expired += b.quantity;
          } else if (b.isPaused) {
            paused += b.quantity;
          } else {
            available += b.quantity;
          }
        }

        result.add(
          InvoiceProductSearchModel(
            id: p.id,
            name: p.name,
            company: p.company ?? '',
            sellPrice: p.sellPrice,
            availableQty: available,
            pausedQty: paused,
            expiredQty: expired,
          ),
        );
      }

      return AsyncValue.data(result);
    },
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});
