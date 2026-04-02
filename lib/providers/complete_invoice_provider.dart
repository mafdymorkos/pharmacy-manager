import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/data/invoices/invoice_remote_data_source.dart';
import 'package:pharmacy_manager/data/invoices/invoice_repository.dart';
import 'package:pharmacy_manager/domain/invoices/complete_invoice_usecase.dart';

final invoiceRemoteDataSourceProvider = Provider<InvoiceRemoteDataSource>((ref) {
  return InvoiceRemoteDataSource();
});

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  final remote = ref.watch(invoiceRemoteDataSourceProvider);
  return InvoiceRepository(remote);
});

final completeInvoiceUseCaseProvider = Provider<CompleteInvoiceUseCase>((ref) {
  final repo = ref.watch(invoiceRepositoryProvider);
  return CompleteInvoiceUseCase(repo);
});