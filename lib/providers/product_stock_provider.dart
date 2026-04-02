import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/app_exception.dart';
import 'package:pharmacy_manager/providers/network/network_status_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final productStockProvider =
    FutureProvider.family<int, ({String productId, String pharmacyId})>((
      ref,
      params,
    ) async {
      final isOnline = ref.watch(networkStatusProvider).valueOrNull;

      if (isOnline == false) {
        throw const NetworkException();
      }

      final supabase = Supabase.instance.client;

      final res =
          await supabase
              .from('stock')
              .select('quantity')
              .eq('product_id', params.productId)
              .eq('pharmacy_id', params.pharmacyId)
              .maybeSingle();

      return (res?['quantity'] as int?) ?? 0;
    });
