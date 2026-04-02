import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/app_scaffold.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/features/invoices/invoice_details_screen.dart';
import 'package:pharmacy_manager/features/invoices/widgets/saved_invoices_widgets/saved_invoice_card.dart';
import 'package:pharmacy_manager/features/invoices/widgets/saved_invoices_widgets/saved_invoices_count_card.dart';
import 'package:pharmacy_manager/features/invoices/widgets/saved_invoices_widgets/saved_invoices_date_range_card.dart';
import 'package:pharmacy_manager/features/invoices/widgets/saved_invoices_widgets/saved_invoices_filter_chips.dart';
import 'package:pharmacy_manager/models/saved_invoice_filter_type.dart';
import 'package:pharmacy_manager/models/saved_invoice_model.dart';
import 'package:pharmacy_manager/providers/saved_invoices_provider.dart';

class SavedInvoicesScreen extends ConsumerStatefulWidget {
  final String pharmacyId;
  final String pharmacyName;

  const SavedInvoicesScreen({
    super.key,
    required this.pharmacyId,
    required this.pharmacyName,
  });

  @override
  ConsumerState<SavedInvoicesScreen> createState() =>
      _SavedInvoicesScreenState();
}

class _SavedInvoicesScreenState extends ConsumerState<SavedInvoicesScreen> {
  SavedInvoiceFilterType selectedFilter = SavedInvoiceFilterType.all;
  DateTime? startDate;
  DateTime? endDate;

  String _typeLabel(String type) {
    switch (type) {
      case 'in':
        return 'Purchase';
      case 'out':
        return 'Sale';
      case 'transfer':
        return 'Transfer';
      case 'return':
        return 'Return';
      case 'adjustment':
        return 'Adjustment';
      default:
        return type;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'in':
        return Icons.add_shopping_cart;
      case 'out':
        return Icons.point_of_sale;
      case 'transfer':
        return Icons.swap_horiz;
      case 'return':
        return Icons.assignment_return;
      case 'adjustment':
        return Icons.tune;
      default:
        return Icons.receipt_long;
    }
  }

  bool _matchesFilter(SavedInvoiceModel invoice) {
    switch (selectedFilter) {
      case SavedInvoiceFilterType.all:
        return true;
      case SavedInvoiceFilterType.purchase:
        return invoice.type == 'in';
      case SavedInvoiceFilterType.sale:
        return invoice.type == 'out';
      case SavedInvoiceFilterType.transfer:
        return invoice.type == 'transfer';
      case SavedInvoiceFilterType.returnInvoice:
        return invoice.type == 'return';
      case SavedInvoiceFilterType.adjustment:
        return invoice.type == 'adjustment';
    }
  }

  bool _matchesDateRange(SavedInvoiceModel invoice) {
    final invoiceDate = DateTime(
      invoice.createdAt.year,
      invoice.createdAt.month,
      invoice.createdAt.day,
    );

    if (startDate != null) {
      final start = DateTime(startDate!.year, startDate!.month, startDate!.day);
      if (invoiceDate.isBefore(start)) return false;
    }

    if (endDate != null) {
      final end = DateTime(endDate!.year, endDate!.month, endDate!.day);
      if (invoiceDate.isAfter(end)) return false;
    }

    return true;
  }

  List<SavedInvoiceModel> _applyFilters(List<SavedInvoiceModel> invoices) {
    return invoices.where(_matchesFilter).where(_matchesDateRange).toList();
  }

  String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2500),
    );

    if (picked != null) {
      setState(() {
        startDate = picked;

        if (endDate != null && endDate!.isBefore(startDate!)) {
          endDate = startDate;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate ?? startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2500),
    );

    if (picked != null) {
      setState(() {
        endDate = picked;

        if (startDate != null && endDate!.isBefore(startDate!)) {
          startDate = endDate;
        }
      });
    }
  }

  void _clearDateRange() {
    setState(() {
      startDate = null;
      endDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final invoicesAsync = ref.watch(savedInvoicesProvider(widget.pharmacyId));

    return AppScaffold(
      title: '${widget.pharmacyName} Invoices',
      body: invoicesAsync.when(
        loading: () => const AppPageLoading(),
        error:
            (e, _) => AppPageError(
              error: e,
              onRetry: () {
                ref.invalidate(savedInvoicesProvider(widget.pharmacyId));
              },
            ),
        data: (invoices) {
          final filteredInvoices = _applyFilters(invoices);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: SavedInvoicesCountCard(
                  visibleCount: filteredInvoices.length,
                  totalCount: invoices.length,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SavedInvoicesDateRangeCard(
                  startDate: startDate,
                  endDate: endDate,
                  onPickStartDate: _pickStartDate,
                  onPickEndDate: _pickEndDate,
                  onClear: _clearDateRange,
                  formatDate: _formatDate,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SavedInvoicesFilterChips(
                  selectedFilter: selectedFilter,
                  onChanged: (filter) {
                    setState(() {
                      selectedFilter = filter;
                    });
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child:
                    filteredInvoices.isEmpty
                        ? const AppEmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No invoices found',
                          subtitle: 'Try changing the filters or date range.',
                        )
                        : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredInvoices.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final invoice = filteredInvoices[index];

                            return SavedInvoiceCard(
                              invoice: invoice,
                              typeLabel: _typeLabel(invoice.type),
                              icon: _typeIcon(invoice.type),
                              formattedDate: _formatDate(invoice.createdAt),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => InvoiceDetailsScreen(
                                          invoiceId: invoice.id,
                                          invoiceType: invoice.type,
                                        ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
              ),
            ],
          );
        },
      ),
    );
  }
}
