import 'package:flutter/material.dart';
import 'package:main_app/widgets/one_attribute_list.dart';
import 'package:main_app/widgets/one_attribute_list_item.dart';
import 'package:main_app/screens/dashboard_page/weekly_consumption_card.dart';
import 'package:main_app/screens/dashboard_page/yearly_consumption_card.dart';
import 'package:main_app/screens/dashboard_page/monthly_consumption_card.dart';
import 'package:main_app/screens/dashboard_page/daily_consumption_card.dart';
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

  final List<OneAttributeList> recentProducts = [
    OneAttributeList(
      imagePath: 'assets/milk.png',
      name: 'شیر پرچرب پگاه',
      indicator: 'قند',
      weight: '12',
      value: '240 گرم',
    ),
    OneAttributeList(
      imagePath: 'assets/saghe.png',
      name: 'بیسکویت ساقه طلایی مینو',
      indicator: 'چربی',
      weight: '1',
      value: '12 گرم',
    ),
    OneAttributeList(
      imagePath: 'assets/dark_chocolate.png',
      name: 'شکلات تلخ 72٪ پارمیدا',
      indicator: 'کالری',
      weight: '155',
      value: '28 گرم',
    ),
  ];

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
                                builder: (context) => const RecentSearchScreen(),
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
                        const Text(
                          "جستجوهای اخیر",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: recentProducts.length,
                      itemBuilder: (context, index) {
                        return OneAttributeListItem(
                          product: recentProducts[index],
                        );
                      },
                    ),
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