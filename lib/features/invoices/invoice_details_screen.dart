import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/app_scaffold.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/features/invoices/widgets/return_invoice_item_dialog.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';
import 'package:pharmacy_manager/providers/invoice_refresh_helper.dart';
import 'package:pharmacy_manager/providers/pharmacy_provider.dart';
import 'package:pharmacy_manager/providers/saved_invoices_provider.dart';

class InvoiceDetailsScreen extends ConsumerWidget {
  final String invoiceId;
  final String invoiceType;

  const InvoiceDetailsScreen({
    super.key,
    required this.invoiceId,
    required this.invoiceType,
  });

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

  String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final returnedQtyAsync =
        invoiceType == 'out'
            ? ref.watch(returnedQuantitiesForInvoiceProvider(invoiceId))
            : null;
    final invoiceAsync = ref.watch(savedInvoiceByIdProvider(invoiceId));
    final itemsAsync = ref.watch(invoiceItemsProvider(invoiceId));

    return AppScaffold(
      title: 'Invoice Details',
      body: invoiceAsync.when(
        loading: () => const AppPageLoading(),
        error:
            (e, _) => AppPageError(
              error: e,
              onRetry: () {
                ref.invalidate(savedInvoiceByIdProvider(invoiceId));
              },
            ),
        data: (invoice) {
          return itemsAsync.when(
            loading: () => const AppPageLoading(),
            error:
                (e, _) => AppPageError(
                  error: e,
                  onRetry: () {
                    ref.invalidate(invoiceItemsProvider(invoiceId));
                  },
                ),
            data: (items) {
              if (invoice.type != 'out') {
                return _buildInvoiceContent(
                  context,
                  ref,
                  invoice,
                  items,
                  const {},
                );
              }

              return returnedQtyAsync!.when(
                loading: () => const AppPageLoading(),
                error:
                    (e, _) => AppPageError(
                      error: e,
                      onRetry: () {
                        ref.invalidate(
                          returnedQuantitiesForInvoiceProvider(invoiceId),
                        );
                      },
                    ),
                data: (returnedMap) {
                  return _buildInvoiceContent(
                    context,
                    ref,
                    invoice,
                    items,
                    returnedMap,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInvoiceContent(
    BuildContext context,
    WidgetRef ref,
    dynamic invoice,
    List<InvoiceItem> items,
    Map<String, int> returnedMap,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _InvoiceHeaderCard(
          typeLabel: _typeLabel(invoice.type),
          dateText: _formatDate(invoice.createdAt),
          totalAmount: invoice.totalAmount,
          totalCost: invoice.totalCost,
          profit: invoice.profit,
          notes: invoice.notes,
          invoiceType: invoice.type,
          fromPharmacyId: invoice.fromPharmacyId,
          toPharmacyId: invoice.toPharmacyId,
        ),
        const SizedBox(height: 16),
        _InvoiceItemsSummary(items: items, invoiceType: invoice.type),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const AppEmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'No items found',
            subtitle: 'This invoice does not contain any saved items.',
          )
        else
          ...items.map((item) {
            final returnedQty =
                item.id != null ? (returnedMap[item.id] ?? 0) : 0;
            final availableQty = item.quantity - returnedQty;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _InvoiceItemCard(
                item: item,
                invoiceType: invoice.type,
                returnedQuantity: returnedQty,
                availableToReturn: availableQty,
                onReturn:
                    invoice.type == 'out' && availableQty > 0
                        ? () => _handleReturn(
                          context,
                          ref,
                          invoice.pharmacyId,
                          item,
                          returnedQty,
                          availableQty,
                        )
                        : null,
              ),
            );
          }),
      ],
    );
  }

  Future<void> _handleReturn(
    BuildContext context,
    WidgetRef ref,
    String pharmacyId,
    InvoiceItem item,
    int returnedQuantity,
    int availableToReturn,
  ) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder:
          (_) => ReturnInvoiceItemDialog(
            item: item,
            returnedQuantity: returnedQuantity,
            availableToReturn: availableToReturn,
          ),
    );

    if (result == null) return;

    final qty = result['quantity'] as int;
    final notes = result['notes'] as String?;

    try {
      final useCase = ref.read(createReturnFromSaleItemUseCaseProvider);
      await useCase(
        pharmacyId: pharmacyId,
        sourceItem: item,
        quantity: qty,
        notes:
            notes?.isNotEmpty == true
                ? notes
                : 'Return from sale invoice ${item.invoiceId}',
      );

      invalidateAfterInvoiceSaved(
        ref,
        pharmacyId: pharmacyId,
        productIds: [item.productId],
      );

      invalidateAfterInvoiceSaved(
        ref,
        pharmacyId: pharmacyId,
        productIds: [item.productId],
      );

      if (!context.mounted) return;

      showAppSuccessSnackBar(context, 'Return saved successfully');
    } catch (e) {
      if (!context.mounted) return;
      showAppErrorSnackBar(context, e.toString());
    }
  }
}

class _InvoiceHeaderCard extends ConsumerWidget {
  final String typeLabel;
  final String dateText;
  final double totalAmount;
  final double totalCost;
  final double profit;
  final String? notes;
  final String invoiceType;
  final String? fromPharmacyId;
  final String? toPharmacyId;

  const _InvoiceHeaderCard({
    required this.typeLabel,
    required this.dateText,
    required this.totalAmount,
    required this.totalCost,
    required this.profit,
    required this.notes,
    required this.invoiceType,
    required this.fromPharmacyId,
    required this.toPharmacyId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSale = invoiceType == 'out';
    final isReturn = invoiceType == 'return';
    final isTransfer = invoiceType == 'transfer';

    final showFinancialTotals =
        invoiceType == 'in' || invoiceType == 'return' || invoiceType == 'out';

    final fromPharmacyAsync =
        isTransfer && fromPharmacyId != null
            ? ref.watch(pharmacyDetailsProvider(fromPharmacyId!))
            : null;

    final toPharmacyAsync =
        isTransfer && toPharmacyId != null
            ? ref.watch(pharmacyDetailsProvider(toPharmacyId!))
            : null;

    String fromName = fromPharmacyId ?? '-';
    String toName = toPharmacyId ?? '-';

    if (fromPharmacyAsync?.hasValue == true) {
      fromName = fromPharmacyAsync!.value!.name;
    }

    if (toPharmacyAsync?.hasValue == true) {
      toName = toPharmacyAsync!.value!.name;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              typeLabel,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Date: $dateText'),

            if (isTransfer) ...[
              const SizedBox(height: 8),
              Text('From Pharmacy: $fromName'),
              Text('To Pharmacy: $toName'),
            ],

            const SizedBox(height: 8),

            if (showFinancialTotals) ...[
              Text('Total Amount: $totalAmount'),
              Text('Total Cost: $totalCost'),
            ],

            if (isSale || isReturn)
              Text(
                'Profit: $profit',
                style: TextStyle(
                  color: profit < 0 ? Colors.red : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),

            if (notes?.isNotEmpty == true) ...[
              const SizedBox(height: 8),
              Text('Notes: $notes'),
            ],
          ],
        ),
      ),
    );
  }
}

class _InvoiceItemsSummary extends StatelessWidget {
  final List<InvoiceItem> items;
  final String invoiceType;

  const _InvoiceItemsSummary({required this.items, required this.invoiceType});

  @override
  Widget build(BuildContext context) {
    final totalQty = items.fold<int>(0, (sum, e) => sum + e.quantity);
    final totalProfit = items.fold<double>(0, (sum, e) => sum + e.profit);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Items: ${items.length}',
              style: const TextStyle(fontSize: 14),
            ),
            Text('Quantity: $totalQty', style: const TextStyle(fontSize: 14)),
            if (invoiceType == 'out' || invoiceType == 'return')
              Text(
                'Profit: $totalProfit',
                style: TextStyle(
                  fontSize: 14,
                  color: totalProfit < 0 ? Colors.red : Colors.green,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceItemCard extends StatelessWidget {
  final InvoiceItem item;
  final String invoiceType;
  final int returnedQuantity;
  final int availableToReturn;
  final VoidCallback? onReturn;

  const _InvoiceItemCard({
    required this.item,
    required this.invoiceType,
    required this.returnedQuantity,
    required this.availableToReturn,
    this.onReturn,
  });

  String _formatDate(DateTime? d) {
    if (d == null) return '-';
    return '${d.day}/${d.month}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isSale = invoiceType == 'out';
    final isReturn = invoiceType == 'return';
    final isAdjustment = invoiceType == 'adjustment';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.productName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Qty: ${item.quantity}', style: const TextStyle(fontSize: 14)),
            if (isSale || isReturn) ...[
              Text(
                'Returned Qty: $returnedQuantity',
                style: const TextStyle(fontSize: 14, color: Colors.orange),
              ),
              Text(
                'Available to Return: $availableToReturn',
                style: const TextStyle(fontSize: 14, color: Colors.blue),
              ),
            ],
            if (item.company?.isNotEmpty == true)
              Text(
                'Company: ${item.company}',
                style: const TextStyle(fontSize: 14),
              ),
            if (item.batchId != null)
              Text(
                'Batch: ${item.batchId}',
                style: const TextStyle(fontSize: 14),
              ),
            if (item.costPrice != null)
              Text(
                'Cost: ${item.costPrice} EGP',
                style: const TextStyle(fontSize: 14),
              ),
            if (item.sellPrice != null)
              Text(
                'Sell: ${item.sellPrice} EGP',
                style: const TextStyle(fontSize: 14),
              ),
            if (item.expiry != null)
              Text('Expiry: ${_formatDate(item.expiry)}'),
            if (isSale) ...[
              Text('Line Cost: ${item.totalCost} EGP'),
              Text('Line Total: ${item.totalSell} EGP'),
              Text(
                'Profit: ${item.profit} EGP',
                style: TextStyle(
                  color: item.profit < 0 ? Colors.red : Colors.green,
                ),
              ),
              if (isSale && availableToReturn > 0 && onReturn != null) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: onReturn,
                    icon: const Icon(Icons.undo_rounded),
                    label: const Text('Return'),
                  ),
                ),
              ],
            ],
            if (isAdjustment && item.isIncrease != null)
              Text(
                item.isIncrease! ? 'Adjustment In' : 'Adjustment Out',
                style: const TextStyle(color: Colors.blue),
              ),
          ],
        ),
      ),
    );
  }
}
