import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';

import 'package:pharmacy_manager/features/products/product_form_screen.dart';
import 'package:pharmacy_manager/features/products/widgets/product_actions_fab.dart';
import 'package:pharmacy_manager/models/batch_model.dart';

import 'package:pharmacy_manager/providers/batch_provider.dart';
import 'package:pharmacy_manager/providers/product_details_provider.dart';
import 'package:pharmacy_manager/providers/product_provider.dart';
import 'package:pharmacy_manager/providers/product_stock_provider.dart';

import '../../core/widgets/app_scaffold.dart';

import 'widgets/product_header_card.dart';
import 'widgets/stock_summary_card.dart';
import 'widgets/batches_section.dart';
import 'widgets/batches_filters.dart';
import 'widgets/notes_card.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  final String pharmacyId;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    required this.pharmacyId,
  });

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  final Set<BatchFilterType> activeFilters = {};

  void _onFilterChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailsProvider(widget.productId));

    final stockAsync = ref.watch(
      productStockProvider((
        productId: widget.productId,
        pharmacyId: widget.pharmacyId,
      )),
    );

    final batchesAsync = ref.watch(
      productBatchesProvider((
        productId: widget.productId,
        pharmacyId: widget.pharmacyId,
      )),
    );

    return productAsync.when(
      loading:
          () => const AppScaffold(
            title: 'Product Details',
            body: AppPageLoading(),
          ),
      error:
          (e, _) => AppScaffold(
            title: 'Product Details',
            body: AppPageError(error: e),
          ),
      data: (product) {
        return AppScaffold(
          title: 'Product Details',
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ProductHeaderCard(
                name: product.name,
                company: product.company ?? '',
                sellPrice: product.sellPrice,
                lowStock: (stockAsync.value ?? 0) < product.reorderLevel,
              ),
              const SizedBox(height: 16),

              stockAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error:
                    (e, _) => AppInlineError(
                      error: e,
                      onRetry: () {
                        ref.invalidate(
                          productStockProvider((
                            productId: widget.productId,
                            pharmacyId: widget.pharmacyId,
                          )),
                        );
                      },
                    ),
                data: (stock) {
                  return StockSummaryCard(
                    total: stock,
                    reorderLevel: product.reorderLevel,
                  );
                },
              ),

              const SizedBox(height: 16),

              BatchesFilters(
                activeFilters: activeFilters,
                onFilterChanged: _onFilterChanged,
              ),

              const SizedBox(height: 16),

              batchesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error:
                    (e, _) => AppInlineError(
                      error: e,
                      onRetry: () {
                        ref.invalidate(
                          productBatchesProvider((
                            productId: widget.productId,
                            pharmacyId: widget.pharmacyId,
                          )),
                        );
                      },
                    ),
                data: (batches) {
                  final filteredBatches = _applyFilters(batches);

                  return BatchesSection(
                    batches: filteredBatches,
                    pharmacyId: widget.pharmacyId,
                  );
                },
              ),

              if (product.notes?.isNotEmpty == true) ...[
                const SizedBox(height: 16),
                NotesCard(notes: product.notes!),
              ],
            ],
          ),
          floatingActionButton: ProductActionsFab(
            onEdit: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => ProductFormScreen(
                        product: product,
                        pharmacyId: widget.pharmacyId,
                      ),
                ),
              );

              if (result == true) {
                ref.invalidate(productDetailsProvider(widget.productId));
                ref.invalidate(
                  productStockProvider((
                    productId: widget.productId,
                    pharmacyId: widget.pharmacyId,
                  )),
                );
                ref.invalidate(
                  productBatchesProvider((
                    productId: widget.productId,
                    pharmacyId: widget.pharmacyId,
                  )),
                );
                ref.invalidate(
                  productListByPharmacyProvider(widget.pharmacyId),
                );
              }
            },
            onDelete: () {
              _confirmDelete(context, product.id);
            },
          ),
        );
      },
    );
  }

  /// 🔥 فلترة الباتشات
  List<BatchModel> _applyFilters(List<BatchModel> batches) {
    if (activeFilters.isEmpty) {
      return batches.where((b) => b.quantity > 0).toList();
    }

    final now = DateTime.now();

    return batches.where((b) {
      final isExpired = b.expiryDate.isBefore(now);

      final expiringSoon =
          !isExpired && b.expiryDate.difference(now).inDays <= 60;

      final isOutOfStock = b.quantity <= 0;

      final lowStock = b.quantity <= 5;

      final isPaused = b.isPaused;

      final isActive = !isPaused && !isExpired;

      // 🔥 AND Logic
      for (final filter in activeFilters) {
        switch (filter) {
          case BatchFilterType.expiringSoon:
            if (!expiringSoon) return false;
            break;

          case BatchFilterType.lowStock:
            if (!lowStock) return false;
            break;

          case BatchFilterType.outOfStock:
            if (!isOutOfStock) return false;
            break;

          case BatchFilterType.expired:
            if (!isExpired) return false;
            break;

          case BatchFilterType.paused:
            if (!isPaused) return false;
            break;

          case BatchFilterType.active:
            if (!isActive) return false;
            break;
        }
      }

      return true;
    }).toList();
  }

  void _confirmDelete(BuildContext context, String productId) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Delete Product'),
          content: const Text('Are you sure you want to delete this product?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => _onDelete(context),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _onDelete(BuildContext dialogContext) async {
    final notifier = ref.read(
      productListByPharmacyProvider(widget.pharmacyId).notifier,
    );

    final scaffoldContext = context;
    final error = await notifier.deleteProduct(widget.productId);

    if (!mounted) return;
    // ignore: use_build_context_synchronously
    Navigator.of(dialogContext).pop();

    if (!mounted) return;

    if (error != null) {
      // ignore: use_build_context_synchronously
      showAppErrorSnackBar(scaffoldContext, error);
      return;
    }

    if (!mounted) return;
    // ignore: use_build_context_synchronously
    Navigator.of(scaffoldContext).pop(true);
  }
}
