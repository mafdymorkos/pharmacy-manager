import 'package:pharmacy_manager/data/batches/batch_repository.dart';
import 'package:pharmacy_manager/domain/batches/allocate_from_batches_usecase.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_type.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';

class AddItemUseCase {
  final AllocateFromBatchesUseCase allocateUseCase;
  final BatchRepository batchRepository;

  AddItemUseCase(this.allocateUseCase, this.batchRepository);

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<List<InvoiceItem>> call({
    required List<InvoiceItem> existingItems,
    required InvoiceType type,
    required String productId,
    required String productName,
    required int qty,
    required String fromPharmacyId,
    String? toPharmacyId,
    double? costPrice,
    double? sellPrice,
    DateTime? expiry,
    bool? isIncrease,
    String? selectedBatchId,
  }) async {
    switch (type) {
      case InvoiceType.sale:
        final allocations = await allocateUseCase(
          productId: productId,
          pharmacyId: fromPharmacyId,
          requiredQty: qty,
          reservedItems: existingItems,
        );

        return allocations.map((a) {
          return InvoiceItem(
            productId: productId,
            productName: productName,
            quantity: a.quantity,
            costPrice: a.costPrice,
            sellPrice: sellPrice,
            batchId: a.batchId,
            expiry: a.expiryDate,
          );
        }).toList();

      case InvoiceType.transfer:
        if (toPharmacyId == null || toPharmacyId.isEmpty) {
          throw Exception("اختار الصيدلية المحول إليها الأول");
        }

        if (toPharmacyId == fromPharmacyId) {
          throw Exception("مينفعش التحويل لنفس الصيدلية");
        }

        final allocations = await allocateUseCase(
          productId: productId,
          pharmacyId: fromPharmacyId,
          requiredQty: qty,
          reservedItems: existingItems,
        );

        return allocations.map((a) {
          return InvoiceItem(
            productId: productId,
            productName: productName,
            quantity: a.quantity,
            costPrice: a.costPrice,
            batchId: a.batchId,
            expiry: a.expiryDate,
          );
        }).toList();

      case InvoiceType.purchase:
      case InvoiceType.returnInvoice:
        return [
          InvoiceItem(
            productId: productId,
            productName: productName,
            quantity: qty,
            costPrice: costPrice,
            expiry: expiry,
          ),
        ];

      case InvoiceType.adjustment:
        if (isIncrease == null) {
          throw Exception("حدد Adjustment In أو Out");
        }

        if (isIncrease) {
          return [
            InvoiceItem(
              productId: productId,
              productName: productName,
              quantity: qty,
              costPrice: costPrice,
              expiry: expiry,
              isIncrease: true,
            ),
          ];
        }

        // Adjustment OUT with manually selected batch
        if (selectedBatchId != null && selectedBatchId.isNotEmpty) {
          final batches = await batchRepository.getProductBatches(
            productId: productId,
            pharmacyId: fromPharmacyId,
          );

          final batch = batches.cast<dynamic>().firstWhere(
            (b) => b?.id == selectedBatchId,
            orElse: () => null,
          );

          if (batch == null) {
            throw Exception("الباتش المختارة غير موجودة");
          }

          final today = _dateOnly(DateTime.now());
          final batchExpiry = _dateOnly(batch.expiryDate);

          if (batch.isPaused) {
            throw Exception("مينفعش تخصم من batch موقوفة");
          }

          if (batchExpiry.isBefore(today)) {
            throw Exception("مينفعش تخصم من batch منتهية");
          }

          final reservedQty = existingItems
              .where(
                (e) =>
                    e.productId == productId &&
                    e.batchId == selectedBatchId &&
                    e.isIncrease == false,
              )
              .fold<int>(0, (sum, e) => sum + e.quantity);

          final available = batch.quantity - reservedQty;

          if (qty > available) {
            throw Exception("الكمية أكبر من المتاح في الباتش المختارة");
          }

          return [
            InvoiceItem(
              productId: productId,
              productName: productName,
              quantity: qty,
              costPrice: batch.costPrice,
              batchId: batch.id,
              expiry: batch.expiryDate,
              isIncrease: false,
            ),
          ];
        }

        // fallback to FEFO
        final allocations = await allocateUseCase(
          productId: productId,
          pharmacyId: fromPharmacyId,
          requiredQty: qty,
          reservedItems: existingItems,
        );

        return allocations.map((a) {
          return InvoiceItem(
            productId: productId,
            productName: productName,
            quantity: a.quantity,
            costPrice: a.costPrice,
            batchId: a.batchId,
            expiry: a.expiryDate,
            isIncrease: false,
          );
        }).toList();
    }
  }
}
