import 'package:pharmacy_manager/data/products/product_remote_data_source.dart';
import 'package:pharmacy_manager/models/product_model.dart';
import 'package:pharmacy_manager/models/product_with_stats_model.dart';

class ProductRepository {
  final ProductRemoteDataSource remote;

  ProductRepository(this.remote);

  // ================= Get All =================
  Future<List<ProductModel>> getAllProducts() {
    return remote.getAllProducts();
  }

  Future<ProductModel> getProductById(String id) {
    return remote.getProductById(id);
  }

  // ===== view =====
  Future<List<ProductWithStatsModel>> getProductsWithStats() {
    return remote.getProductsWithStats();
  }

  Future<List<ProductWithStatsModel>> getProductsMergedForPharmacy(
    String pharmacyId,
  ) async {
    final allProducts = await remote.getAllProducts();
    final pharmacyStats = await remote.getProductStatsByPharmacy(pharmacyId);

    final statsMap = {for (final stat in pharmacyStats) stat.id: stat};

    return allProducts.map((product) {
      final stat = statsMap[product.id];

      return ProductWithStatsModel(
        id: product.id,
        name: product.name,
        company: product.company,
        sellPrice: product.sellPrice,
        reorderLevel: product.reorderLevel,
        notes: product.notes,
        stock: stat?.stock ?? 0,
        nearestExpiry: stat?.nearestExpiry,
        avgCost: stat?.avgCost ?? 0,
      );
    }).toList();
  }

  Future<bool> productExistsByNameAndCompany({
    required String name,
    String? company,
    String? excludeId,
  }) async {
    final allProducts = await remote.getAllProducts();

    final normalizedName = name.trim().toLowerCase();
    final normalizedCompany = (company ?? '').trim().toLowerCase();

    return allProducts.any((product) {
      if (excludeId != null && product.id == excludeId) {
        return false;
      }

      final productName = product.name.trim().toLowerCase();
      final productCompany = (product.company ?? '').trim().toLowerCase();

      return productName == normalizedName &&
          productCompany == normalizedCompany;
    });
  }

  // ================= Add =================
  Future<void> addProduct(ProductModel product) {
    return remote.addProduct(product);
  }

  // ================= Update =================
  Future<void> updateProduct(ProductModel product) {
    return remote.updateProduct(product);
  }

  // ================= Delete =================
  Future<void> deleteProduct(String id) {
    return remote.deleteProduct(id);
  }
}
