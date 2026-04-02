import 'package:pharmacy_manager/data/invoices/invoice_remote_data_source.dart';
import 'package:pharmacy_manager/domain/invoices/complete_invoice_request.dart';

class InvoiceRepository {
  final InvoiceRemoteDataSource remote;

  InvoiceRepository(this.remote);

  Future<String> completeInvoice(CompleteInvoiceRequest request) {
  return remote.completeInvoice(request);
}
}