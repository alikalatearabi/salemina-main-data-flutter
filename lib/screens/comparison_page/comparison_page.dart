import 'dart:async';

import 'package:flutter/material.dart';
import 'package:main_app/screens/comparison_page/comparison_mapper.dart';
import 'package:main_app/screens/comparison_page/widgets/product_card_widgets.dart';
import 'package:main_app/screens/comparison_page/widgets/sticky_header_delegate.dart';
import 'package:main_app/screens/comparison_page/widgets/table_card_widgets.dart';
import 'package:main_app/screens/home_page/barcode_scanner_screen.dart';
import 'package:main_app/screens/product_page/product_detail_service.dart';
import 'package:main_app/screens/product_page/widgets/product_not_found_bottom_sheet.dart';
import 'package:main_app/screens/search_page/product_search_cluster_chips.dart';
import 'package:main_app/screens/search_page/product_search_field.dart';
import 'package:main_app/screens/search_page/product_search_result_row.dart';
import 'package:main_app/screens/search_page/product_search_service.dart';

class ComparisonScreen extends StatefulWidget {
  final String? initialBarcode1;
  final String? initialBarcode2;

  const ComparisonScreen({
    super.key,
    this.initialBarcode1,
    this.initialBarcode2,
  });

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showStickyHeader = false;
  final double _initialProductCardsSectionHeight = 200.0;

  Map<String, dynamic>? product1Data;
  Map<String, dynamic>? product2Data;
  bool _loadingSlot1 = false;
  bool _loadingSlot2 = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    if (widget.initialBarcode1 != null &&
        widget.initialBarcode1!.trim().isNotEmpty) {
      _loadProduct(slot: 1, barcode: widget.initialBarcode1!.trim());
    }
    if (widget.initialBarcode2 != null &&
        widget.initialBarcode2!.trim().isNotEmpty) {
      _loadProduct(slot: 2, barcode: widget.initialBarcode2!.trim());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.offset >= _initialProductCardsSectionHeight &&
        !_showStickyHeader) {
      setState(() {
        _showStickyHeader = true;
      });
    } else if (_scrollController.offset < _initialProductCardsSectionHeight &&
        _showStickyHeader) {
      setState(() {
        _showStickyHeader = false;
      });
    }
  }

  Future<void> _loadProduct({
    required int slot,
    required String barcode,
  }) async {
    setState(() {
      _error = null;
      if (slot == 1) {
        _loadingSlot1 = true;
      } else {
        _loadingSlot2 = true;
      }
    });

    try {
      final product = await ProductDetailService.fetchByBarcode(barcode);
      if (!mounted) return;
      setState(() {
        final map = comparisonMapFromProduct(product);
        if (slot == 1) {
          product1Data = map;
          _loadingSlot1 = false;
        } else {
          product2Data = map;
          _loadingSlot2 = false;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (slot == 1) {
          _loadingSlot1 = false;
        } else {
          _loadingSlot2 = false;
        }
        _error = e is ProductNotFoundException
            ? 'محصول با بارکد $barcode یافت نشد.'
            : 'خطا در بارگذاری محصول. دوباره تلاش کنید.';
      });
    }
  }

  Future<void> _pickProduct(int slot) async {
    final barcode = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _ProductPickerSheet(
        excludeBarcode: slot == 1
            ? (product2Data?['barcode'] as String?)
            : (product1Data?['barcode'] as String?),
      ),
    );

    if (barcode == null || barcode.trim().isEmpty) return;
    await _loadProduct(slot: slot, barcode: barcode.trim());
  }

  Widget _buildProductSlot({
    required int slot,
    required Map<String, dynamic>? data,
    required bool isLoading,
    required VoidCallback onAdd,
  }) {
    if (isLoading) {
      return SizedBox(
        width: MediaQuery.of(context).size.width / 2 - 20,
        height: 150,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (data == null) {
      return buildAddProductFullCardButton(
        onTap: onAdd,
        context: context,
        height: 150,
      );
    }

    return buildFullProductCard(
      data,
      context,
      onEditTap: () => _pickProduct(slot),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double stickyHeaderActualHeight = 70.0;
    final p1 = product1Data;
    final p2 = product2Data;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,
        leading: BackButton(
          color: Colors.black54,
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: const Text(
          'مقایسه محصولات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
      ),
      body: Column(
        children: [
          if (_error != null)
            Material(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(color: Colors.red.shade800),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _error = null),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: CustomScrollView(
              controller: _scrollController,
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: _initialProductCardsSectionHeight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 20.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        textDirection: TextDirection.rtl,
                        children: [
                          _buildProductSlot(
                            slot: 1,
                            data: p1,
                            isLoading: _loadingSlot1,
                            onAdd: () => _pickProduct(1),
                          ),
                          _buildProductSlot(
                            slot: 2,
                            data: p2,
                            isLoading: _loadingSlot2,
                            onAdd: () => _pickProduct(2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_showStickyHeader)
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: StickyHeaderDelegate(
                      height: stickyHeaderActualHeight,
                      backgroundColor: Colors.white,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        textDirection: TextDirection.rtl,
                        children: <Widget>[
                          p1 != null
                              ? buildStickyProductSummary(
                                  p1,
                                  onEditTap: () => _pickProduct(1),
                                )
                              : Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: buildAddProductFullCardButton(
                                      onTap: () => _pickProduct(1),
                                      context: context,
                                      height: 50,
                                    ),
                                  ),
                                ),
                          VerticalDivider(
                            width: 1.0,
                            thickness: 0.8,
                            color: Colors.grey[300],
                          ),
                          p2 != null
                              ? buildStickyProductSummary(
                                  p2,
                                  onEditTap: () => _pickProduct(2),
                                )
                              : Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: buildAddProductFullCardButton(
                                      onTap: () => _pickProduct(2),
                                      context: context,
                                      height: 50,
                                    ),
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ),
                if (p1 == null && p2 == null)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'برای شروع، یک یا دو محصول اضافه کنید.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildListDelegate(
                      [
                        buildTableCard(
                          title: 'اطلاعات کلی',
                          rows: buildRowsWithDividers([
                            () => buildNutrientRow(
                              nutrientKeyBase: 'calories',
                              displayName: 'کالری',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.green,
                              p2DotColor: Colors.green,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'fat',
                              displayName: 'چربی',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.orange,
                              p2DotColor: Colors.orange,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'saturatedFat',
                              displayName: 'اسید چرب',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.red,
                              p2DotColor: Colors.red,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'sugar',
                              displayName: 'قند',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.green,
                              p2DotColor: Colors.green,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'salt',
                              displayName: 'نمک',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.green,
                              p2DotColor: Colors.green,
                            ),
                          ]),
                        ),
                        buildTableCard(
                          title: 'شاخص های غذایی سازمان غذا و دارو',
                          rows: buildRowsWithDividers([
                            () => buildNutrientRow(
                              nutrientKeyBase: 'fnd_sugar',
                              displayName: 'قند',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.green,
                              p2DotColor: Colors.green,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'fnd_totalFat',
                              displayName: 'چربی کل',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.orange,
                              p2DotColor: Colors.orange,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'fnd_salt',
                              displayName: 'نمک',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.red,
                              p2DotColor: Colors.red,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'fnd_transFat',
                              displayName: 'اسیدهای چرب ترانس',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.green,
                              p2DotColor: Colors.green,
                            ),
                          ]),
                        ),
                        buildTableCard(
                          title: 'ویژگی مثبت',
                          subTitle: '(براساس شاخص غذایی Nutrient Claim)',
                          rows: buildRowsWithDividers([
                            () => buildNutrientRow(
                              nutrientKeyBase: 'nutrient_claim_energy',
                              displayName: 'انرژی',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.green,
                              p2DotColor: Colors.green,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'nutrient_claim_fat',
                              displayName: 'چربی',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.green,
                              p2DotColor: Colors.green,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'nutrient_claim_sugar',
                              displayName: 'شکر',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.green,
                              p2DotColor: Colors.green,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'nutrient_claim_salt',
                              displayName: 'نمک',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.green,
                              p2DotColor: Colors.green,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'nutrient_claim_trans',
                              displayName: 'اسید چرب ترانس',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.green,
                              p2DotColor: Colors.green,
                            ),
                          ]),
                        ),
                        buildTableCard(
                          title: 'ویژگی منفی',
                          subTitle: '(براساس شاخص غذایی STOP)',
                          rows: buildRowsWithDividers([
                            () => buildNutrientRow(
                              nutrientKeyBase: 'stop_energy',
                              displayName: 'انرژی',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.red,
                              p2DotColor: Colors.red,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'stop_sugar',
                              displayName: 'شکر',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.red,
                              p2DotColor: Colors.red,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'stop_salt',
                              displayName: 'نمک',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.red,
                              p2DotColor: Colors.red,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'stop_trans_fat',
                              displayName: 'اسید چرب ترانس',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.red,
                              p2DotColor: Colors.red,
                            ),
                          ]),
                        ),
                        buildTableCard(
                          title: 'آنالیز کالری',
                          rows: buildRowsWithDividers([
                            () => buildNutrientRow(
                              nutrientKeyBase: 'analysis_total_calories',
                              displayName: 'کالری کل',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.orange,
                              p2DotColor: Colors.orange,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'analysis_sugar_calories',
                              displayName: 'کالری حاصل از قند',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.green,
                              p2DotColor: Colors.green,
                            ),
                            () => buildNutrientRow(
                              nutrientKeyBase: 'analysis_fat_calories',
                              displayName: 'کالری حاصل از چربی',
                              p1Data: p1,
                              p2Data: p2,
                              p1DotColor: Colors.red,
                              p2DotColor: Colors.red,
                            ),
                          ]),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _ProductPickerSheet extends StatefulWidget {
  final String? excludeBarcode;

  const _ProductPickerSheet({this.excludeBarcode});

  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<ProductSearchItem> _results = [];
  List<ProductSearchFacet> _facets = [];
  String _query = '';
  String? _selectedCluster;
  int _matchTotal = 0;
  bool _loading = false;
  bool _scanning = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      setState(() => _selectedCluster = null);
      _search(query);
    });
  }

  Future<void> _search(String query, {String? cluster}) async {
    final trimmed = query.trim();
    _query = trimmed;

    if (trimmed.length < 2) {
      setState(() {
        _results = [];
        _facets = [];
        _matchTotal = 0;
        _selectedCluster = null;
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await ProductSearchService.search(
        trimmed,
        cluster: cluster,
      );
      if (!mounted) return;
      setState(() {
        _results = result.products
            .where((item) => item.barcode != widget.excludeBarcode)
            .toList();
        _facets = result.facets;
        _matchTotal = result.matchTotal;
        _selectedCluster = cluster;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'خطا در جستجو. دوباره تلاش کنید.';
      });
    }
  }

  Future<void> _onClusterSelected(String? cluster) async {
    if (_query.length < 2) return;
    setState(() => _selectedCluster = cluster);
    await _search(_query, cluster: cluster);
  }

  Future<void> _scanBarcode() async {
    if (_scanning) return;
    setState(() {
      _scanning = true;
      _error = null;
    });

    try {
      final barcode = await Navigator.of(context, rootNavigator: true).push<String>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (context) => const BarcodeScannerScreen(),
        ),
      );
      if (!mounted) return;
      if (barcode == null || barcode.trim().isEmpty) return;

      final code = barcode.trim();
      if (widget.excludeBarcode != null &&
          widget.excludeBarcode!.isNotEmpty &&
          code == widget.excludeBarcode) {
        setState(() {
          _error = 'این محصول در ستون دیگر انتخاب شده است.';
        });
        return;
      }

      await ProductDetailService.fetchByBarcode(code);
      if (!mounted) return;
      Navigator.of(context).pop(code);
    } catch (e) {
      if (!mounted) return;
      if (e is ProductNotFoundException) {
        await showProductNotFoundAddSheet(context, barcode: e.barcode);
        return;
      }
      setState(() {
        _error = 'خطا در بررسی بارکد. دوباره تلاش کنید.';
      });
    } finally {
      if (mounted) {
        setState(() => _scanning = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'انتخاب محصول',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ProductSearchField(
                controller: _controller,
                onChanged: _onQueryChanged,
                onScanTapped: _scanBarcode,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _scanning ? null : _scanBarcode,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF018A08),
                    side: const BorderSide(color: Color(0xFF018A08)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _scanning
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.qr_code_scanner),
                  label: Text(
                    _scanning ? 'در حال بررسی بارکد...' : 'اسکن بارکد محصول',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
            if (_loading) const LinearProgressIndicator(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            if (_facets.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: ProductSearchClusterChips(
                  query: _query,
                  facets: _facets,
                  matchTotal: _matchTotal,
                  selectedCluster: _selectedCluster,
                  onSelected: _onClusterSelected,
                ),
              ),
            Expanded(
              child: _results.isEmpty && !_loading && _query.length < 2
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'نام محصول را جستجو کنید یا بارکد را اسکن کنید.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
                    )
                  : ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _results.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = _results[index];
                  return ProductSearchResultRow(
                    productName: item.productName,
                    brandName: item.brand ?? '-',
                    clusterLabel: item.clusterLabel,
                    pictureNewUrl: item.pictureNew,
                    pictureOldUrl: item.pictureOld,
                    onTap: () => Navigator.of(context).pop(item.barcode),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
