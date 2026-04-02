import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/app_exception.dart';
import 'package:pharmacy_manager/core/errors/error_mapper.dart';
import 'package:pharmacy_manager/data/products/product_remote_data_source.dart';
import 'package:pharmacy_manager/data/products/product_repository.dart';
import 'package:pharmacy_manager/models/product_model.dart';
import 'package:pharmacy_manager/models/product_with_stats_model.dart';
import 'package:pharmacy_manager/providers/network/network_status_provider.dart';

// ================= DataSource Provider =================

final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>((
  ref,
) {
  return ProductRemoteDataSource();
});

// ================= Repository Provider =================

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final remote = ref.watch(productRemoteDataSourceProvider);
  return ProductRepository(remote);
});

// ================= State Notifier =================

class ProductListNotifier
    extends StateNotifier<AsyncValue<List<ProductWithStatsModel>>> {
  final ProductRepository repository;
  final String? pharmacyId;

  ProductListNotifier(this.repository, {this.pharmacyId})
    : super(const AsyncValue.loading()) {
    loadProducts();
  }

  // -------- Load --------

  Future<void> loadProducts() async {
    try {
      final products = await repository.getProductsMergedForPharmacy(
        pharmacyId!,
      );

      state = AsyncValue.data(products);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // -------- Add --------
  Future<String?> addProduct(ProductModel product) async {
    try {
      final exists = await repository.productExistsByNameAndCompany(
        name: product.name,
        company: product.company,
      );

      if (exists) {
        return 'المنتج موجود بالفعل';
      }

      await repository.addProduct(product);
      await loadProducts();
      return null;
    } catch (e) {
      return getErrorMessage(e);
    }
  }

  // -------- Update --------
  Future<String?> updateProduct(ProductModel product) async {
    try {
      final exists = await repository.productExistsByNameAndCompany(
        name: product.name,
        company: product.company,
        excludeId: product.id,
      );

      if (exists) {
        return 'يوجد منتج آخر بنفس الاسم والشركة';
      }

      await repository.updateProduct(product);
      await loadProducts();
      return null;
    } catch (e) {
      return getErrorMessage(e);
    }
  }

  // -------- Delete --------
  Future<String?> deleteProduct(String id) async {
    try {
      await repository.deleteProduct(id);
      await loadProducts();
      return null;
    } catch (e) {
      return getErrorMessage(e);
    }
  }
}

// ================= Main Provider =================

final productListByPharmacyProvider = StateNotifierProvider.family<
  ProductListNotifier,
  AsyncValue<List<ProductWithStatsModel>>,
  String
>((ref, pharmacyId) {
  final repo = ref.watch(productRepositoryProvider);
  final notifier = ProductListNotifier(repo, pharmacyId: pharmacyId);

  ref.listen<AsyncValue<bool>>(networkStatusProvider, (previous, next) {
    final wasOffline = previous?.valueOrNull == false;
    final isOnline = next.valueOrNull == true;

    if (wasOffline && isOnline) {
      notifier.loadProducts();
    }
  });

  return notifier;
});
final allProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final isOnline = ref.watch(networkStatusProvider).valueOrNull;

  if (isOnline == false) {
    throw const NetworkException();
  }
  final repo = ref.read(productRepositoryProvider);
  return repo.getAllProducts();
});
