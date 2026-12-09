import 'package:flutter/material.dart';
import 'package:main_app/widgets/one_attribute_list.dart';
import 'package:main_app/widgets/one_attribute_list_item.dart';
import 'package:main_app/screens/dashboard_page/weekly_consumption_card.dart';
import 'package:main_app/screens/dashboard_page/yearly_consumption_card.dart';
import 'package:main_app/screens/dashboard_page/monthly_consumption_card.dart';
import 'package:main_app/screens/dashboard_page/daily_consumption_card.dart';
import 'package:main_app/screens/home_page/services/consumption_history_service.dart';
import 'recent_search_screen.dart';

class ConsumptionDetailsPage extends StatefulWidget {
  final String title;
  final String unitLabel;
  final List<double> primaryValues;
  final List<double> recommendedValues;
  // "Salemina effect": simulated consumption if the user had picked the
  // healthiest alternative in each cluster. When non-empty and comparison
  // is enabled, this series replaces the recommended-limit series.
  final List<double> simulatedValues;

  const ConsumptionDetailsPage({
    Key? key,
    required this.title,
    required this.unitLabel,
    required this.primaryValues,
    required this.recommendedValues,
    this.simulatedValues = const [],
  }) : super(key: key);

  @override
  State<ConsumptionDetailsPage> createState() => _ConsumptionDetailsPageState();
}

class _ConsumptionDetailsPageState extends State<ConsumptionDetailsPage> {
  bool isComparisonEnabled = false;
  int selectedCategoryIndex = 0;
  int selectedPeriodIndex = 0; // default to Daily

  final List<String> categories = ['سالم', 'متوسط', 'ناسالم'];
  final List<String> periods = ['روزانه','هفتگی','ماهانه','سالانه' ];

  List<double> _tail(List<double> values, int count) {
    if (values.isEmpty) return const [0];
    if (values.length <= count) return values;
    return values.sublist(values.length - count);
  }

  bool get _hasSimulated => widget.simulatedValues.isNotEmpty;

  List<double> get dailyPrimary => _tail(widget.primaryValues, 1);
  List<double> get dailyRecommended => _tail(widget.recommendedValues, 1);
  List<double> get dailySimulated =>
      _hasSimulated ? _tail(widget.simulatedValues, 1) : dailyRecommended;

  List<double> get weeklyPrimary => _tail(widget.primaryValues, 7);
  List<double> get weeklyRecommended => _tail(widget.recommendedValues, 7);
  List<double> get weeklySimulated =>
      _hasSimulated ? _tail(widget.simulatedValues, 7) : weeklyRecommended;

  List<double> get monthlyPrimary => _tail(widget.primaryValues, 30);
  List<double> get monthlyRecommended => _tail(widget.recommendedValues, 30);
  List<double> get monthlySimulated =>
      _hasSimulated ? _tail(widget.simulatedValues, 30) : monthlyRecommended;

  // When comparison is on and simulated data exists, show the simulated
  // ("with Salemina alternatives") series as the green comparison; otherwise
  // fall back to the recommended-limit series.
  List<double> get _effectiveSecondaryYearly =>
      (isComparisonEnabled && _hasSimulated)
          ? widget.simulatedValues
          : widget.recommendedValues;

  // What the user ate in the chosen period, with this page's nutrient. Loaded from the server.
  List<ConsumedHistoryItem> _consumed = [];
  bool _loadingList = true;
  bool _listFailed = false;

  static const _periodDays = [1, 7, 30, 365];

  @override
  void initState() {
    super.initState();
    _loadConsumed();
  }

  Future<void> _loadConsumed() async {
    setState(() {
      _loadingList = true;
      _listFailed = false;
    });
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: _periodDays[selectedPeriodIndex] - 1));
    try {
      // The server compares UTC dates, so ask one day wider and cut to local days here.
      final items = (await ConsumptionHistoryService.fetchConsumed(
        startDate: from.subtract(const Duration(days: 1)),
        endDate: now.add(const Duration(days: 1)),
        limit: 200, // server maximum
      ))
          .where((i) => !i.consumedAt.toLocal().isBefore(from))
          .toList();
      if (!mounted) return;
      setState(() {
        _consumed = items;
        _loadingList = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingList = false;
        _listFailed = true;
      });
    }
  }

  double _amountOf(ConsumedHistoryItem i) {
    switch (widget.title) {
      case 'کالری':
        return i.calories;
      case 'قند':
        return i.sugar;
      case 'چربی':
        return i.fat;
      case 'نمک':
        return i.salt;
      case 'اسید چرب':
        return i.transFat;
      default:
        return 0;
    }
  }

  String _fmt(double v) {
    final t = v >= 10 ? v.round().toString() : v.toStringAsFixed(1);
    return t.endsWith('.0') ? t.substring(0, t.length - 2) : t;
  }

  /// Products of the period ordered by how much of this nutrient they gave.
  /// Tab by the share of the period's recommended limit: under 15% سالم, under 35% متوسط, else ناسالم.
  List<OneAttributeList> _rows({required bool onlySelectedTab}) {
    final limit = dailyRecommended.last * _periodDays[selectedPeriodIndex];
    final sorted = _consumed.where((i) => _amountOf(i) > 0).toList()
      ..sort((a, b) => _amountOf(b).compareTo(_amountOf(a)));
    return [
      for (final i in sorted)
        if (!onlySelectedTab ||
            (limit > 0 ? (_amountOf(i) / limit < 0.15 ? 0 : _amountOf(i) / limit < 0.35 ? 1 : 2) : 0) ==
                selectedCategoryIndex)
          OneAttributeList(
            barcode: i.barcode.isEmpty ? null : i.barcode,
            imagePath: '',
            imageUrl: i.imageUrl,
            name: i.productName,
            indicator: widget.title,
            value: '${_fmt(_amountOf(i))} ${widget.unitLabel}',
            weight: i.amountLabel,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: MediaQuery.of(context).size.height * 0.08,
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        title: Align(
          alignment: Alignment.centerRight,
          child: Text(
            widget.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.zero,
          child: Column(

            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildToggleButtons(periods, selectedPeriodIndex, (index) {
                setState(() {
                  selectedPeriodIndex = index;
                });
                _loadConsumed();
              }),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: _buildConsumptionCard(),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: _buildComparisonToggle(),
              ),
              const SizedBox(height: 16),
              _buildToggleButtons(categories, selectedCategoryIndex, (index) {
                setState(() {
                  selectedCategoryIndex = index;
                });
              }),
              Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      textDirection: TextDirection.ltr,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => RecentSearchScreen(
                                  title: 'بیشترین سهم از ${widget.title}',
                                  items: _rows(onlySelectedTab: true),
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            "مشاهده همه",
                            style: TextStyle(
                              color: Color(0xFF018A08),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Text(
                          'بیشترین سهم از ${widget.title}',
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_loadingList)
                      const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())
                    else if (_listFailed)
                      TextButton(onPressed: _loadConsumed, child: const Text('خطا در بارگذاری. دوباره تلاش کنید'))
                    else if (_rows(onlySelectedTab: true).isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('در این بخش و بازه محصولی ثبت نشده است.',
                            style: TextStyle(color: Color(0xFF657380))),
                      )
                    else
                      ...[
                        for (final row in _rows(onlySelectedTab: true).take(10))
                          OneAttributeListItem(product: row),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConsumptionCard() {
    final useSimulated = isComparisonEnabled && _hasSimulated;
    switch (selectedPeriodIndex) {
      case 3: // Yearly
        return YearlyConsumptionChart(
          primaryValues: widget.primaryValues,
          secondaryValues: _effectiveSecondaryYearly,
          isComparisonMode: isComparisonEnabled,
          title: widget.title,
        );
      case 2: // Monthly
        return MonthlyConsumptionChart(
          primaryValues: monthlyPrimary,
          secondaryValues:
              useSimulated ? monthlySimulated : monthlyRecommended,
          isComparisonMode: isComparisonEnabled,
          title: widget.title,
        );
      case 1: // Weekly
        return WeeklyConsumptionCard(
          primaryValues: weeklyPrimary,
          secondaryValues: useSimulated ? weeklySimulated : weeklyRecommended,
          highlightedIndex: weeklyPrimary.length - 1,
          isComparisonMode: isComparisonEnabled, title: widget.title,
        );
      case 0: // Daily
      default:
        return DailyConsumptionCard(
          consumed: dailyPrimary.last,
          recommendedLimit:
              useSimulated ? dailySimulated.last : dailyRecommended.last,
          unitLabel: widget.unitLabel,
          isComparisonEnabled: isComparisonEnabled,
          title: widget.title,
        );
    }
  }

  Widget _buildToggleButtons(
      List<String> items,
      int selectedIndex,
      Function(int) onSelect,
      ) {
    final isThreeItems = items.length == 3;

    return Container(
      alignment: Alignment.center,
      width: MediaQuery.of(context).size.width * 0.88,
      height: MediaQuery.of(context).size.height * 0.05,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: ToggleButtons(
        borderRadius: BorderRadius.circular(8),
        isSelected:
        List.generate(items.length, (i) => i == selectedIndex),
        onPressed: onSelect,
        fillColor: Colors.white,
        selectedColor: Colors.black,
        color: Colors.black,
        borderColor: Colors.transparent,
        selectedBorderColor: Colors.transparent,
        renderBorder: false,
        children: items
            .map((text) =>
            _buildToggleButton(text, text == items[selectedIndex], isThreeItems))
            .toList(),
      ),
    );
  }

  Widget _buildToggleButton(
      String text,
      bool isSelected,
      bool isThreeItems,
      ) {
    double width = isThreeItems
        ? MediaQuery.of(context).size.width * 0.285
        : MediaQuery.of(context).size.width * 0.21;

    return Container(
      alignment: Alignment.center,
      height: MediaQuery.of(context).size.height * 0.04,
      width: width,
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        boxShadow: isSelected
            ? [BoxShadow(color: Colors.grey.shade300, blurRadius: 4, spreadRadius: 1)]
            : [],
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildComparisonToggle() {
    return GestureDetector(
      onTap: () {
        setState(() {
          isComparisonEnabled = !isComparisonEnabled;
        });
      },
      child: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height * 0.061,
        decoration: BoxDecoration(
          color: isComparisonEnabled
              ? const Color(0xFFD6ECD8)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isComparisonEnabled
                ? const Color(0xFFD6ECD8)
                : Colors.grey,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'مقایسه مصرف پیشنهاد های سالمینا',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 8),
            Switch(
              value: isComparisonEnabled,
              onChanged: (value) {
                setState(() {
                  isComparisonEnabled = value;
                });
              },
              activeColor: const Color(0xFF018A08),
            ),
          ],
        ),
      ),
    );
  }
}