import 'package:pharmacy_manager/core/errors/run_app_guard.dart';
import 'package:pharmacy_manager/core/supabase/supabase_client.dart';
import 'package:pharmacy_manager/models/pharmacy_model.dart';

class PharmacyRemoteDataSource {
  final _client = SupabaseConfig.client;

  static const String table = 'pharmacy';

  // Get All Pharmacies
  Future<List<PharmacyModel>> getAllPharmacies() {
    return runAppGuard(() async {
      final response = await _client.from(table).select().order('created_at');

      return response
          .map<PharmacyModel>((e) => PharmacyModel.fromJson(e))
          .toList();
    });
  }

  // Insert
  Future<void> addPharmacy(PharmacyModel pharmacy) {
    return runAppGuard(() async {
      await _client.from(table).insert(pharmacy.toJson());
    });
  }

  // Update
  Future<void> updatePharmacy(PharmacyModel pharmacy) {
    return runAppGuard(() async {
      await _client.from(table).update(pharmacy.toJson()).eq('id', pharmacy.id);
    });
  }

  // Delete
  Future<void> deletePharmacy(String id) {
    return runAppGuard(() async {
      await _client.from(table).delete().eq('id', id);
    });
  }

  Future<PharmacyModel> getPharmacyById(String id) {
    return runAppGuard(() async {
      final response = await _client.from(table).select().eq('id', id).single();
      return PharmacyModel.fromJson(response);
    });
  }
}
