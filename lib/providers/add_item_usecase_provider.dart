import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/domain/invoices/add_item_usecase.dart';
import 'package:pharmacy_manager/providers/batch_provider.dart';

final addItemUseCaseProvider = Provider<AddItemUseCase>((ref) {
  final allocate = ref.watch(allocateFromBatchesProvider);
  final batchRepo = ref.watch(batchRepositoryProvider);
  return AddItemUseCase(allocate, batchRepo);
});

