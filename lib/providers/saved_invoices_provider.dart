import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/app_exception.dart';
import 'package:pharmacy_manager/data/invoices/saved_invoice_remote_data_source.dart';
import 'package:pharmacy_manager/data/invoices/saved_invoice_repository.dart';
import 'package:pharmacy_manager/domain/invoices/create_return_from_sale_item_usecase.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';
import 'package:pharmacy_manager/models/saved_invoice_model.dart';
import 'package:pharmacy_manager/providers/complete_invoice_provider.dart';
import 'package:pharmacy_manager/providers/network/network_status_provider.dart' show networkStatusProvider;

final savedInvoiceRemoteDataSourceProvider =
    Provider<SavedInvoiceRemoteDataSource>((ref) {
  return SavedInvoiceRemoteDataSource();
});

final savedInvoiceRepositoryProvider = Provider<SavedInvoiceRepository>((ref) {
  final remote = ref.watch(savedInvoiceRemoteDataSourceProvider);
  return SavedInvoiceRepository(remote);
});


final savedInvoicesProvider =
    FutureProvider.family<List<SavedInvoiceModel>, String>((ref, pharmacyId) async {
  final isOnline = ref.watch(networkStatusProvider).valueOrNull;

  if (isOnline == false) {
    throw const NetworkException();
  }

  final repo = ref.watch(savedInvoiceRepositoryProvider);
  return repo.getInvoicesByPharmacy(pharmacyId);
});


final invoiceItemsProvider =
    FutureProvider.family<List<InvoiceItem>, String>((ref, invoiceId) async {
  final isOnline = ref.watch(networkStatusProvider).valueOrNull;

  if (isOnline == false) {
    throw const NetworkException();
  }

  final repo = ref.watch(savedInvoiceRepositoryProvider);
  return repo.getInvoiceItems(invoiceId);
});

final savedInvoiceByIdProvider =
    FutureProvider.family<SavedInvoiceModel, String>((ref, invoiceId) async {
  final isOnline = ref.watch(networkStatusProvider).valueOrNull;

  if (isOnline == false) {
    throw const NetworkException();
  }

  final repo = ref.watch(savedInvoiceRepositoryProvider);
  return repo.getInvoiceById(invoiceId);
});

final returnedQuantitiesForInvoiceProvider =
    FutureProvider.family<Map<String, int>, String>((ref, invoiceId) async {
  final isOnline = ref.watch(networkStatusProvider).valueOrNull;
  if (isOnline == false) {
    throw const NetworkException();
  }

  final repo = ref.watch(savedInvoiceRepositoryProvider);
  final items = await repo.getInvoiceItems(invoiceId);

  final saleItemIds = items
      .map((e) => e.id)
      .whereType<String>()
      .toList();

  return repo.getReturnedQuantitiesForSaleItems(saleItemIds);
});

final createReturnFromSaleItemUseCaseProvider =
    Provider<CreateReturnFromSaleItemUseCase>((ref) {
  final completeInvoice = ref.watch(completeInvoiceUseCaseProvider);
  return CreateReturnFromSaleItemUseCase(completeInvoice);
});