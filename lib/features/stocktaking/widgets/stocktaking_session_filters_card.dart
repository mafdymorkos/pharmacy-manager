import 'package:flutter/material.dart';
import 'package:pharmacy_manager/features/stocktaking/stocktaking_filter_type.dart';

class StocktakingSessionFiltersCard extends StatefulWidget {
  final String searchQuery;
  final StocktakingFilterType selectedFilter;
  final int visibleCount;
  final int totalCount;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<StocktakingFilterType> onFilterChanged;

  const StocktakingSessionFiltersCard({
    super.key,
    required this.searchQuery,
    required this.selectedFilter,
    required this.visibleCount,
    required this.totalCount,
    required this.onSearchChanged,
    required this.onFilterChanged,
  });

  @override
  State<StocktakingSessionFiltersCard> createState() =>
      _StocktakingSessionFiltersCardState();
}

class _StocktakingSessionFiltersCardState
    extends State<StocktakingSessionFiltersCard> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.searchQuery);
  }

  @override
  void didUpdateWidget(covariant StocktakingSessionFiltersCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery &&
        _controller.text != widget.searchQuery) {
      _controller.text = widget.searchQuery;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1.2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              onChanged: widget.onSearchChanged,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: widget.searchQuery.trim().isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _controller.clear();
                          widget.onSearchChanged('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                hintText: 'Search product name or company',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${widget.visibleCount} shown • ${widget.totalCount} total',
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: StocktakingFilterType.values.map((filter) {
                return ChoiceChip(
                  label: Text(filter.label),
                  selected: widget.selectedFilter == filter,
                  onSelected: (_) => widget.onFilterChanged(filter),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}