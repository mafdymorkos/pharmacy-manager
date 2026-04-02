import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/models/invoice_product_search_model.dart';
import 'package:pharmacy_manager/providers/search_product_invoice_provider.dart';

class ProductSearchWidget extends ConsumerStatefulWidget {
  final String pharmacyId;
  final Function(InvoiceProductSearchModel) onProductSelected;

  const ProductSearchWidget({
    super.key,
    required this.pharmacyId,
    required this.onProductSelected,
  });

  @override
  ConsumerState<ProductSearchWidget> createState() =>
      _ProductSearchWidgetState();
}

class _ProductSearchWidgetState extends ConsumerState<ProductSearchWidget> {
  String query = "";
  Timer? _debounce;
  final TextEditingController _controller = TextEditingController();

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 400), () {
      setState(() {
        query = value;
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchAsync = ref.watch(
      searchProductsInvoiceProvider((
        query: query,
        pharmacyId: widget.pharmacyId,
      )),
    );

    return Column(
      children: [
        TextField(
          controller: _controller,
          decoration: const InputDecoration(labelText: 'Search Product'),
          onChanged: _onSearchChanged,
        ),

        searchAsync.when(
          data: (products) {
            if (products.isEmpty) return const SizedBox();

            return Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: products.length,
                itemBuilder: (_, index) {
                  final product = products[index];

                  return InkWell(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            product.company,
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                "AVL: ${product.availableQty}",
                                style: const TextStyle(color: Colors.green),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                "Paused: ${product.pausedQty}",
                                style: const TextStyle(color: Colors.orange),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                "EXP: ${product.expiredQty}",
                                style: const TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    onTap: () {
                      widget.onProductSelected(product);

                      setState(() {
                        query = "";
                        _controller.text = product.name;
                      });

                      FocusScope.of(context).unfocus();
                    },
                  );
                },
              ),
            );
          },
          loading:
              () => const Padding(
                padding: EdgeInsets.all(8),
                child: Center(child: CircularProgressIndicator()),
              ),
          error: (e, _) => AppInlineError(error: e),
        ),
      ],
    );
  }
}
