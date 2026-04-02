import 'package:flutter/material.dart';
import '../product_list_screen.dart'; // لو حابب ترجع enum

class ProductFilters extends StatelessWidget {
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final bool isSearching;
  final Set<FilterType> activeFilters;
  final VoidCallback onFilterChanged;

  const ProductFilters({
    super.key,
    required this.searchController,
    required this.searchFocusNode,
    required this.isSearching,
    required this.activeFilters,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: searchController,
              focusNode: searchFocusNode,
              decoration: InputDecoration(
                hintText: 'Search...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (_) => onFilterChanged(),
            ),
          ),
          const SizedBox(width: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child:
                isSearching
                    ? const SizedBox.shrink()
                    : Row(
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                activeFilters.contains(FilterType.expiringSoon)
                                    ? Colors.blue
                                    : null,
                          ),
                          onPressed: () {
                            if (activeFilters.contains(
                              FilterType.expiringSoon,
                            )) {
                              activeFilters.remove(FilterType.expiringSoon);
                            } else {
                              activeFilters.add(FilterType.expiringSoon);
                            }

                            onFilterChanged();
                          },
                          child: const Text('Expiring Soon'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                activeFilters.contains(FilterType.lowStock)
                                    ? Colors.blue
                                    : null,
                          ),
                          onPressed: () {
                            if (activeFilters.contains(FilterType.lowStock)) {
                              activeFilters.remove(FilterType.lowStock);
                            } else {
                              activeFilters.add(FilterType.lowStock);
                            }

                            onFilterChanged();
                          },
                          child: const Text('Low Stock'),
                        ),
                      ],
                    ),
          ),
        ],
      ),
    );
  }
}
