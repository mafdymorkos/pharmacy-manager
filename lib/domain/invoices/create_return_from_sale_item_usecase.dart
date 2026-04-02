import 'package:pharmacy_manager/domain/invoices/complete_invoice_request.dart';
import 'package:pharmacy_manager/domain/invoices/complete_invoice_usecase.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_type.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';

class CreateReturnFromSaleItemUseCase {
  final CompleteInvoiceUseCase completeInvoiceUseCase;

  CreateReturnFromSaleItemUseCase(this.completeInvoiceUseCase);

  Future<String> call({
    required String pharmacyId,
    required InvoiceItem sourceItem,
    required int quantity,
    String? notes,
  }) async {
    if (sourceItem.id == null) {
      throw Exception('Source invoice item id is missing');
    }

    if (sourceItem.invoiceId == null) {
      throw Exception('Source invoice id is missing');
    }

    if (quantity <= 0) {
      throw Exception('Return quantity must be greater than zero');
    }

    final request = CompleteInvoiceRequest(
      type: InvoiceType.returnInvoice,
      pharmacyId: pharmacyId,
      notes: notes,
      items: [
        InvoiceItem(
          productId: sourceItem.productId,
          productName: sourceItem.productName,
          quantity: quantity,
          sourceInvoiceId: sourceItem.invoiceId,
          sourceInvoiceItemId: sourceItem.id,
        ),
      ],
    );

    return completeInvoiceUseCase(request);
  }
}