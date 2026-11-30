import 'package:flutter/material.dart';

import '../../utility/english_to_persian_number.dart';
import 'product_search_service.dart';

class ProductSearchClusterChips extends StatelessWidget {
  final String query;
  final List<ProductSearchFacet> facets;
  final int matchTotal;
  final String? selectedCluster;
  final ValueChanged<String?> onSelected;

  const ProductSearchClusterChips({
    super.key,
    required this.query,
    required this.facets,
    required this.matchTotal,
    required this.selectedCluster,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (facets.isEmpty) {
      return const SizedBox.shrink();
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(
        height: 42,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          itemCount: 1 + facets.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            if (index == 0) {
              return _buildChip(
                label: 'همه (${toPersianNumber(matchTotal.toString())})',
                selected: selectedCluster == null,
                onTap: () => onSelected(null),
              );
            }
            final facet = facets[index - 1];
            return _buildChip(
              label: '${facet.cluster} (${toPersianNumber(facet.count.toString())})',
              selected: selectedCluster == facet.cluster,
              onTap: () => onSelected(facet.cluster),
            );
          },
        ),
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: selected ? const Color(0xFF018A08) : Colors.black87,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: const Color(0xFFEAF7EE),
        backgroundColor: const Color(0xFFF7F8F9),
        side: BorderSide(
          color: selected ? const Color(0xFF53A86E) : const Color(0xFFE4E7EC),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
