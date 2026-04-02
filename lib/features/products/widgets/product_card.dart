import 'package:flutter/material.dart';
import 'package:pharmacy_manager/models/product_with_stats_model.dart';

class ProductCard extends StatelessWidget {
  final ProductWithStatsModel product;
  final VoidCallback onTapFN;
  final VoidCallback delProductFN;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTapFN,
    required this.delProductFN,
  });

  @override
  Widget build(BuildContext context) {
    final profit = (product.sellPrice - product.avgCost) * product.stock;

    return InkWell(
      onTap: onTapFN,
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== Left side =====
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(product.company ?? ''),
                    Text('Reorder Level: ${product.reorderLevel}'),
                    if (product.notes != '') Text('Notes: ${product.notes}'),
                  ],
                ),
              ),
              // ===== Right side =====
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Cost: ${product.avgCost.toStringAsFixed(2)}'),
                  Text('Sell: \$${product.sellPrice}'),
                  Text(
                    'Profit: ${profit.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: profit >= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                  Text('Qty: ${product.stock}'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      delProductFN();
                    },
                    child: const Icon(Icons.delete, size: 18),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}






















// Text('Profit:000000000'),
// Text('Cost: 000000'),