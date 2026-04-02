import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/app_scaffold.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/domain/invoices/complete_invoice_request.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_type.dart';
import 'package:pharmacy_manager/features/stocktaking/stocktaking_filter_type.dart';
import 'package:pharmacy_manager/features/stocktaking/widgets/stocktaking_excess_adjustment_dialog.dart';
import 'package:pharmacy_manager/features/stocktaking/widgets/stocktaking_product_row_card.dart';
import 'package:pharmacy_manager/features/stocktaking/widgets/stocktaking_session_filters_card.dart';
import 'package:pharmacy_manager/features/stocktaking/widgets/stocktaking_session_header.dart';
import 'package:pharmacy_manager/features/stocktaking/widgets/stocktaking_session_summary_section.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';
import 'package:pharmacy_manager/models/stocktaking_row_view_model.dart';
import 'package:pharmacy_manager/models/stocktaking_session_summary_model.dart';
import 'package:pharmacy_manager/providers/complete_invoice_provider.dart';
import 'package:pharmacy_manager/providers/invoice_refresh_helper.dart';
import 'package:pharmacy_manager/providers/product_provider.dart';
import 'package:pharmacy_manager/providers/stocktaking_provider.dart';

class StocktakingSessionScreen extends ConsumerStatefulWidget {
  final String pharmacyId;
  final String pharmacyName;
  final String sessionId;

  const StocktakingSessionScreen({
    super.key,
    required this.pharmacyId,
    required this.pharmacyName,
    required this.sessionId,
  });

  @override
  ConsumerState<StocktakingSessionScreen> createState() =>
      _StocktakingSessionScreenState();
}

class _StocktakingSessionScreenState
    extends ConsumerState<StocktakingSessionScreen> {
  String searchQuery = '';
  StocktakingFilterType selectedFilter = StocktakingFilterType.all;
  bool completingSession = false;

  List<StocktakingRowViewModel> _buildRows({
    required List<dynamic> products,
    required List<dynamic> records,
  }) {
    final recordsMap = {for (final record in records) record.productId: record};

    final rows =
        products.map<StocktakingRowViewModel>((product) {
          return StocktakingRowViewModel.fromProductAndRecord(
            product,
            recordsMap[product.id],
          );
        }).toList();

    rows.sort((a, b) {
      if (a.needsAdjustment != b.needsAdjustment) {
        return a.needsAdjustment ? -1 : 1;
      }
      if (a.isCounted != b.isCounted) {
        return a.isCounted ? -1 : 1;
      }
      return a.productName.toLowerCase().compareTo(b.productName.toLowerCase());
    });

    return rows;
  }

  List<StocktakingRowViewModel> _filterRows(
    List<StocktakingRowViewModel> rows,
  ) {
    final q = searchQuery.trim().toLowerCase();

    return rows.where((row) {
      final matchesSearch =
          q.isEmpty ||
          row.productName.toLowerCase().contains(q) ||
          (row.company ?? '').toLowerCase().contains(q);

      if (!matchesSearch) return false;

      switch (selectedFilter) {
        case StocktakingFilterType.all:
          return true;
        case StocktakingFilterType.counted:
          return row.isCounted;
        case StocktakingFilterType.match:
          return row.isMatch;
        case StocktakingFilterType.difference:
          return row.isCounted && (row.difference ?? 0) != 0;
        case StocktakingFilterType.shortage:
          return row.isShortage;
        case StocktakingFilterType.excess:
          return row.isExcess;
      }
    }).toList();
  }

  Future<void> _saveCount(StocktakingRowViewModel row, int actualQty) async {
    final repo = ref.read(stocktakingRepositoryProvider);

    await repo.upsertCount(
      sessionId: widget.sessionId,
      pharmacyId: widget.pharmacyId,
      productId: row.productId,
      systemQuantity: row.systemQuantity,
      actualQuantity: actualQty,
    );

    ref.invalidate(stocktakingSessionRecordsProvider(widget.sessionId));
    ref.invalidate(stocktakingSessionsProvider(widget.pharmacyId));

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${row.productName} count saved')));
  }

  Future<void> _applyAdjustment(StocktakingRowViewModel row) async {
    if (row.recordId == null || row.difference == null || row.difference == 0) {
      return;
    }

    final completeInvoice = ref.read(completeInvoiceUseCaseProvider);
    final stocktakingRepo = ref.read(stocktakingRepositoryProvider);

    if (row.isShortage) {
      final request = CompleteInvoiceRequest(
        type: InvoiceType.adjustment,
        pharmacyId: widget.pharmacyId,
        notes: 'Stocktaking shortage correction - session ${widget.sessionId}',
        items: [
          InvoiceItem(
            productId: row.productId,
            productName: row.productName,
            company: row.company,
            quantity: row.difference!.abs(),
            batchId: null,
            isIncrease: false,
          ),
        ],
      );

      final invoiceId = await completeInvoice(request);

      await stocktakingRepo.markRecordAdjusted(
        recordId: row.recordId!,
        adjustmentInvoiceId: invoiceId,
      );
    } else if (row.isExcess) {
      final data = await showStocktakingExcessAdjustmentDialog(context);
      if (data == null) return;

      final request = CompleteInvoiceRequest(
        type: InvoiceType.adjustment,
        pharmacyId: widget.pharmacyId,
        notes: 'Stocktaking excess correction - session ${widget.sessionId}',
        items: [
          InvoiceItem(
            productId: row.productId,
            productName: row.productName,
            company: row.company,
            quantity: row.difference!,
            costPrice: data.costPrice,
            expiry: data.expiryDate,
            isIncrease: true,
          ),
        ],
      );

      final invoiceId = await completeInvoice(request);

      await stocktakingRepo.markRecordAdjusted(
        recordId: row.recordId!,
        adjustmentInvoiceId: invoiceId,
      );
    }

    invalidateAfterInvoiceSaved(
      ref,
      pharmacyId: widget.pharmacyId,
      productIds: [row.productId],
    );

    ref.invalidate(stocktakingSessionRecordsProvider(widget.sessionId));
    ref.invalidate(stocktakingSessionsProvider(widget.pharmacyId));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${row.productName} adjustment applied')),
    );
  }

  Future<void> _completeSession() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Complete Session'),
          content: const Text(
            'After completion, the session will become read-only. Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Complete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() => completingSession = true);

    try {
      await ref
          .read(stocktakingRepositoryProvider)
          .completeSession(widget.sessionId);

      ref.invalidate(stocktakingSessionProvider(widget.sessionId));
      ref.invalidate(stocktakingSessionsProvider(widget.pharmacyId));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session completed successfully')),
      );

      Navigator.pop(context);
    } finally {
      if (mounted) {
        setState(() => completingSession = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(
      stocktakingSessionProvider(widget.sessionId),
    );
    final recordsAsync = ref.watch(
      stocktakingSessionRecordsProvider(widget.sessionId),
    );
    final productsAsync = ref.watch(
      productListByPharmacyProvider(widget.pharmacyId),
    );

    return sessionAsync.when(
      loading:
          () => const AppScaffold(
            title: 'Stocktaking Session',
            body: AppPageLoading(),
          ),
      error:
          (e, _) => AppScaffold(
            title: 'Stocktaking Session',
            body: AppPageError(error: e),
          ),
      data: (session) {
        return AppScaffold(
          title: 'Stocktaking Session',
          body: productsAsync.when(
            loading: () => const AppPageLoading(),
            error:
                (e, _) => AppInlineError(
                  error: e,
                  onRetry: () {
                    ref
                        .read(
                          productListByPharmacyProvider(
                            widget.pharmacyId,
                          ).notifier,
                        )
                        .loadProducts();
                  },
                ),
            data:
                (products) => recordsAsync.when(
                  loading: () => const AppPageLoading(),
                  error:
                      (e, _) => AppInlineError(
                        error: e,
                        onRetry: () {
                          ref.invalidate(
                            stocktakingSessionRecordsProvider(widget.sessionId),
                          );
                        },
                      ),
                  data: (records) {
                    final rows = _buildRows(
                      products: products,
                      records: records,
                    );
                    final filteredRows = _filterRows(rows);
                    final summary = StocktakingSessionSummaryModel.fromRows(
                      rows,
                    );

                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        StocktakingSessionHeader(
                          pharmacyName: widget.pharmacyName,
                          sessionId: widget.sessionId,
                          isCompleted: session.isCompleted,
                        ),
                        const SizedBox(height: 16),
                        StocktakingSessionSummarySection(summary: summary),
                        const SizedBox(height: 16),
                        StocktakingSessionFiltersCard(
                          searchQuery: searchQuery,
                          selectedFilter: selectedFilter,
                          visibleCount: filteredRows.length,
                          totalCount: rows.length,
                          onSearchChanged: (value) {
                            setState(() => searchQuery = value);
                          },
                          onFilterChanged: (value) {
                            setState(() => selectedFilter = value);
                          },
                        ),
                        const SizedBox(height: 16),
                        if (filteredRows.isEmpty)
                          Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(24),
                              child: Column(
                                children: [
                                  Icon(Icons.search_off_rounded, size: 30),
                                  SizedBox(height: 10),
                                  Text(
                                    'No products found for the current filter',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Column(
                            children:
                                filteredRows.map((row) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: StocktakingProductRowCard(
                                      row: row,
                                      isSessionCompleted: session.isCompleted,
                                      onSaveCount:
                                          (actualQty) =>
                                              _saveCount(row, actualQty),
                                      onApplyAdjustment:
                                          () => _applyAdjustment(row),
                                    ),
                                  );
                                }).toList(),
                          ),
                        const SizedBox(height: 90),
                      ],
                    );
                  },
                ),
          ),
          bottomNavigationBar:
              session.isCompleted
                  ? null
                  : SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: ElevatedButton.icon(
                        onPressed: completingSession ? null : _completeSession,
                        icon:
                            completingSession
                                ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                : const Icon(Icons.task_alt_rounded),
                        label: const Text('Complete Session'),
                      ),
                    ),
                  ),
        );
      },
    );
  }
}
