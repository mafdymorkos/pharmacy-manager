import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/app_exception.dart';
import 'package:pharmacy_manager/models/invoice_pharmacy_search_model.dart';
import 'package:pharmacy_manager/providers/network/network_status_provider.dart' show networkStatusProvider;
import 'package:pharmacy_manager/providers/pharmacy_provider.dart';

final searchPharmacyProvider =
    FutureProvider.family<List<PharmacySearchModel>, String>((ref, query) async {
      final isOnline = ref.watch(networkStatusProvider).valueOrNull;

  if (isOnline == false) {
    throw const NetworkException();
  }
  if (query.isEmpty) return [];

  final pharmaciesAsync = ref.watch(pharmacyListProvider);

  return pharmaciesAsync.when(
    data: (pharmacies) {
      return pharmacies
          .where((p) =>
              p.name.toLowerCase().contains(query.toLowerCase()))
          .map((p) => PharmacySearchModel(
                id: p.id,
                name: p.name,
              ))
          .toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});