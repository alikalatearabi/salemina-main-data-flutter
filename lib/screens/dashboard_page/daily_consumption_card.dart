import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../product_page/custom_indicator_bottom_sheet.dart';
import 'custom_circular_chart.dart';
import 'dashboard_format.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../../utility/english_to_persian_number.dart';

class DailyConsumptionCard extends StatelessWidget {
  final String title;
  final double consumed;
  final double recommendedLimit;
  final String unitLabel;
  final bool isComparisonEnabled;

  const DailyConsumptionCard({
    super.key,
    required this.title,
    required this.consumed,
    required this.recommendedLimit,
    required this.unitLabel,
    required this.isComparisonEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 6, spreadRadius: 1)],
      ),
      child: Column(
        children: [
          Row(
            textDirection: TextDirection.ltr,
            children: [
               Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.elliptical(600, 50),
                          ),
                        ),
                        builder: (BuildContext ctx) {
                          return CustomIndicatorBottomSheet(
                            title: 'عنوان شاخص مد نظر',
                            description: 'توضیحات تکمیلی درباره شاخص مورد نظر...',
                            minValue: 0,
                            maxValue: 100,
                            initialValue: 50,
                            onValueChanged: (val) {
                              debugPrint('مقدار در حال تغییر: $val');
                            },
                          );
                        },
                      );
                    },
                    icon: Icon(CupertinoIcons.info,
                  color: Colors.green,))
              ),
               Spacer(),
               Padding(
                 padding: const EdgeInsets.only(right: 8.0),
                 child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                 ),
               ),
            ],
          ),
          const SizedBox(height: 8),
          _buildCircularChart(),
          const SizedBox(height: 8),
          Text(
            _todayJalali(),
            textDirection: TextDirection.rtl,
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  String _todayJalali() {
    final j = Jalali.now();
    return '${toPersianNumber('${j.day}')} ${j.formatter.mN} ${toPersianNumber('${j.year}')}';
  }

  Widget _buildCircularChart() {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: 200,
          child: CustomCircularChart(
            consumed: consumed,
            // Comparison: scale to the larger of the two so the grey (your intake) and green
            // (with Salemina's picks) arcs keep their real proportions.
            total: isComparisonEnabled
                ? (consumed > recommendedLimit ? consumed : recommendedLimit).clamp(1, double.infinity).toDouble()
                : (recommendedLimit <= 0 ? 1 : recommendedLimit),
            recommended: recommendedLimit,
            isComparisonEnabled: isComparisonEnabled,
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatDashboardAmount(consumed, fractionDigits: 0),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              isComparisonEnabled
                  ? 'با پیشنهاد سالمینا: ${formatDashboardAmount(recommendedLimit, fractionDigits: 0)} $unitLabel'
                  : 'از ${formatDashboardAmount(recommendedLimit, fractionDigits: 0)} $unitLabel',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }
}