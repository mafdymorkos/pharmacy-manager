import 'package:flutter/material.dart';

/// ================= Filter Types =================
enum BatchFilterType {
  expiringSoon,
  lowStock,
  outOfStock,
  expired,
  paused,
  active,
}

/// ================= Filters Widget =================
class BatchesFilters extends StatefulWidget {
  final Set<BatchFilterType> activeFilters;
  final VoidCallback onFilterChanged;

  const BatchesFilters({
    super.key,
    required this.activeFilters,
    required this.onFilterChanged,
  });

  @override
  State<BatchesFilters> createState() => _BatchesFiltersState();
}

class _BatchesFiltersState extends State<BatchesFilters> {
  void toggleFilter(BatchFilterType type) {
    setState(() {
      if (widget.activeFilters.contains(type)) {
        widget.activeFilters.remove(type);
      } else {
        widget.activeFilters.add(type);
      }
    });

    widget.onFilterChanged();
  }

  Widget buildFilterButton({
    required String text,
    required BatchFilterType type,
    required IconData icon,
    required Color activeColor,
  }) {
    final isActive = widget.activeFilters.contains(type);

    return ElevatedButton.icon(
      icon: Icon(icon, size: 18),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? activeColor : null,
      ),
      onPressed: () => toggleFilter(type),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        buildFilterButton(
          text: 'Expiring Soon',
          type: BatchFilterType.expiringSoon,
          icon: Icons.warning,
          activeColor: Colors.orange,
        ),
        buildFilterButton(
          text: 'Low Stock',
          type: BatchFilterType.lowStock,
          icon: Icons.inventory,
          activeColor: Colors.amber,
        ),
        buildFilterButton(
          text: 'Out of Stock',
          type: BatchFilterType.outOfStock,
          icon: Icons.remove_shopping_cart,
          activeColor: Colors.grey,
        ),
        buildFilterButton(
          text: 'Expired',
          type: BatchFilterType.expired,
          icon: Icons.cancel,
          activeColor: Colors.red,
        ),
        buildFilterButton(
          text: 'Paused',
          type: BatchFilterType.paused,
          icon: Icons.pause_circle,
          activeColor: Colors.purple,
        ),
        buildFilterButton(
          text: 'Active',
          type: BatchFilterType.active,
          icon: Icons.check_circle,
          activeColor: Colors.green,
        ),
      ],
    );
  }
}
