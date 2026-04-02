import 'package:pharmacy_manager/data/invoices/saved_invoice_remote_data_source.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';
import 'package:pharmacy_manager/models/saved_invoice_model.dart';

class SavedInvoiceRepository {
  final SavedInvoiceRemoteDataSource remote;

  SavedInvoiceRepository(this.remote);

  Future<List<SavedInvoiceModel>> getInvoicesByPharmacy(String pharmacyId) {
    return remote.getInvoicesByPharmacy(pharmacyId);
  }

  Future<List<InvoiceItem>> getInvoiceItems(String invoiceId) {
    return remote.getInvoiceItems(invoiceId);
  }

  Future<SavedInvoiceModel> getInvoiceById(String invoiceId) {
  return remote.getInvoiceById(invoiceId);
}

Future<Map<String, int>> getReturnedQuantitiesForSaleItems(
  List<String> sourceInvoiceItemIds,
) {
  return remote.getReturnedQuantitiesForSaleItems(sourceInvoiceItemIds);
}
}