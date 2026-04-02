import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/features/products/product_detail_screen.dart';
import 'package:pharmacy_manager/features/products/product_form_screen.dart';
import 'package:pharmacy_manager/models/product_with_stats_model.dart';
import 'package:pharmacy_manager/providers/product_provider.dart';
import '../../core/widgets/app_scaffold.dart';
import 'widgets/product_card.dart';
import 'widgets/product_filters.dart';

// Enum for filters
enum FilterType { lowStock, expiringSoon }

class ProductListScreen extends ConsumerStatefulWidget {
  final String pharmacyId;
  final String? pharmacyName;
  const ProductListScreen({
    super.key,
    required this.pharmacyId,
    this.pharmacyName,
  });

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  // ======================= State Variables =======================
  late FocusNode _searchFocusNode;
  bool _isSearching = false;

  final TextEditingController _searchController = TextEditingController();
  Set<FilterType> activeFilters = {};

  @override
  void initState() {
    super.initState();

    _searchFocusNode = FocusNode();
    _searchFocusNode.addListener(() {
      setState(() {
        _isSearching = _searchFocusNode.hasFocus;
      });
    });

    // 👇 ده المهم
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // ================== Build ==================
  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(
      productListByPharmacyProvider(widget.pharmacyId),
    );

    return AppScaffold(
      title: 'Products of ${widget.pharmacyName ?? ''}',

      body: productState.when(
  loading: () => const AppPageLoading(),
  error: (e, _) => AppPageError(
    error: e,
    onRetry: () {
      ref
          .read(productListByPharmacyProvider(widget.pharmacyId).notifier)
          .loadProducts();
    },
  ),
  data: (products) {
    final filtered = _applyFiltersFromProvider(products);

    if (products.isEmpty) {
      return const AppEmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No products yet',
        subtitle: 'Add your first product to start tracking stock.',
      );
    }

    return Column(
      children: [
        ProductFilters(
          searchController: _searchController,
          searchFocusNode: _searchFocusNode,
          isSearching: _isSearching,
          activeFilters: activeFilters,
          onFilterChanged: () {
            setState(() {});
          },
        ),
        Expanded(
          child: filtered.isEmpty
              ? const AppEmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matching products',
                  subtitle: 'Try changing the search text or filters.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final product = filtered[index];

                    return ProductCard(
                      product: product,
                      onTapFN: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(
                              productId: product.id,
                              pharmacyId: widget.pharmacyId,
                            ),
                          ),
                        );
                      },
                      delProductFN: () {
                        _onDelete(product.id);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  },
),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductFormScreen(pharmacyId: widget.pharmacyId),
            ),
          );

          if (result == true) {
            ref.invalidate(productListByPharmacyProvider(widget.pharmacyId));
          }
        },

        child: const Icon(Icons.add),
      ),
    );
  }

  List<ProductWithStatsModel> _applyFiltersFromProvider(
    List<ProductWithStatsModel> products,
  ) {
    final search = _searchController.text.toLowerCase();

    var temp =
        products.where((p) {
          return p.name.toLowerCase().contains(search) ||
              (p.company ?? '').toLowerCase().contains(search);
        }).toList();

    // Low Stock
    if (activeFilters.contains(FilterType.lowStock)) {
      temp =
          temp.where((p) => p.stock <= p.reorderLevel && p.stock != 0).toList();
    }

    // Expiring Soon
    if (activeFilters.contains(FilterType.expiringSoon)) {
      final now = DateTime.now();
      final limit = now.add(const Duration(days: 30));

      temp =
          temp.where((p) {
            if (p.nearestExpiry == null) return false;

            return p.nearestExpiry!.isAfter(now) &&
                p.nearestExpiry!.isBefore(limit);
          }).toList();
    }

    return temp;
  }

  void _onDelete(String productId) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Delete Product'),
      content: const Text('Are you sure you want to delete this product?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            'Delete',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );

  if (confirm != true) return;

  final notifier = ref.read(
    productListByPharmacyProvider(widget.pharmacyId).notifier,
  );

  final error = await notifier.deleteProduct(productId);

  if (!mounted) return;

  if (error != null) {
    showAppErrorSnackBar(context, error);
    return;
  }

  showAppSuccessSnackBar(context, 'Product deleted successfully');
}
}
