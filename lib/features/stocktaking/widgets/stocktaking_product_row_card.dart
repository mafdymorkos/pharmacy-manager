import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pharmacy_manager/models/stocktaking_row_view_model.dart';

class StocktakingProductRowCard extends StatefulWidget {
  final StocktakingRowViewModel row;
  final bool isSessionCompleted;
  final Future<void> Function(int actualQty) onSaveCount;
  final Future<void> Function() onApplyAdjustment;

  const StocktakingProductRowCard({
    super.key,
    required this.row,
    required this.isSessionCompleted,
    required this.onSaveCount,
    required this.onApplyAdjustment,
  });

  @override
  State<StocktakingProductRowCard> createState() =>
      _StocktakingProductRowCardState();
}

class _StocktakingProductRowCardState extends State<StocktakingProductRowCard> {
  late final TextEditingController _controller;
  bool _saving = false;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.row.actualQuantity?.toString() ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant StocktakingProductRowCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextValue = widget.row.actualQuantity?.toString() ?? '';
    if (oldWidget.row.actualQuantity != widget.row.actualQuantity &&
        _controller.text != nextValue) {
      _controller.text = nextValue;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _statusColor() {
    if (widget.row.adjusted) return Colors.green;
    if (!widget.row.isCounted) return Colors.grey;
    if (widget.row.isMatch) return Colors.green;
    if (widget.row.isShortage) return Colors.redAccent;
    if (widget.row.isExcess) return Colors.orange;
    return Colors.grey;
  }

  IconData _statusIcon() {
    if (widget.row.adjusted) return Icons.verified_rounded;
    if (!widget.row.isCounted) return Icons.radio_button_unchecked_rounded;
    if (widget.row.isMatch) return Icons.task_alt_rounded;
    if (widget.row.isShortage) return Icons.south_rounded;
    if (widget.row.isExcess) return Icons.north_rounded;
    return Icons.info_outline_rounded;
  }

  Future<void> _handleSave() async {
    final actual = int.tryParse(_controller.text.trim());

    if (actual == null || actual < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid actual quantity')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await widget.onSaveCount(actual);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _handleAdjustment() async {
    setState(() => _applying = true);

    try {
      await widget.onApplyAdjustment();
    } finally {
      if (mounted) {
        setState(() => _applying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor();
    final readOnly = widget.isSessionCompleted || widget.row.adjusted;

    return Card(
      elevation: 1.3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(_statusIcon(), color: statusColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.row.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.row.company ?? 'No company',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    widget.row.status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _InfoBox(
                    title: 'System Qty',
                    value: '${widget.row.systemQuantity}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _InfoBox(
                    title: 'Difference',
                    value: widget.row.difference?.toString() ?? '--',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              readOnly: readOnly,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Actual Quantity',
                hintText: 'Enter counted quantity',
                prefixIcon: const Icon(Icons.edit_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            if (widget.row.adjusted &&
                (widget.row.adjustmentInvoiceId ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Adjustment linked to invoice: ${widget.row.adjustmentInvoiceId}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton.icon(
                  onPressed: (_saving || readOnly) ? null : _handleSave,
                  icon:
                      _saving
                          ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.save_rounded),
                  label: const Text('Save Count'),
                ),
                OutlinedButton.icon(
                  onPressed:
                      (_applying ||
                              widget.isSessionCompleted ||
                              !widget.row.needsAdjustment ||
                              widget.row.recordId == null)
                          ? null
                          : _handleAdjustment,
                  icon:
                      _applying
                          ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.sync_alt_rounded),
                  label: const Text('Apply Adjustment'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final String title;
  final String value;

  const _InfoBox({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.grey[700], fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
