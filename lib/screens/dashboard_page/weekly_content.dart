import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'consumption_details_page.dart';
import 'dashboard_format.dart';
import 'dashboard_locked.dart';
import 'services/dashboard_service.dart';
import 'threshold_charts.dart';

class WeeklyContent extends StatefulWidget {
  const WeeklyContent({super.key});

  @override
  State<WeeklyContent> createState() => _WeeklyContentState();
}

class _WeeklyContentState extends State<WeeklyContent> {
  late Future<WeeklyDashboardData> _weeklyFuture;

  @override
  void initState() {
    super.initState();
    _weeklyFuture = DashboardService().fetchWeeklySummary();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: FutureBuilder<WeeklyDashboardData>(
        future: _weeklyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if ('${snapshot.error}'.contains('(402)')) {
            return const Center(child: DashboardLocked());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'خطا در دریافت اطلاعات داشبورد',
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _weeklyFuture = DashboardService().fetchWeeklySummary();
                      });
                    },
                    child: const Text('تلاش مجدد'),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!;
          final caloriesValues = data.dailySummaries.map((e) => e.calories).toList();
          final fatValues = data.dailySummaries.map((e) => e.fat).toList();
          final transValues = data.dailySummaries.map((e) => e.transFattyAcids).toList();
          final sugarValues = data.dailySummaries.map((e) => e.sugar).toList();
          final saltValues = data.dailySummaries.map((e) => e.salt).toList();
          final simCalories = data.simulatedDailySummaries.map((e) => e.calories).toList();
          final simFat = data.simulatedDailySummaries.map((e) => e.fat).toList();
          final simTrans = data.simulatedDailySummaries.map((e) => e.transFattyAcids).toList();
          final simSugar = data.simulatedDailySummaries.map((e) => e.sugar).toList();
          final simSalt = data.simulatedDailySummaries.map((e) => e.salt).toList();

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildMetricCard(
                  context: context,
                  title: 'کالری',
                  color: Colors.green[800]!,
                  values: caloriesValues,
                  simulatedValues: simCalories,
                  dailyRecommended: data.recommendedCalories,
                  unitLabel: 'کیلوکالری',
                ),
                const SizedBox(height: 12),
                _buildMetricCard(
                  context: context,
                  title: 'اسید چرب',
                  color: Colors.purple[800]!,
                  values: transValues,
                  simulatedValues: simTrans,
                  dailyRecommended: data.recommendedTransFattyAcids,
                  unitLabel: 'گرم',
                ),
                const SizedBox(height: 12),
                _buildMetricCard(
                  context: context,
                  title: 'چربی',
                  color: Colors.orange[800]!,
                  values: fatValues,
                  simulatedValues: simFat,
                  dailyRecommended: data.recommendedFat,
                  unitLabel: 'گرم',
                ),
                const SizedBox(height: 12),
                _buildMetricCard(
                  context: context,
                  title: 'نمک',
                  color: Colors.blue[800]!,
                  values: saltValues,
                  simulatedValues: simSalt,
                  dailyRecommended: data.recommendedSalt,
                  unitLabel: 'گرم',
                ),
                const SizedBox(height: 12),
                _buildMetricCard(
                  context: context,
                  title: 'قند',
                  color: Colors.red[800]!,
                  values: sugarValues,
                  simulatedValues: simSugar,
                  dailyRecommended: data.recommendedSugar,
                  unitLabel: 'گرم',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricCard({
    required BuildContext context,
    required String title,
    required Color color,
    required List<double> values,
    List<double> simulatedValues = const [],
    required double dailyRecommended,
    required String unitLabel,
  }) {
    final consumed = periodConsumedTotal(values);
    final recommended = periodRecommendedLimit(
      dailyRecommended,
      DashboardPeriodLimit.weekly,
    );
    final remaining = recommended - consumed;
    final pointRecommended = periodPointRecommendedLimits(
      dailyLimit: dailyRecommended,
      period: DashboardPeriodLimit.weekly,
      pointCount: values.length,
    );
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ConsumptionDetailsPage(
              title: title,
              unitLabel: unitLabelForMetricTitle(title),
              primaryValues: _expandToYear(values),
              recommendedValues: _expandToYear(pointRecommended),
              simulatedValues: simulatedValues.isEmpty
                  ? const []
                  : _expandToYear(simulatedValues),
            ),
          ),
        );
      },
      child: SizedBox(
        width: double.infinity,
        height: 248,
        child: Container(
        padding: const EdgeInsets.all(16),
        decoration: _boxDecoration(),
        child: Column(
          textDirection: TextDirection.ltr,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              '${formatDashboardAmount(consumed)} $unitLabel',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              allowedLimitCaption(recommended, unitLabel),
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: dashboardThresholdColor),
            ),
            const SizedBox(height: 2),
            Text(
              remainingLimitCaption(remaining, unitLabel),
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: remaining < 0 ? dashboardOverLimitColor : const Color(0xFF657381),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(child: _buildChart(values, color, pointRecommended)),
            const SizedBox(height: 6),
            dashboardThresholdLegend(),
          ],
        ),
        ),
      ),
    );
  }

  BoxDecoration _boxDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 5, spreadRadius: 1)],
  );

  List<double> _expandToYear(List<double> values) {
    if (values.isEmpty) return List<double>.filled(365, 0);
    if (values.length >= 365) {
      return values.sublist(values.length - 365);
    }
    final pad = List<double>.filled(365 - values.length, values.first);
    return [...pad, ...values];
  }

  Widget _buildChart(List<double> values, Color barColor, List<double> thresholds) {
    final visibleValues = values.length > 7 ? values.sublist(values.length - 7) : values;
    final visibleThresholds = thresholds.length > 7
        ? thresholds.sublist(thresholds.length - 7)
        : thresholds;
    final points = _getChartData(visibleValues, barColor, visibleThresholds);
    final limitPoints = List<DashboardChartPoint>.generate(points.length, (index) {
      final limit = index < visibleThresholds.length ? visibleThresholds[index] : 0.0;
      return DashboardChartPoint(points[index].x, limit, dashboardThresholdColor);
    });
    return SfCartesianChart(
      tooltipBehavior: TooltipBehavior(enable: true, header: ''),
      primaryXAxis: const CategoryAxis(isVisible: false),
      primaryYAxis: dashboardHiddenNumericAxis(
        values: visibleValues.isEmpty ? const [0.0] : visibleValues,
        thresholds: visibleThresholds,
      ),
      series: <CartesianSeries<dynamic, dynamic>>[
        ColumnSeries<DashboardChartPoint, String>(
          dataSource: points,
          xValueMapper: (data, _) => data.x,
          yValueMapper: (data, _) => data.y,
          pointColorMapper: (data, _) => data.color,
          borderRadius: const BorderRadius.all(Radius.circular(6)),
        ),
        dashboardThresholdSeries(limitPoints),
      ],
    );
  }

  List<DashboardChartPoint> _getChartData(
    List<double> values,
    Color barColor,
    List<double> thresholds,
  ) {
    if (values.isEmpty) {
      return const [
        DashboardChartPoint('Day1', 0, Colors.grey),
      ];
    }
    return List.generate(values.length, (index) {
      final isHighlighted = index == values.length - 1;
      final threshold = index < thresholds.length ? thresholds[index] : 0.0;
      final baseColor = isHighlighted ? barColor : Colors.grey.shade400;
      return DashboardChartPoint(
        'Day${index + 1}',
        values[index],
        consumptionBarColor(values[index], threshold, baseColor),
      );
    });
  }
}