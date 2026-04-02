import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/app_text_field.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/primary_button.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/section_title.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_type.dart';
import 'package:pharmacy_manager/features/invoices/widgets/product_search_widget.dart';
import 'package:pharmacy_manager/models/invoice_product_search_model.dart';
import 'package:pharmacy_manager/providers/batch_provider.dart';

class InvoiceProductFormSection extends ConsumerWidget {
  final InvoiceType type;
  final String pharmacyId;

  final InvoiceProductSearchModel? selectedProduct;
  final DateTime? selectedExpiry;
  final String? selectedBatchId;
  final bool? isAdjustmentIncrease;
  final bool isEditing;

  final TextEditingController searchController;
  final TextEditingController qtyController;
  final TextEditingController costController;
  final TextEditingController sellController;
  final TextEditingController expDateController;

  final ValueChanged<InvoiceProductSearchModel> onProductSelected;
  final ValueChanged<bool?> onAdjustmentTypeChanged;
  final ValueChanged<String?> onBatchChanged;
  final Future<void> Function() onPickExpiryDate;
  final Future<void> Function() onAddItemPressed;

  const InvoiceProductFormSection({
    super.key,
    required this.type,
    required this.pharmacyId,
    required this.selectedProduct,
    required this.selectedExpiry,
    required this.selectedBatchId,
    required this.isAdjustmentIncrease,
    required this.isEditing,
    required this.searchController,
    required this.qtyController,
    required this.costController,
    required this.sellController,
    required this.expDateController,
    required this.onProductSelected,
    required this.onAdjustmentTypeChanged,
    required this.onBatchChanged,
    required this.onPickExpiryDate,
    required this.onAddItemPressed,
  });

  bool get isSale => type == InvoiceType.sale;
  bool get isPurchase => type == InvoiceType.purchase;
  bool get isReturn => type == InvoiceType.returnInvoice;
  bool get isTransfer => type == InvoiceType.transfer;
  bool get isAdjustment => type == InvoiceType.adjustment;
  bool get isAdjustmentOut => isAdjustment && isAdjustmentIncrease == false;
  bool get isAdjustmentIn => isAdjustment && isAdjustmentIncrease == true;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle("Add Product"),
        ProductSearchWidget(
          pharmacyId: pharmacyId,
          onProductSelected: onProductSelected,
        ),
        const SizedBox(height: 10),

        if (isPurchase || isReturn) ...[
          Row(
            children: const [
              SectionTitle("Cost Price"),
              Spacer(),
              SectionTitle("Qty"),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: "Cost Price",
                  controller: costController,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  label: "Quantity",
                  controller: qtyController,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle("Expiry Date"),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: onPickExpiryDate,
                child: AbsorbPointer(
                  child: AppTextField(
                    label: "Select Expiry Date",
                    controller: expDateController,
                  ),
                ),
              ),
            ],
          ),
        ],

        if (isSale) ...[
          SectionTitle(
            "Available: ${selectedProduct?.availableQty ?? 0} "
            "(Paused: ${selectedProduct?.pausedQty ?? 0}, Expired: ${selectedProduct?.expiredQty ?? 0})",
          ),
          Row(
            children: const [
              SectionTitle("Qty"),
              Spacer(),
              SectionTitle("Sell Price"),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: "Quantity",
                  controller: qtyController,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  label: "Sell Price",
                  controller: sellController,
                ),
              ),
            ],
          ),
        ],

        if (isTransfer) ...[
          SectionTitle("Available: ${selectedProduct?.availableQty ?? 0}"),
          Row(
            children: [
              const SectionTitle("Qty"),
              const SizedBox(width: 10),
              Expanded(
                child: AppTextField(
                  label: "Quantity",
                  controller: qtyController,
                ),
              ),
            ],
          ),
        ],

        if (isAdjustment) ...[
          SectionTitle("Available: ${selectedProduct?.availableQty ?? 0}"),
          const SizedBox(height: 8),
          DropdownButtonFormField<bool>(
            initialValue: isAdjustmentIncrease,
            decoration: const InputDecoration(
              labelText: "Adjustment Type",
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: true, child: Text("Increase")),
              DropdownMenuItem(value: false, child: Text("Decrease")),
            ],
            onChanged: onAdjustmentTypeChanged,
          ),
          const SizedBox(height: 12),
          AppTextField(label: "Quantity", controller: qtyController),

          if (isAdjustmentOut && selectedProduct != null) ...[
            const SizedBox(height: 12),
            _AdjustmentBatchSelector(
              productId: selectedProduct!.id,
              pharmacyId: pharmacyId,
              selectedBatchId: selectedBatchId,
              onBatchChanged: onBatchChanged,
            ),
          ],

          if (isAdjustmentIn) ...[
            const SizedBox(height: 12),
            AppTextField(label: "Cost Price", controller: costController),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onPickExpiryDate,
              child: AbsorbPointer(
                child: AppTextField(
                  label: "Select Expiry Date",
                  controller: expDateController,
                ),
              ),
            ),
          ],
        ],

        const SizedBox(height: 8),
        PrimaryButton(
          text: isEditing ? "Update Item" : "Add Item",
          onPressed: onAddItemPressed,
        ),
      ],
    );
  }
}

class _AdjustmentBatchSelector extends ConsumerWidget {
  final String productId;
  final String pharmacyId;
  final String? selectedBatchId;
  final ValueChanged<String?> onBatchChanged;

  const _AdjustmentBatchSelector({
    required this.productId,
    required this.pharmacyId,
    required this.selectedBatchId,
    required this.onBatchChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final batchesAsync = ref.watch(
      productBatchesProvider((productId: productId, pharmacyId: pharmacyId)),
    );

    return batchesAsync.when(
      data: (batches) {
        DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
        final today = dateOnly(DateTime.now());

        final validBatches =
            batches.where((b) {
              final expiry = dateOnly(b.expiryDate);
              return !b.isPaused && !expiry.isBefore(today) && b.quantity > 0;
            }).toList();

        return DropdownButtonFormField<String?>(
          initialValue: selectedBatchId,
          decoration: const InputDecoration(
            labelText: "Choose Batch (optional)",
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text("Auto FEFO"),
            ),
            ...validBatches.map((b) {
              final exp =
                  '${b.expiryDate.year}-${b.expiryDate.month.toString().padLeft(2, '0')}-${b.expiryDate.day.toString().padLeft(2, '0')}';

              return DropdownMenuItem<String?>(
                value: b.id,
                child: Text(
                  'Qty ${b.quantity} | Cost ${b.costPrice} | Exp $exp',
                ),
              );
            }),
          ],
          onChanged: onBatchChanged,
        );
      },
      loading:
          () => const Padding(
            padding: EdgeInsets.all(8),
            child: CircularProgressIndicator(),
          ),
      error: (e, _) => AppInlineError(error: e),
    );
  }
}
