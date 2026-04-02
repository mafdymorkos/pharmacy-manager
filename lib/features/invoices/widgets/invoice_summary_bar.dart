import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/primary_button.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/section_title.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_type.dart';
import 'package:pharmacy_manager/providers/invoice_provider.dart';

class InvoiceSummaryBar extends StatelessWidget {
  final Future<void> Function() onSave;
  final InvoiceType type;

  const InvoiceSummaryBar({
    super.key,
    required this.onSave,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: const [BoxShadow(blurRadius: 10, color: Colors.black12)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InvoiceSummary(type: type),
          const SizedBox(height: 12),
          PrimaryButton(text: "Save Invoice", onPressed: onSave),
        ],
      ),
    );
  }
}

class _InvoiceSummary extends ConsumerWidget {
  final InvoiceType type;

  const _InvoiceSummary({required this.type});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(invoiceProvider);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SectionTitle('Items: ${state.items.length}', fontSize: 16),
              if (type != InvoiceType.transfer &&
                  type != InvoiceType.adjustment)
                SectionTitle('Total: ${state.total}', fontSize: 18),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SectionTitle('Quantity: ${state.totalQty}', fontSize: 16),
              if (type == InvoiceType.sale)
                SectionTitle(
                  'Total Profit: ${state.totalProfit}',
                  fontSize: 18,
                ),
            ],
          ),
        ],
      ),
    );
  }
}