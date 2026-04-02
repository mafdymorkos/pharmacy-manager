import 'package:pharmacy_manager/data/pharmacies/pharmacy_remote_data_source.dart';
import 'package:pharmacy_manager/models/pharmacy_model.dart';

class PharmacyRepository {
  final PharmacyRemoteDataSource remote;

  PharmacyRepository(this.remote);

  // Get All
  Future<List<PharmacyModel>> getPharmacies() {
    return remote.getAllPharmacies();
  }

  // Add
  Future<void> addPharmacy(PharmacyModel pharmacy) {
    return remote.addPharmacy(pharmacy);
  }

  // Update
  Future<void> updatePharmacy(PharmacyModel pharmacy) {
    return remote.updatePharmacy(pharmacy);
  }

  // Delete
  Future<void> deletePharmacy(String id) {
    return remote.deletePharmacy(id);
  }

  Future<PharmacyModel> getPharmacyById(String id) {
    return remote.getPharmacyById(id);
  }
}

