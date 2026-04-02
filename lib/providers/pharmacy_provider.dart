import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/app_exception.dart';
import 'package:pharmacy_manager/core/errors/error_mapper.dart';
import 'package:pharmacy_manager/data/pharmacies/pharmacy_repository.dart';
import 'package:pharmacy_manager/data/pharmacies/pharmacy_remote_data_source.dart';
import 'package:pharmacy_manager/models/pharmacy_model.dart';
import 'package:pharmacy_manager/providers/network/network_status_provider.dart';

// 1️⃣ DataSource Provider
final pharmacyRemoteDataSourceProvider = Provider<PharmacyRemoteDataSource>((
  ref,
) {
  return PharmacyRemoteDataSource();
});

// 2️⃣ Repository Provider
final pharmacyRepositoryProvider = Provider<PharmacyRepository>((ref) {
  final remote = ref.watch(pharmacyRemoteDataSourceProvider);
  return PharmacyRepository(remote);
});

// 3️⃣ Pharmacy List StateNotifier
class PharmacyListNotifier
    extends StateNotifier<AsyncValue<List<PharmacyModel>>> {
  final PharmacyRepository repository;

  PharmacyListNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadPharmacies();
  }

  // Load all pharmacies
  Future<void> loadPharmacies() async {
    try {
      final pharmacies = await repository.getPharmacies();
      state = AsyncValue.data(pharmacies);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // Add pharmacy
  Future<String?> addPharmacy(PharmacyModel pharmacy) async {
    try {
      final current = state.value ?? [];

      await repository.addPharmacy(pharmacy);

      state = AsyncValue.data([...current, pharmacy]);
      return null;
    } catch (e) {
      return getErrorMessage(e);
    }
  }

  // Update pharmacy
  Future<String?> updatePharmacy(PharmacyModel pharmacy) async {
    try {
      final current = state.value ?? [];

      await repository.updatePharmacy(pharmacy);

      state = AsyncValue.data([
        for (final p in current)
          if (p.id == pharmacy.id) pharmacy else p,
      ]);

      return null;
    } catch (e) {
      return getErrorMessage(e);
    }
  }

  // Delete pharmacy
  Future<String?> deletePharmacy(String id) async {
    try {
      final current = state.value ?? [];

      await repository.deletePharmacy(id);

      state = AsyncValue.data(current.where((p) => p.id != id).toList());
      return null;
    } catch (e) {
      return getErrorMessage(e);
    }
  }
}

// 4️⃣ Provider
final pharmacyListProvider = StateNotifierProvider<
  PharmacyListNotifier,
  AsyncValue<List<PharmacyModel>>
>((ref) {
  final repo = ref.watch(pharmacyRepositoryProvider);
  final notifier = PharmacyListNotifier(repo);

  ref.listen<AsyncValue<bool>>(networkStatusProvider, (previous, next) {
    final wasOffline = previous?.valueOrNull == false;
    final isOnline = next.valueOrNull == true;

    if (wasOffline && isOnline) {
      notifier.loadPharmacies();
    }
  });

  return notifier;
});

final pharmacyDetailsProvider = FutureProvider.family<PharmacyModel, String>((
  ref,
  pharmacyId,
) async {
  final isOnline = ref.watch(networkStatusProvider).valueOrNull;

  if (isOnline == false) {
    throw const NetworkException();
  }

  final repo = ref.watch(pharmacyRepositoryProvider);
  return repo.getPharmacyById(pharmacyId);
});
