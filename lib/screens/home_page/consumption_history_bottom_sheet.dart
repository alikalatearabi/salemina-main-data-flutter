import 'package:main_app/utility/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:main_app/screens/home_page/services/consumption_history_service.dart';
import 'package:main_app/screens/product_page/product_page.dart';
import 'package:main_app/screens/profile_page/scanned_products_service.dart';
import 'package:main_app/utility/english_to_persian_number.dart';

Future<void> showConsumptionHistoryBottomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const ConsumptionHistoryBottomSheet(),
  );
}

class ConsumptionHistoryBottomSheet extends StatefulWidget {
  const ConsumptionHistoryBottomSheet({super.key});

  @override
  State<ConsumptionHistoryBottomSheet> createState() =>
      _ConsumptionHistoryBottomSheetState();
}

class _ConsumptionHistoryBottomSheetState
    extends State<ConsumptionHistoryBottomSheet> {
  int _tab = 0; // 0 = consumed, 1 = scanned
  bool _loading = true;
  String? _error;
  List<ConsumedHistoryItem> _consumed = const [];
  List<ScannedProductHistoryItem> _scanned = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ConsumptionHistoryService.fetchConsumed(limit: 100),
        ScannedProductsService.fetchHistory(),
      ]);
      if (!mounted) return;
      setState(() {
        _consumed = results[0] as List<ConsumedHistoryItem>;
        _scanned = results[1] as List<ScannedProductHistoryItem>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.85;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.elliptical(600, 50)),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 5,
                width: 50,
                margin: const EdgeInsets.only(top: 12, bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3E6EA),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'تاریخچه مصرف و اسکن',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF013C04),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Color(0xFF232A34)),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _TabChip(
                        label: 'مصرف‌شده',
                        selected: _tab == 0,
                        onTap: () => setState(() => _tab = 0),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TabChip(
                        label: 'اسکن‌شده',
                        selected: _tab == 1,
                        onTap: () => setState(() => _tab = 1),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              friendlyError(_error!),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF657381), fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: _load, child: const Text('تلاش مجدد')),
          ],
        ),
      );
    }

    if (_tab == 0) {
      if (_consumed.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'هنوز محصولی به عنوان مصرف ثبت نشده است.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF657381), fontSize: 14),
          ),
        );
      }
      return _ConsumedList(items: _consumed);
    }

    if (_scanned.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'هنوز محصولی اسکن یا مشاهده نشده است.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF657381), fontSize: 14),
        ),
      );
    }
    return _ScannedList(items: _scanned);
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEBF6EB) : const Color(0xFFF3F5F7),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? const Color(0xFF018A08) : const Color(0xFFE3E6EA),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? const Color(0xFF018A08) : const Color(0xFF657381),
          ),
        ),
      ),
    );
  }
}

class _ConsumedList extends StatelessWidget {
  final List<ConsumedHistoryItem> items;

  const _ConsumedList({required this.items});

  Map<String, List<ConsumedHistoryItem>> _groupByDay() {
    final map = <String, List<ConsumedHistoryItem>>{};
    for (final item in items) {
      final local = item.consumedAt.toLocal();
      final key =
          '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
      map.putIfAbsent(key, () => []).add(item);
    }
    return map;
  }

  String _dayLabel(String key) {
    final parts = key.split('-');
    final date = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dayOnly = DateTime(date.year, date.month, date.day);
    if (dayOnly == today) return 'امروز';
    if (dayOnly == yesterday) return 'دیروز';
    return toPersianNumber(
      '${parts[0]}/${parts[1]}/${parts[2]}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = _groupByDay();
    final keys = groups.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index];
        final dayItems = groups[key]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (index > 0) const SizedBox(height: 8),
            Text(
              _dayLabel(key),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF018A08),
              ),
            ),
            const SizedBox(height: 8),
            ...dayItems.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ConsumedTile(item: item),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ConsumedTile extends StatelessWidget {
  final ConsumedHistoryItem item;

  const _ConsumedTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final calories = item.calories % 1 == 0
        ? item.calories.toInt().toString()
        : item.calories.toStringAsFixed(1);

    return InkWell(
      onTap: item.barcode.isEmpty
          ? null
          : () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ProductPage(barcode: item.barcode),
                ),
              );
            },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 56,
              height: 56,
              child: _buildImage(item.imageUrl),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF232A34),
                  ),
                ),
                if (item.brand != null && item.brand!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.brand!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF018A08),
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _metaChip(item.mealLabel),
                    _metaChip(toPersianNumber(item.amountLabel)),
                    _metaChip('${toPersianNumber(calories)} کیلوکالری'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF464E59),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildImage(String url) {
    if (url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFEAF7EE),
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_outlined,
        color: Color(0xFF018A08),
        size: 22,
      ),
    );
  }
}

class _ScannedList extends StatelessWidget {
  final List<ScannedProductHistoryItem> items;

  const _ScannedList({required this.items});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(
        height: 20,
        color: Color(0xFFE3E6EA),
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        final imageUrl = item.pictureNew?.trim().isNotEmpty == true
            ? item.pictureNew
            : item.pictureOld;

        return InkWell(
          onTap: item.barcode.isEmpty
              ? null
              : () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ProductPage(barcode: item.barcode),
                    ),
                  );
                },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _placeholder(),
                        )
                      : _placeholder(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF232A34),
                      ),
                    ),
                    if (item.brand != null && item.brand!.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.brand!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF018A08),
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      item.wasConsumed
                          ? 'مصرف شده · ${toPersianNumber(item.consumptions.length.toString())} بار'
                          : 'فقط مشاهده شده',
                      style: TextStyle(
                        fontSize: 11,
                        color: item.wasConsumed
                            ? const Color(0xFF018A08)
                            : const Color(0xFF657381),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFEAF7EE),
      alignment: Alignment.center,
      child: const Icon(
        Icons.qr_code_scanner,
        color: Color(0xFF018A08),
        size: 22,
      ),
    );
  }
}
