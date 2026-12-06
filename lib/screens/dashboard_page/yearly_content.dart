import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'consumption_details_page.dart';
import 'dashboard_format.dart';
import 'dashboard_locked.dart';
import 'services/dashboard_service.dart';
import 'threshold_charts.dart';

class YearlyContent extends StatefulWidget {
  const YearlyContent({super.key});

  @override
  State<YearlyContent> createState() => _YearlyContentState();
}

class _YearlyContentState extends State<YearlyContent> {
  late Future<YearlyDashboardData> _yearlyFuture;

  @override
  void initState() {
    super.initState();
    _yearlyFuture = DashboardService().fetchYearlySummary();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: FutureBuilder<YearlyDashboardData>(
        future: _yearlyFuture,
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
                        _yearlyFuture = DashboardService().fetchYearlySummary();
                      });
                    },
                    child: const Text('تلاش مجدد'),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildMetricCard(
                  context: context,
                  title: 'کالری',
                  color: Colors.green[800]!,
                  values: data.caloriesByMonth,
                  simulatedValues: data.simulatedCaloriesByMonth,
                  dailyRecommended: data.recommendedCalories,
                  year: data.year,
                  unitLabel: 'کیلوکالری',
                ),
                const SizedBox(height: 12),
                _buildMetricCard(
                  context: context,
                  title: 'اسید چرب',
                  color: Colors.purple[800]!,
                  values: data.transFattyAcidsByMonth,
                  simulatedValues: data.simulatedTransFattyAcidsByMonth,
                  dailyRecommended: data.recommendedTransFattyAcids,
                  year: data.year,
                  unitLabel: 'گرم',
                ),
                const SizedBox(height: 12),
                _buildMetricCard(
                  context: context,
                  title: 'چربی',
                  color: Colors.orange[800]!,
                  values: data.fatByMonth,
                  simulatedValues: data.simulatedFatByMonth,
                  dailyRecommended: data.recommendedFat,
                  year: data.year,
                  unitLabel: 'گرم',
                ),
                const SizedBox(height: 12),
                _buildMetricCard(
                  context: context,
                  title: 'نمک',
                  color: Colors.blue[800]!,
                  values: data.saltByMonth,
                  simulatedValues: data.simulatedSaltByMonth,
                  dailyRecommended: data.recommendedSalt,
                  year: data.year,
                  unitLabel: 'گرم',
                ),
                const SizedBox(height: 12),
                _buildMetricCard(
                  context: context,
                  title: 'قند',
                  color: Colors.red[800]!,
                  values: data.sugarByMonth,
                  simulatedValues: data.simulatedSugarByMonth,
                  dailyRecommended: data.recommendedSugar,
                  year: data.year,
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
    required int year,
    required String unitLabel,
  }) {
    final consumed = periodConsumedTotal(values);
    final recommended = periodRecommendedLimit(
      dailyRecommended,
      DashboardPeriodLimit.yearly,
      year: year,
    );
    final remaining = recommended - consumed;
    final pointRecommended = periodPointRecommendedLimits(
      dailyLimit: dailyRecommended,
      period: DashboardPeriodLimit.yearly,
      pointCount: values.length,
      year: year,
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
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(
              '${formatDashboardAmount(consumed)} $unitLabel',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
            ),
            Text(
              allowedLimitCaption(recommended, unitLabel),
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: dashboardThresholdColor),
            ),
            Text(
              remainingLimitCaption(remaining, unitLabel),
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: remaining < 0 ? dashboardOverLimitColor : const Color(0xFF657381),
              ),
            ),
            Expanded(child: _buildAreaChart(values, color, pointRecommended)),
            dashboardThresholdLegend(),
          ],
        ),
        ),
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 5, spreadRadius: 1)],
    );
  }

  List<double> _expandToYear(List<double> values) {
    if (values.isEmpty) return List<double>.filled(365, 0);
    if (values.length >= 365) return values.sublist(values.length - 365);
    final pad = List<double>.filled(365 - values.length, values.first);
    return [...pad, ...values];
  }

  Widget _buildAreaChart(List<double> values, Color color, List<double> thresholds) {
    final visible = values.isEmpty ? [0.0] : values;
    final data = List.generate(
      visible.length,
      (i) => DashboardChartPoint('Month${i + 1}', visible[i], color),
    );
    final limitPoints = List<DashboardChartPoint>.generate(data.length, (index) {
      final limit = index < thresholds.length ? thresholds[index] : 0.0;
      return DashboardChartPoint(data[index].x, limit, dashboardThresholdColor);
    });
    return SfCartesianChart(
      tooltipBehavior: TooltipBehavior(enable: true, header: ''),
      primaryXAxis: const CategoryAxis(isVisible: false),
      primaryYAxis: dashboardHiddenNumericAxis(
        values: visible,
        thresholds: thresholds,
      ),
      series: <CartesianSeries>[
        SplineAreaSeries<DashboardChartPoint, String>(
          dataSource: data,
          xValueMapper: (d, _) => d.x,
          yValueMapper: (d, _) => d.y,
          color: color.withOpacity(0.3),
          borderColor: color,
          borderWidth: 0.5,
        ),
        dashboardThresholdSeries(limitPoints),
      ],
    );
  }
}
