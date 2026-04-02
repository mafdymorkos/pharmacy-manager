import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/error_mapper.dart';

import 'package:pharmacy_manager/core/widgets/app_scaffold.dart';
import 'package:pharmacy_manager/features/products/product_list_screen.dart';
import 'package:pharmacy_manager/models/product_with_stats_model.dart';
import 'package:pharmacy_manager/models/report_query_model.dart';
import 'package:pharmacy_manager/providers/product_provider.dart';
import 'package:pharmacy_manager/providers/reports_provider.dart';

import 'package:pharmacy_manager/features/reports/widgets/reports_block_title.dart';
import 'package:pharmacy_manager/features/reports/widgets/reports_header_card.dart';
import 'package:pharmacy_manager/features/reports/widgets/reports_operational_card.dart';
import 'package:pharmacy_manager/features/reports/widgets/reports_states.dart';
import 'package:pharmacy_manager/features/reports/widgets/reports_summary_section.dart';
import 'package:pharmacy_manager/features/reports/widgets/reports_top_selling_section.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  final String pharmacyId;
  final String pharmacyName;

  const ReportsScreen({
    super.key,
    required this.pharmacyId,
    required this.pharmacyName,
  });

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportRange selectedRange = ReportRange.last30Days;
  DateTime? customStartDate;
  DateTime? customEndDate;

  Future<void> _refreshAll() async {
    final query = ReportQueryModel(
      pharmacyId: widget.pharmacyId,
      range: selectedRange,
      customStartDate: customStartDate,
      customEndDate: customEndDate,
    );

    await Future.wait([
      ref.refresh(reportSummaryProvider(query).future),
      ref.refresh(topSellingProductsProvider(query).future),
      ref
          .read(productListByPharmacyProvider(widget.pharmacyId).notifier)
          .loadProducts(),
    ]);
  }

  Future<void> _pickCustomDateRange() async {
    final now = DateTime.now();

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
      initialDateRange:
          customStartDate != null && customEndDate != null
              ? DateTimeRange(start: customStartDate!, end: customEndDate!)
              : null,
    );

    if (picked == null) return;

    setState(() {
      selectedRange = ReportRange.custom;
      customStartDate = picked.start;
      customEndDate = picked.end;
    });
  }

  List<ProductWithStatsModel> _getLowStock(
    List<ProductWithStatsModel> products,
  ) {
    return products
        .where((p) => p.stock <= p.reorderLevel && p.stock != 0)
        .toList()
      ..sort((a, b) => a.stock.compareTo(b.stock));
  }

  List<ProductWithStatsModel> _getExpiringSoon(
    List<ProductWithStatsModel> products,
  ) {
    final now = DateTime.now();
    final limit = now.add(const Duration(days: 30));

    return products.where((p) {
        if (p.nearestExpiry == null) return false;
        return p.nearestExpiry!.isAfter(now) &&
            p.nearestExpiry!.isBefore(limit);
      }).toList()
      ..sort((a, b) => a.nearestExpiry!.compareTo(b.nearestExpiry!));
  }

  String _money(double value) => value.toStringAsFixed(2);

  String _date(DateTime date) => '${date.day}/${date.month}/${date.year}';

  @override
  Widget build(BuildContext context) {
    final query = ReportQueryModel(
      pharmacyId: widget.pharmacyId,
      range: selectedRange,
      customStartDate: customStartDate,
      customEndDate: customEndDate,
    );

    final summaryAsync = ref.watch(reportSummaryProvider(query));
    final topSellingAsync = ref.watch(topSellingProductsProvider(query));
    final productsAsync = ref.watch(
      productListByPharmacyProvider(widget.pharmacyId),
    );

    final colorScheme = Theme.of(context).colorScheme;

    return AppScaffold(
      title: 'Reports',
      body: RefreshIndicator(
        onRefresh: _refreshAll,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ReportsHeaderCard(
              pharmacyName: widget.pharmacyName,
              rangeLabel: selectedRange.label,
            ),
            const SizedBox(height: 16),

            const ReportsBlockTitle(
              title: 'Report Period',
              subtitle:
                  'This affects sales, purchases, profit, and top products.',
            ),
            const SizedBox(height: 10),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          ReportRange.values.map((range) {
                            final selected = range == selectedRange;

                            return ChoiceChip(
                              label: Text(range.label),
                              selected: selected,
                              onSelected: (_) {
                                setState(() {
                                  selectedRange = range;
                                  if (range != ReportRange.custom) {
                                    customStartDate = null;
                                    customEndDate = null;
                                  }
                                });
                              },
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _pickCustomDateRange,
                      icon: const Icon(Icons.date_range_rounded),
                      label: Text(
                        selectedRange == ReportRange.custom &&
                                customStartDate != null &&
                                customEndDate != null
                            ? '${_date(customStartDate!)} → ${_date(customEndDate!)}'
                            : 'Select Custom Range',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const ReportsBlockTitle(
              title: 'Summary',
              subtitle:
                  'The most important financial numbers for the selected period.',
            ),
            const SizedBox(height: 10),

            summaryAsync.when(
              loading: () => const ReportsLoadingCard(),
              error: (e, _) => ReportsErrorCard(message: getErrorMessage(e)),
              data:
                  (summary) =>
                      ReportsSummarySection(summary: summary, money: _money),
            ),

            const SizedBox(height: 20),

            const ReportsBlockTitle(
              title: 'Top Selling Products',
              subtitle: 'Based on saved sale invoice items only.',
            ),
            const SizedBox(height: 10),

            topSellingAsync.when(
              loading: () => const ReportsLoadingCard(),
              error: (e, _) => ReportsErrorCard(message: getErrorMessage(e)),
              data:
                  (items) => ReportsTopSellingSection(
                    items: items,
                    money: _money,
                    colorScheme: colorScheme,
                  ),
            ),

            const SizedBox(height: 20),

            const ReportsBlockTitle(
              title: 'Operational Overview',
              subtitle:
                  'Current stock status. This section is not affected by the date filter.',
            ),
            const SizedBox(height: 10),

            productsAsync.when(
              loading: () => const ReportsLoadingCard(),
              error: (e, _) => ReportsErrorCard(message: getErrorMessage(e)),
              data: (products) {
                final lowStock = _getLowStock(products);
                final expiringSoon = _getExpiringSoon(products);

                return Column(
                  children: [
                    ReportsOperationalCard(
                      title: 'Low Stock',
                      icon: Icons.warning_amber_rounded,
                      count: lowStock.length,
                      accentColor: Colors.orange,
                      emptyText: 'No low stock items right now.',
                      previewItems:
                          lowStock.take(4).map((p) {
                            return ReportsPreviewItem(
                              title: p.name,
                              subtitle: p.company ?? 'No company',
                              trailing:
                                  'Stock ${p.stock} / Reorder ${p.reorderLevel}',
                            );
                          }).toList(),
                      onOpenPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => ProductListScreen(
                                  pharmacyId: widget.pharmacyId,
                                  pharmacyName: widget.pharmacyName,
                                ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    ReportsOperationalCard(
                      title: 'Expiring Soon',
                      icon: Icons.event_busy_rounded,
                      count: expiringSoon.length,
                      accentColor: Colors.redAccent,
                      emptyText: 'No products expiring within 30 days.',
                      previewItems:
                          expiringSoon.take(4).map((p) {
                            return ReportsPreviewItem(
                              title: p.name,
                              subtitle: p.company ?? 'No company',
                              trailing: _date(p.nearestExpiry!),
                            );
                          }).toList(),
                      onOpenPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => ProductListScreen(
                                  pharmacyId: widget.pharmacyId,
                                  pharmacyName: widget.pharmacyName,
                                ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
