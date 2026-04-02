import 'package:flutter/material.dart';
import '../../../core/widgets/info_card.dart';
import '../../../core/widgets/status_chip.dart';

class ProductHeaderCard extends StatelessWidget {
  final String name;
  final String company;
  final double sellPrice;
  final bool lowStock;

  const ProductHeaderCard({
    super.key,
    required this.name,
    required this.company,
    required this.sellPrice,
    required this.lowStock,
  });

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(company, style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 12),
          Row(
            children: [
              Chip(label: Text('Sell: $sellPrice EGP')),
              const SizedBox(width: 8),
              StatusChip(
                text: lowStock ? 'Low Stock' : 'In Stock',
                warning: lowStock,
              ),
            ],
          )
        ],
      ),
    );
  }
}
