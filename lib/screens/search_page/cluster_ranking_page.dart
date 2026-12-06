import 'package:main_app/utility/friendly_error.dart';
import 'package:flutter/material.dart';

import 'package:main_app/screens/product_page/product_barcode_scan_flow.dart';
import 'package:main_app/screens/product_page/product_page.dart';
import 'package:main_app/screens/search_page/product_search_cluster_chips.dart';
import 'package:main_app/screens/search_page/product_search_field.dart';
import 'package:main_app/screens/search_page/product_search_result_row.dart';
import 'package:main_app/screens/search_page/product_search_service.dart';
import 'package:main_app/services/auth_session.dart';

import 'category_list_screen.dart';
import 'cluster_ranking_service.dart';
import 'cluster_visual.dart';

class ClusterRankingPage extends StatefulWidget {
  const ClusterRankingPage({super.key});

  @override
  State<ClusterRankingPage> createState() => _ClusterRankingPageState();
}

class _ClusterRankingPageState extends State<ClusterRankingPage> {
  final TextEditingController _searchController = TextEditingController();
  late Future<List<ClusterSummary>> _clustersFuture;

  bool _isSearchLoading = false;
  String? _searchError;
  List<ProductSearchItem> _searchProducts = [];
  List<ProductSearchFacet> _searchFacets = [];
  String _query = '';
  String? _selectedCluster;
  int _searchMatchTotal = 0;

  @override
  void initState() {
    super.initState();
    _clustersFuture = ClusterRankingService.fetchClusters();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reloadClusters() {
    setState(() {
      _clustersFuture = ClusterRankingService.fetchClusters();
    });
  }

  Future<void> _onScanTapped() async {
    await scanProductBarcodeAndOpenDetails(
      context,
      onLoadingChanged: (loading) {
        if (!mounted) return;
        setState(() {
          _isSearchLoading = loading;
          if (loading) _searchError = null;
        });
      },
    );
  }

  Future<void> _onSearchChanged(String value) async {
    final query = value.trim();
    setState(() {
      _query = query;
      _searchError = null;
      _selectedCluster = null;
    });

    if (query.isEmpty) {
      setState(() {
        _searchProducts = [];
        _searchFacets = [];
        _searchMatchTotal = 0;
        _isSearchLoading = false;
      });
      return;
    }

    await _runSearch(query);
  }

  Future<void> _runSearch(String query, {String? cluster}) async {
    setState(() {
      _isSearchLoading = true;
      _searchError = null;
    });

    try {
      final result = await ProductSearchService.search(
        query,
        cluster: cluster,
      );
      if (!mounted) return;
      if (_query != query) return;
      setState(() {
        _searchProducts = result.products;
        _searchFacets = result.facets;
        _searchMatchTotal = result.matchTotal;
        _selectedCluster = cluster;
        _isSearchLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (_query != query) return;
      if (handleSessionExpired(context, e)) return;
      setState(() {
        _isSearchLoading = false;
        _searchProducts = [];
        _searchFacets = [];
        _searchMatchTotal = 0;
        _searchError = e.toString();
      });
    }
  }

  Future<void> _onClusterSelected(String? cluster) async {
    if (_query.isEmpty) return;
    setState(() => _selectedCluster = cluster);
    await _runSearch(_query, cluster: cluster);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F5F7),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF3F5F7),
          elevation: 0,
          surfaceTintColor: const Color(0xFFF3F5F7),
          title: const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'رتبه بندی خوشه ها',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.black,
              ),
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductSearchField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                onScanTapped: _onScanTapped,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _query.isEmpty
                    ? _buildClusterGrid()
                    : _buildSearchResults(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClusterGrid() {
    return FutureBuilder<List<ClusterSummary>>(
      future: _clustersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          if (handleSessionExpired(context, snapshot.error!)) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _reloadClusters,
                  child: const Text('تلاش مجدد'),
                ),
              ],
            ),
          );
        }

        final clusters = snapshot.data ?? [];
        if (clusters.isEmpty) {
          return const Center(
            child: Text(
              'خوشه‌ای یافت نشد.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.only(bottom: 24),
          itemCount: clusters.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.95,
          ),
          itemBuilder: (context, index) {
            final entry = clusters[index];
            return ClusterTile(
              title: entry.cluster,
              subtitle: entry.countLabel(),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CategoryListScreen(
                      cluster: entry.cluster,
                      title: entry.cluster,
                      productCount: entry.productCount,
                      childClusters: entry.childClusters,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildSearchResults() {
    if (_isSearchLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_searchError != null) {
      return Center(
        child: Text(
          friendlyError(_searchError!),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (_searchProducts.isEmpty) {
      return const Center(
        child: Text(
          'نتیجه‌ای یافت نشد',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_searchFacets.isNotEmpty) ...[
          ProductSearchClusterChips(
            query: _query,
            facets: _searchFacets,
            matchTotal: _searchMatchTotal,
            selectedCluster: _selectedCluster,
            onSelected: _onClusterSelected,
          ),
          const SizedBox(height: 12),
        ],
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: _searchProducts.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = _searchProducts[index];
              return ProductSearchResultRow(
                productName: item.productName,
                brandName: item.brand ?? '-',
                clusterLabel: item.clusterLabel,
                pictureNewUrl: item.pictureNew,
                pictureOldUrl: item.pictureOld,
                onTap: () {
                  if (item.barcode.isEmpty) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductPage(barcode: item.barcode),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
