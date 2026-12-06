import 'package:main_app/utility/friendly_error.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:main_app/screens/product_page/product_barcode_scan_flow.dart';
import 'package:main_app/screens/product_page/product_page.dart';
import 'package:main_app/screens/search_page/product_search_cluster_chips.dart';
import 'package:main_app/screens/search_page/product_search_field.dart';
import 'package:main_app/screens/search_page/product_search_result_row.dart';
import 'package:main_app/screens/search_page/product_search_service.dart';
import 'package:main_app/services/auth_storage.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  static const int _maxRecentSearches = 10;
  bool _isLoading = false;
  String? _error;
  List<ProductSearchItem> _products = [];
  List<ProductSearchFacet> _facets = [];
  List<String> _recentSearches = [];
  String _query = '';
  String? _selectedCluster;
  int _matchTotal = 0;

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
  }

  Future<String> _recentSearchesStorageKey() async {
    final userId = await AuthStorage.getUserId();
    if (userId == null) {
      return 'recent_searches_guest';
    }
    return 'recent_searches_user_$userId';
  }

  Future<void> _loadRecentSearches() async {
    final key = await _recentSearchesStorageKey();
    final raw = await AuthStorage.readString(key);
    if (!mounted) return;
    if (raw == null || raw.isEmpty) {
      setState(() => _recentSearches = []);
      return;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      setState(() {
        _recentSearches = decoded.whereType<String>().toList();
      });
    } catch (_) {
      setState(() => _recentSearches = []);
    }
  }

  Future<void> _saveRecentSearches() async {
    final key = await _recentSearchesStorageKey();
    await AuthStorage.writeString(key, jsonEncode(_recentSearches));
  }

  Future<void> _recordRecentSearch(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;

    final updated = [
      normalized,
      ..._recentSearches.where((q) => q.toLowerCase() != normalized.toLowerCase()),
    ];
    if (updated.length > _maxRecentSearches) {
      updated.removeRange(_maxRecentSearches, updated.length);
    }
    setState(() {
      _recentSearches = updated;
    });
    await _saveRecentSearches();
  }

  Future<void> _clearRecentSearches() async {
    setState(() {
      _recentSearches = [];
    });
    final key = await _recentSearchesStorageKey();
    await AuthStorage.deleteKey(key);
  }

  Future<void> _applyRecentSearch(String query) async {
    _searchController.text = query;
    _searchController.selection =
        TextSelection.collapsed(offset: _searchController.text.length);
    await _onSearchChanged(query);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onScanTapped() async {
    await scanProductBarcodeAndOpenDetails(
      context,
      onLoadingChanged: (loading) {
        if (!mounted) return;
        setState(() {
          _isLoading = loading;
          if (loading) _error = null;
        });
      },
    );
  }

  Future<void> _onSearchChanged(String value) async {
    final query = value.trim();
    setState(() {
      _query = query;
      _error = null;
      _selectedCluster = null;
    });

    if (query.isEmpty) {
      setState(() {
        _products = [];
        _facets = [];
        _selectedCluster = null;
        _matchTotal = 0;
        _isLoading = false;
      });
      return;
    }

    await _runSearch(query);
  }

  Future<void> _runSearch(String query, {String? cluster}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await ProductSearchService.search(
        query,
        cluster: cluster,
      );
      if (!mounted) return;
      if (_query != query) return;
      setState(() {
        _products = result.products;
        _facets = result.facets;
        _matchTotal = result.matchTotal;
        _selectedCluster = cluster;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (_query != query) return;
      setState(() {
        _isLoading = false;
        _products = [];
        _facets = [];
        _matchTotal = 0;
        _error = e.toString();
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
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.white,
          title: const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'جستجو',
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
                onSubmitted: _recordRecentSearch,
                onScanTapped: _onScanTapped,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _buildResults(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_query.isEmpty) {
      if (_recentSearches.isEmpty) {
        return const Center(
          child: Text(
            'نام محصول یا برند را جستجو کنید',
            style: TextStyle(color: Colors.grey),
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _clearRecentSearches,
                child: const Text(
                  'پاک کردن',
                  style: TextStyle(
                    color: Color(0xFF018A08),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Text(
                'جستجوهای اخیر',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.separated(
              itemCount: _recentSearches.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = _recentSearches[index];
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history, size: 20, color: Color(0xFF647482)),
                  title: Text(
                    item,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(fontSize: 14),
                  ),
                  onTap: () => _applyRecentSearch(item),
                );
              },
            ),
          ),
        ],
      );
    }

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Text(
          friendlyError(_error!),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (_products.isEmpty) {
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
        if (_facets.isNotEmpty) ...[
          ProductSearchClusterChips(
            query: _query,
            facets: _facets,
            matchTotal: _matchTotal,
            selectedCluster: _selectedCluster,
            onSelected: _onClusterSelected,
          ),
          const SizedBox(height: 12),
        ],
        Expanded(
          child: ListView.separated(
            itemCount: _products.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = _products[index];
              return ProductSearchResultRow(
                productName: item.productName,
                brandName: item.brand ?? '-',
                clusterLabel: item.clusterLabel,
                pictureNewUrl: item.pictureNew,
                pictureOldUrl: item.pictureOld,
                onTap: () {
                  if (item.barcode.isEmpty) return;
                  _recordRecentSearch(_query);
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
