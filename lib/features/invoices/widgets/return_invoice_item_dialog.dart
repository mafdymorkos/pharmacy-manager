import 'package:flutter/material.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';

class ReturnInvoiceItemDialog extends StatefulWidget {
  final InvoiceItem item;
  final int returnedQuantity;
  final int availableToReturn;

  const ReturnInvoiceItemDialog({
    super.key,
    required this.item,
    required this.returnedQuantity,
    required this.availableToReturn,
  });

  @override
  State<ReturnInvoiceItemDialog> createState() =>
      _ReturnInvoiceItemDialogState();
}

class _ReturnInvoiceItemDialogState extends State<ReturnInvoiceItemDialog> {
  final _controller = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    final qty = int.tryParse(_controller.text.trim());

    if (qty == null || qty <= 0) {
      _showError('Enter a valid return quantity');
      return;
    }

    if (qty > widget.availableToReturn) {
      _showError('Return quantity exceeds available quantity');
      return;
    }

    Navigator.pop(context, {
      'quantity': qty,
      'notes': _notesController.text.trim(),
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Return Item'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.item.productName,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (widget.item.batchId != null)
            Text('Batch: ${widget.item.batchId}'),
          const SizedBox(height: 8),
          Text('Sold Qty: ${widget.item.quantity}'),
          Text('Returned Qty: ${widget.returnedQuantity}'),
          Text('Available to Return: ${widget.availableToReturn}'),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Return Quantity',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submit, child: const Text('Confirm Return')),
      ],
    );
  }
}
