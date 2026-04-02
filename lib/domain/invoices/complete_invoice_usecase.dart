import 'package:pharmacy_manager/data/invoices/invoice_repository.dart';
import 'package:pharmacy_manager/domain/invoices/complete_invoice_request.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_type.dart';

class CompleteInvoiceUseCase {
  final InvoiceRepository repository;

  CompleteInvoiceUseCase(this.repository);

  Future<String> call(CompleteInvoiceRequest request) async {
  if (request.items.isEmpty) {
    throw Exception('الفاتورة فاضية');
  }

  switch (request.type) {
    case InvoiceType.transfer:
      _validateTransfer(request);
      break;

    case InvoiceType.adjustment:
      _validateAdjustment(request);
      break;

    case InvoiceType.purchase:
  _validatePurchaseLike(request);
  break;

case InvoiceType.returnInvoice:
  _validateReturn(request);
  break;

    case InvoiceType.sale:
      _validateSale(request);
      break;
  }

  return repository.completeInvoice(request);
}

  void _validateTransfer(CompleteInvoiceRequest request) {
    if (request.fromPharmacyId == null || request.fromPharmacyId!.isEmpty) {
      throw Exception('الصيدلية المصدر غير محددة');
    }

    if (request.toPharmacyId == null || request.toPharmacyId!.isEmpty) {
      throw Exception('اختار الصيدلية المحول إليها');
    }

    if (request.fromPharmacyId == request.toPharmacyId) {
      throw Exception('مينفعش التحويل لنفس الصيدلية');
    }

    final hasMissingBatch = request.items.any((e) => e.batchId == null);
    if (hasMissingBatch) {
      throw Exception('كل عناصر التحويل لازم تكون مرتبطة بباتش');
    }
  }

  void _validateAdjustment(CompleteInvoiceRequest request) {
  for (final item in request.items) {
    if (item.isIncrease == true) {
      if (item.costPrice == null || item.costPrice! <= 0) {
        throw Exception('Adjustment In لازم يكون فيه cost price');
      }
      if (item.expiry == null) {
        throw Exception('Adjustment In لازم يكون فيه expiry date');
      }
    } else {
      // Adjustment Out:
      // batchId ممكن يكون null
      // لأن SQL هتستخدم FEFO fallback تلقائياً
    }
  }
}

  void _validatePurchaseLike(CompleteInvoiceRequest request) {
    for (final item in request.items) {
      if (item.costPrice == null || item.costPrice! <= 0) {
        throw Exception('لازم يكون فيه cost price');
      }
      if (item.expiry == null) {
        throw Exception('لازم يكون فيه expiry date');
      }
    }
  }

  void _validateSale(CompleteInvoiceRequest request) {
    for (final item in request.items) {
      if (item.batchId == null) {
        throw Exception('كل عناصر البيع لازم تكون مرتبطة بباتش');
      }
      if (item.sellPrice == null || item.sellPrice! <= 0) {
        throw Exception('لازم يكون فيه sell price');
      }
    }
  }

  void _validateReturn(CompleteInvoiceRequest request) {
  for (final item in request.items) {
    if (item.sourceInvoiceItemId == null) {
      throw Exception('Return لازم يكون مربوط بسطر بيع');
    }

    if (item.quantity <= 0) {
      throw Exception('كمية المرتجع لازم تكون أكبر من صفر');
    }
  }
}
}