import 'package:main_app/utility/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:main_app/screens/product_page/product_page.dart';
import 'package:main_app/utility/english_to_persian_number.dart';

import 'scanned_products_service.dart';

Future<void> showScannedProductsBottomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const ScannedProductsBottomSheet(),
  );
}

class ScannedProductsBottomSheet extends StatefulWidget {
  const ScannedProductsBottomSheet({super.key});

  @override
  State<ScannedProductsBottomSheet> createState() =>
      _ScannedProductsBottomSheetState();
}

class _ScannedProductsBottomSheetState extends State<ScannedProductsBottomSheet> {
  bool _loading = true;
  String? _error;
  List<ScannedProductHistoryItem> _items = const [];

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
      final items = await ScannedProductsService.fetchHistory();
      if (!mounted) return;
      setState(() {
        _items = items;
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
    final maxHeight = MediaQuery.of(context).size.height * 0.82;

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
                        'محصولات اسکن شده',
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
              const SizedBox(height: 8),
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
    if (_items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'هنوز محصولی اسکن یا ثبت نشده است.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF657381), fontSize: 14),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const Divider(
        height: 20,
        color: Color(0xFFE3E6EA),
      ),
      itemBuilder: (context, index) => _ProductHistoryTile(item: _items[index]),
    );
  }
}

class _ProductHistoryTile extends StatelessWidget {
  final ScannedProductHistoryItem item;

  const _ProductHistoryTile({required this.item});

  @override
  Widget build(BuildContext context) {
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
              child: _buildImage(imageUrl),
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
                if (item.viewCount > 0 && item.lastViewedAt != null)
                  Text(
                    'آخرین بازدید: ${_formatDate(item.lastViewedAt!)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF657381),
                    ),
                  ),
                if (item.wasConsumed) ...[
                  const SizedBox(height: 8),
                  ...item.consumptions.take(3).map(_consumptionLine),
                  if (item.consumptions.length > 3)
                    Text(
                      'و ${toPersianNumber('${item.consumptions.length - 3}')} مورد دیگر…',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF657381),
                      ),
                    ),
                ] else
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F5F7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'فقط مشاهده شده',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF657381),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _consumptionLine(ScannedProductConsumption c) {
    final amount = _formatAmount(c.servingSize, c.unit);
    final calories = c.calories % 1 == 0
        ? c.calories.toInt().toString()
        : c.calories.toStringAsFixed(1);
  return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF6EB),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'مصرف شده',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF018A08),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              [
                if (amount.isNotEmpty) amount,
                '${toPersianNumber(calories)} کیلوکالری',
                _mealLabel(c.mealType),
                _formatDate(c.consumedAt),
              ].where((s) => s.isNotEmpty).join(' · '),
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF464E59),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String? url) {
    if (url != null && url.isNotEmpty) {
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
        Icons.image_not_supported_outlined,
        color: Color(0xFF018A08),
        size: 22,
      ),
    );
  }

  String _formatAmount(double? size, String? unit) {
    if (size == null) return '';
    // The server stores tablespoons as grams (x15), keeping the unit name.
    if (unit == 'tbsp') size = size / 15;
    final value = size % 1 == 0 ? size.toInt().toString() : size.toStringAsFixed(1);
    final localized = toPersianNumber(value);
    switch (unit) {
      case 'g':
        return '$localized گرم';
      case 'ml':
        return '$localized میلی‌لیتر';
      case 'tbsp':
        return '$localized قاشق غذاخوری';
      default:
        return localized;
    }
  }

  String _mealLabel(String mealType) {
    switch (mealType.toUpperCase()) {
      case 'BREAKFAST':
        return 'صبحانه';
      case 'LUNCH':
        return 'ناهار';
      case 'DINNER':
        return 'شام';
      default:
        return 'میان‌وعده';
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final y = local.year.toString();
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return toPersianNumber('$y/$m/$d');
  }
}
