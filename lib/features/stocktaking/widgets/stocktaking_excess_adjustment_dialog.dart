import 'package:flutter/material.dart';

class StocktakingExcessAdjustmentData {
  final double costPrice;
  final DateTime expiryDate;

  const StocktakingExcessAdjustmentData({
    required this.costPrice,
    required this.expiryDate,
  });
}

Future<StocktakingExcessAdjustmentData?> showStocktakingExcessAdjustmentDialog(
  BuildContext context,
) {
  return showDialog<StocktakingExcessAdjustmentData>(
    context: context,
    builder: (_) => const _StocktakingExcessAdjustmentDialog(),
  );
}

class _StocktakingExcessAdjustmentDialog extends StatefulWidget {
  const _StocktakingExcessAdjustmentDialog();

  @override
  State<_StocktakingExcessAdjustmentDialog> createState() =>
      _StocktakingExcessAdjustmentDialogState();
}

class _StocktakingExcessAdjustmentDialogState
    extends State<_StocktakingExcessAdjustmentDialog> {
  final TextEditingController _costController = TextEditingController();
  DateTime? _expiryDate;

  @override
  void dispose() {
    _costController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: DateTime(now.year + 10),
    );

    if (picked == null) return;

    setState(() {
      _expiryDate = picked;
    });
  }

  void _submit() {
    final cost = double.tryParse(_costController.text.trim());

    if (cost == null || cost <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid cost price')),
      );
      return;
    }

    if (_expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select an expiry date')),
      );
      return;
    }

    Navigator.pop(
      context,
      StocktakingExcessAdjustmentData(
        costPrice: cost,
        expiryDate: _expiryDate!,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Adjustment In Details'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _costController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Cost Price',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _pickExpiry,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_rounded),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _expiryDate == null
                          ? 'Select expiry date'
                          : _formatDate(_expiryDate!),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Apply'),
        ),
      ],
    );
  }
}