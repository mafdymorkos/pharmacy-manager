import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/app_exception.dart';
import 'package:pharmacy_manager/models/product_model.dart';
import 'package:pharmacy_manager/providers/network/network_status_provider.dart';
import 'package:pharmacy_manager/providers/product_provider.dart';

final productDetailsProvider = FutureProvider.family<ProductModel, String>((
  ref,
  id,
) async {
  final isOnline = ref.watch(networkStatusProvider).valueOrNull;

  if (isOnline == false) {
    throw const NetworkException();
  }
  final repo = ref.watch(productRepositoryProvider);

  return repo.getProductById(id);
});
