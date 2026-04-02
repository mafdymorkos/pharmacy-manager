// ignore: file_names
import 'package:pharmacy_manager/core/errors/run_app_guard.dart';
import 'package:pharmacy_manager/core/supabase/supabase_client.dart';
import 'package:pharmacy_manager/models/product_model.dart';
import 'package:pharmacy_manager/models/product_with_stats_model.dart';

class ProductRemoteDataSource {
  final _client = SupabaseConfig.client;

  // ================= Get All =================
  Future<List<ProductModel>> getAllProducts() {
    return runAppGuard(() async {
      final result = await _client
          .from('products')
          .select()
          .order('product_name');

      return result.map((e) => ProductModel.fromJson(e)).toList();
    });
  }

  Future<List<ProductWithStatsModel>> getProductStatsByPharmacy(
    String pharmacyId,
  ) {
    return runAppGuard(() async {
      final res = await _client
          .from('product_stats')
          .select()
          .eq('pharmacy_id', pharmacyId)
          .order('product_name');

      return (res as List)
          .map((e) => ProductWithStatsModel.fromJson(e))
          .toList();
    });
  }

  Future<ProductModel> getProductById(String id) {
    return runAppGuard(() async {
      final res = await _client.from('products').select().eq('id', id).single();

      return ProductModel.fromJson(res);
    });
  }

  // ========== view =============
  Future<List<ProductWithStatsModel>> getProductsWithStats() {
    return runAppGuard(() async {
      final res = await _client.from('product_stats').select();

      return (res as List)
          .map((e) => ProductWithStatsModel.fromJson(e))
          .toList();
    });
  }

  // ================= Add =================
  Future<void> addProduct(ProductModel product) {
    return runAppGuard(() async {
      await _client.from('products').insert(product.toJson());
    });
  }

  // ================= Update =================
  Future<void> updateProduct(ProductModel product) {
    return runAppGuard(() async {
      await _client
          .from('products')
          .update(product.toJson())
          .eq('id', product.id);
    });
  }

  // ================= Delete =================
  Future<void> deleteProduct(String id) {
    return runAppGuard(() async {
      await _client.from('products').delete().eq('id', id);
    });
  }
}
