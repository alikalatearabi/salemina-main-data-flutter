import 'package:flutter/material.dart';
import 'package:main_app/screens/home_page/consumption_history_bottom_sheet.dart';
import 'package:main_app/screens/home_page/services/consumption_history_service.dart';
import 'package:main_app/screens/home_page/services/home_refresh_notifier.dart';
import 'package:main_app/screens/product_page/product_page.dart';
import 'package:main_app/utility/english_to_persian_number.dart';

/// Home-page preview of recent consumed products + entry to full history.
class ConsumptionHistorySection extends StatefulWidget {
  const ConsumptionHistorySection({super.key});

  @override
  State<ConsumptionHistorySection> createState() =>
      _ConsumptionHistorySectionState();
}

class _ConsumptionHistorySectionState extends State<ConsumptionHistorySection> {
  bool _loading = true;
  String? _error;
  List<ConsumedHistoryItem> _items = const [];

  @override
  void initState() {
    super.initState();
    HomeRefreshNotifier.instance.tick.addListener(_onRefreshRequested);
    _load();
  }

  @override
  void dispose() {
    HomeRefreshNotifier.instance.tick.removeListener(_onRefreshRequested);
    super.dispose();
  }

  void _onRefreshRequested() => _load();

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await ConsumptionHistoryService.fetchConsumed(limit: 5);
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

  void _openFullHistory() {
    showConsumptionHistoryBottomSheet(context);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'تاریخچه مصرف',
                    style: TextStyle(
                      color: Color(0xFF013C04),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _openFullHistory,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF018A08),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'مشاهده همه',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'محصولات اسکن و مصرف‌شده اخیر شما',
              style: TextStyle(
                color: Color(0xFF657381),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            _buildBody(),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    if (_error != null) {
      return Column(
        children: [
          Text(
            'بارگذاری تاریخچه ممکن نشد.',
            style: const TextStyle(color: Color(0xFF657381), fontSize: 12),
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: _load,
            child: const Text('تلاش مجدد', style: TextStyle(fontSize: 12)),
          ),
        ],
      );
    }

    if (_items.isEmpty) {
      return GestureDetector(
        onTap: _openFullHistory,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F9FA),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Column(
            children: [
              Icon(Icons.history, color: Color(0xFF018A08), size: 28),
              SizedBox(height: 8),
              Text(
                'هنوز مصرفی ثبت نشده است',
                style: TextStyle(
                  color: Color(0xFF464E59),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'با ثبت وعده یا اسکن محصول، تاریخچه اینجا دیده می‌شود',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF657381), fontSize: 11),
              ),
            ],
          ),
        ),
      );
    }

    final preview = _items.take(3).toList();
    return Column(
      children: [
        for (var i = 0; i < preview.length; i++) ...[
          if (i > 0)
            const Divider(height: 16, color: Color(0xFFE3E6EA)),
          _PreviewTile(item: preview[i]),
        ],
      ],
    );
  }
}

class _PreviewTile extends StatelessWidget {
  final ConsumedHistoryItem item;

  const _PreviewTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final calories = item.calories % 1 == 0
        ? item.calories.toInt().toString()
        : item.calories.toStringAsFixed(1);

    return InkWell(
      onTap: item.barcode.isEmpty
          ? null
          : () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ProductPage(barcode: item.barcode),
                ),
              );
            },
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 48,
              height: 48,
              child: item.imageUrl.isNotEmpty
                  ? Image.network(
                      item.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF232A34),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.mealLabel} · ${toPersianNumber(calories)} کیلوکالری',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF657381),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_left, color: Color(0xFF9AA3AD), size: 20),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFEAF7EE),
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_outlined,
        color: Color(0xFF018A08),
        size: 20,
      ),
    );
  }
}
