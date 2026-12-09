import 'package:main_app/utility/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:main_app/screens/search_page/cluster_ranking_service.dart';
import 'package:main_app/screens/search_page/sort_button.dart';
import 'package:main_app/services/auth_session.dart';
import 'package:main_app/utility/english_to_persian_number.dart';

import '../../widgets/one_attribute_list.dart';
import '../../widgets/one_attribute_list_item.dart';

class CategoryListScreen extends StatefulWidget {
  final String cluster;
  final String title;
  final int productCount;
  final String? childCluster;
  final List<ChildClusterSummary> childClusters;

  const CategoryListScreen({
    super.key,
    required this.cluster,
    required this.title,
    this.productCount = 0,
    this.childCluster,
    this.childClusters = const [],
  });

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen> {
  // Personal ranking (index 6) is a daily-limited feature: only on when the user picks it.
  String sortState = 'سالم‌ترین';
  String indicator = 'کالری';
  int currentIndex = 0;
  bool _loading = true;
  String? _error;
  List<OneAttributeList> products = [];
  String? _selectedChildCluster;

  @override
  void initState() {
    super.initState();
    sortState = _labelForSortIndex(0);
    _selectedChildCluster = widget.childCluster;
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final sortBy = ClusterRankingService.sortByFromIndex(currentIndex);
      final ranked = await ClusterRankingService.fetchRankedProducts(
        cluster: widget.cluster,
        childCluster: _selectedChildCluster,
        sortBy: sortBy,
      );

      if (!mounted) return;
      setState(() {
        products = ranked.map((p) {
          return OneAttributeList(
            barcode: p.barcode,
            imagePath: 'assets/milk.png',
            imageUrl: p.pictureNew ?? p.pictureOld,
            name: p.productName,
            indicator: indicator,
            value: p.valueForIndicator(indicator),
            weight: p.servingLabel(),
          );
        }).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (handleSessionExpired(context, e)) return;
      // Personal ranking (index 6) has a free daily quota: show the general one.
      if (currentIndex == 6 && '$e'.contains('(402)')) {
        currentIndex = 0;
        sortState = _labelForSortIndex(0);
        return _loadProducts();
      }
      setState(() {
        _error = e.toString();
        _loading = false;
        products = [];
      });
    }
  }

  Future<void> _selectChildCluster(String? childCluster) async {
    if (_selectedChildCluster == childCluster) return;
    setState(() => _selectedChildCluster = childCluster);
    await _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: MediaQuery.of(context).size.height * 0.08,
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.white,
          title: Align(
            alignment: Alignment.centerRight,
            child: Row(
              textDirection: TextDirection.ltr,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () => _showSortBottomSheet(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    elevation: 0,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    minimumSize: Size(
                      MediaQuery.of(context).size.width * 0.22564102564102564,
                      MediaQuery.of(context).size.height * 0.04071246819338422,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: const BorderSide(
                      color: Color(0xFF018A08),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    textDirection: TextDirection.ltr,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/sort.svg',
                        width: 18,
                        height: 18,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFF018A08),
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        sortState,
                        style: const TextStyle(
                          color: Color(0xFF018A08),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.only(right: 16, left: 16, bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.title,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    if (_showChildChips) ...[
                      const SizedBox(height: 12),
                      _buildChildClusterChips(),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 16, left: 16, bottom: 16),
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _showChildChips {
    if (widget.childClusters.isEmpty) return false;
    if (widget.childClusters.length == 1 &&
        widget.childClusters.first.childCluster == widget.cluster) {
      return false;
    }
    return true;
  }

  Widget _buildChildClusterChips() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 1 + widget.childClusters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildChip(
              label:
                  'همه (${toPersianNumber(widget.productCount.toString())})',
              selected: _selectedChildCluster == null,
              onTap: () => _selectChildCluster(null),
            );
          }
          final child = widget.childClusters[index - 1];
          return _buildChip(
            label: '${child.childCluster} (${child.countLabel()})',
            selected: _selectedChildCluster == child.childCluster,
            onTap: () => _selectChildCluster(child.childCluster),
          );
        },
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

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                friendlyError(_error!),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProducts,
              child: const Text('تلاش مجدد'),
            ),
          ],
        ),
      );
    }
    if (products.isEmpty) {
      return const Center(
        child: Text(
          'محصولی در این خوشه یافت نشد.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        return Row(
          textDirection: TextDirection.rtl,
          children: [
            Container(
              width: 26,
              height: 26,
              margin: const EdgeInsets.only(right: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: index < 3
                    ? const Color(0xFF018A08)
                    : const Color(0xFFEBF6EB),
              ),
              child: Text(
                toPersianNumber('${index + 1}'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: index < 3 ? Colors.white : const Color(0xFF013C04),
                ),
              ),
            ),
            Expanded(child: OneAttributeListItem(product: products[index])),
          ],
        );
      },
    );
  }

  Future<void> _showSortBottomSheet(BuildContext context) async {
    final selectedIndex = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SortButton(initialIndex: currentIndex),
    );

    if (selectedIndex == null || !mounted) return;

    setState(() {
      currentIndex = selectedIndex;
      sortState = _labelForSortIndex(selectedIndex);
      indicator = ClusterRankingService.indicatorFromSortIndex(selectedIndex);
    });
    await _loadProducts();
  }

  String _labelForSortIndex(int index) {
    switch (index) {
      case 1:
        return 'کمترین کالری';
      case 2:
        return 'کمترین قند';
      case 3:
        return 'کمترین چربی';
      case 4:
        return 'کمترین اسیدچرب';
      case 5:
        return 'کمترین نمک';
      case 6:
        return 'ملاحظات شخصی';
      default:
        return 'سالمترین';
    }
  }
}
