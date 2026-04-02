import 'package:flutter/material.dart';
import 'package:pharmacy_manager/models/saved_invoice_filter_type.dart';


class SavedInvoicesFilterChips extends StatelessWidget {
  final SavedInvoiceFilterType selectedFilter;
  final ValueChanged<SavedInvoiceFilterType> onChanged;

  const SavedInvoicesFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: 'All',
            selected: selectedFilter == SavedInvoiceFilterType.all,
            onTap: () => onChanged(SavedInvoiceFilterType.all),
          ),
          _FilterChip(
            label: 'Purchase',
            selected: selectedFilter == SavedInvoiceFilterType.purchase,
            onTap: () => onChanged(SavedInvoiceFilterType.purchase),
          ),
          _FilterChip(
            label: 'Sale',
            selected: selectedFilter == SavedInvoiceFilterType.sale,
            onTap: () => onChanged(SavedInvoiceFilterType.sale),
          ),
          _FilterChip(
            label: 'Transfer',
            selected: selectedFilter == SavedInvoiceFilterType.transfer,
            onTap: () => onChanged(SavedInvoiceFilterType.transfer),
          ),
          _FilterChip(
            label: 'Return',
            selected: selectedFilter == SavedInvoiceFilterType.returnInvoice,
            onTap: () => onChanged(SavedInvoiceFilterType.returnInvoice),
          ),
          _FilterChip(
            label: 'Adjustment',
            selected: selectedFilter == SavedInvoiceFilterType.adjustment,
            onTap: () => onChanged(SavedInvoiceFilterType.adjustment),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}