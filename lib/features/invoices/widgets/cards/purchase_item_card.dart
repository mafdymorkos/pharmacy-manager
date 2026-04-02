import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';
import 'package:pharmacy_manager/providers/invoice_provider.dart';

class PurchaseItemCard extends ConsumerStatefulWidget {
  final InvoiceItem item;
  final VoidCallback? onDelete;

  const PurchaseItemCard({
    super.key,
    required this.item,
    this.onDelete,
  });

  @override
  ConsumerState<PurchaseItemCard> createState() =>
      _PurchaseItemCardState();
}

class _PurchaseItemCardState
    extends ConsumerState<PurchaseItemCard> {

  late TextEditingController costController;

  @override
  void initState() {
    super.initState();
    costController = TextEditingController(
      text: widget.item.costPrice?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    costController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(invoiceProvider.notifier);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// 🔵 HEADER
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.item.productName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                if (widget.onDelete != null)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: widget.onDelete,
                  ),
              ],
            ),

            const SizedBox(height: 8),

            /// 🔹 QTY
            Text(
              "Quantity: ${widget.item.quantity}",
              style: const TextStyle(fontSize: 14),
            ),

            const SizedBox(height: 8),

            /// 🔹 COST INPUT
            TextField(
              controller: costController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Cost Price",
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (value) {
                final parsed =
                    double.tryParse(value) ?? 0;

                notifier.updateItem(
                  widget.item,
                  widget.item.copyWith(
                    costPrice: parsed,
                  ),
                );
              },
            ),

            const SizedBox(height: 10),

            /// 🔹 EXPIRY DATE
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate:
                      widget.item.expiry ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );

                if (picked != null) {
                  notifier.updateItem(
                    widget.item,
                    widget.item.copyWith(
                      expiry: picked,
                    ),
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    vertical: 12, horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius:
                      BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      widget.item.expiry != null
                          ? "${widget.item.expiry!.day}/${widget.item.expiry!.month}/${widget.item.expiry!.year}"
                          : "Select Expiry Date",
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// 🔹 TOTAL COST
            Text(
              "Total Cost: ${widget.item.totalCost.toStringAsFixed(2)}",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}