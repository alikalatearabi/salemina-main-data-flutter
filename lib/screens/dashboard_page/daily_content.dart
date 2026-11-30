import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'consumption_details_page.dart';
import 'dashboard_format.dart';
import 'services/dashboard_service.dart';
import 'threshold_charts.dart';

class DailyContent extends StatefulWidget {
  DailyContent({super.key});

  @override
  State<DailyContent> createState() => _DailyContentState();
}

class _DailyContentState extends State<DailyContent> {
  final GlobalKey _myWidgetKey = GlobalKey();
  Size? myWidgetSize;
  late Future<DailyDashboardData> _dailyFuture;

  @override
  void initState() {
    super.initState();
    _dailyFuture = DashboardService().fetchDailySummary();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox renderBox =
          _myWidgetKey.currentContext!.findRenderObject() as RenderBox;
      setState(() {
        myWidgetSize = renderBox.size;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: _myWidgetKey,
      alignment: Alignment.center,
      padding: EdgeInsets.all(24),
      child: FutureBuilder<DailyDashboardData>(
        future: _dailyFuture,
        builder: (context, snapshot) {
          if (myWidgetSize == null ||
              snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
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
                        _dailyFuture = DashboardService().fetchDailySummary();
                      });
                    },
                    child: const Text('تلاش مجدد'),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!;
          final consumedSeries = _constantSeries(_valueForTitle(data, 'کالری'));
          final recommendedSeries =
              _constantSeries(_recommendedForTitle(data, 'کالری'));
          final simulatedSeries =
              _constantSeries(_simulatedForTitle(data, 'کالری'));

          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            textDirection: TextDirection.ltr,
            children: [
              Row(
                textDirection: TextDirection.ltr,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMetricCard(
                    context: context,
                    title: 'کالری',
                    color: Colors.green[800]!,
                    consumed: data.totalCalories,
                    recommended: data.recommendedCalories,
                    unitLabel: 'کیلوکالری',
                    detailsPrimaryValues: consumedSeries,
                    detailsRecommendedValues: recommendedSeries,
                    detailsSimulatedValues: simulatedSeries,
                  ),
                  _buildMetricCard(
                    context: context,
                    title: 'اسید چرب',
                    color: Colors.purple[800]!,
                    consumed: data.totalTransFattyAcids,
                    recommended: data.recommendedTransFattyAcids,
                    unitLabel: 'گرم',
                    detailsPrimaryValues:
                        _constantSeries(_valueForTitle(data, 'اسید چرب')),
                    detailsRecommendedValues:
                        _constantSeries(_recommendedForTitle(data, 'اسید چرب')),
                    detailsSimulatedValues:
                        _constantSeries(_simulatedForTitle(data, 'اسید چرب')),
                  ),
                ],
              ),
              Row(
                textDirection: TextDirection.ltr,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMetricCard(
                    context: context,
                    title: 'چربی',
                    color: Colors.orange[800]!,
                    consumed: data.totalFat,
                    recommended: data.recommendedFat,
                    unitLabel: 'گرم',
                    detailsPrimaryValues:
                        _constantSeries(_valueForTitle(data, 'چربی')),
                    detailsRecommendedValues:
                        _constantSeries(_recommendedForTitle(data, 'چربی')),
                    detailsSimulatedValues:
                        _constantSeries(_simulatedForTitle(data, 'چربی')),
                  ),
                  _buildMetricCard(
                    context: context,
                    title: 'نمک',
                    color: Colors.blue[800]!,
                    consumed: data.totalSalt,
                    recommended: data.recommendedSalt,
                    unitLabel: 'گرم',
                    detailsPrimaryValues:
                        _constantSeries(_valueForTitle(data, 'نمک')),
                    detailsRecommendedValues:
                        _constantSeries(_recommendedForTitle(data, 'نمک')),
                    detailsSimulatedValues:
                        _constantSeries(_simulatedForTitle(data, 'نمک')),
                  ),
                ],
              ),
              _buildSugarCard(context, data),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMetricCard({
    required BuildContext context,
    required String title,
    required Color color,
    required double consumed,
    required double recommended,
    required String unitLabel,
    required List<double> detailsPrimaryValues,
    required List<double> detailsRecommendedValues,
    List<double> detailsSimulatedValues = const [],
  }) {
    final remaining = recommended - consumed;
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ConsumptionDetailsPage(
              title: title,
              unitLabel: unitLabelForMetricTitle(title),
              primaryValues: detailsPrimaryValues,
              recommendedValues: detailsRecommendedValues,
              simulatedValues: detailsSimulatedValues,
            ),
          ),
        );
      },
      child: Container(
        height: myWidgetSize!.height * 0.326,
        width: MediaQuery.of(context).size.width * 0.41,
        padding: const EdgeInsets.all(16),
        decoration: _boxDecoration(),
        child: Column(
          textDirection: TextDirection.ltr,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              '${formatDashboardAmount(consumed)} $unitLabel',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: remaining < 0 ? dashboardOverLimitColor : color,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                allowedLimitCaption(recommended, unitLabel),
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: dashboardThresholdColor,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                remainingLimitCaption(remaining, unitLabel),
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: remaining < 0
                      ? dashboardOverLimitColor
                      : const Color(0xFF657381),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(child: _buildPieChart(color, consumed, recommended)),
          ],
        ),
      ),
    );
  }

  Widget _buildSugarCard(BuildContext context, DailyDashboardData data) {
    final consumed = data.totalSugar;
    final recommended = data.recommendedSugar;
    final remaining = recommended - consumed;
    final detailsPrimaryValues = _constantSeries(_valueForTitle(data, 'قند'));
    final detailsRecommendedValues =
        _constantSeries(_recommendedForTitle(data, 'قند'));
    final detailsSimulatedValues =
        _constantSeries(_simulatedForTitle(data, 'قند'));

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ConsumptionDetailsPage(
              title: 'قند',
              unitLabel: unitLabelForMetricTitle('قند'),
              primaryValues: detailsPrimaryValues,
              recommendedValues: detailsRecommendedValues,
              simulatedValues: detailsSimulatedValues,
            ),
          ),
        );
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalW = constraints.maxWidth;
          final screenW = MediaQuery.of(context).size.width;
          final cardW = screenW * 0.41;
          final eachSpace = (totalW - 2 * cardW) / 3;
          final sugarW = 2 * cardW + eachSpace;
          return Container(
            height: myWidgetSize!.height * 0.2,
            width: sugarW,
            padding: const EdgeInsets.all(16),
            decoration: _boxDecoration(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              textDirection: TextDirection.rtl,
              children: [
                Column(
                  textDirection: TextDirection.ltr,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('قند',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${formatDashboardAmount(consumed)} گرم',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: remaining < 0
                              ? dashboardOverLimitColor
                              : Colors.red,
                        )),
                    const SizedBox(height: 4),
                    Text(
                      allowedLimitCaption(recommended, 'گرم'),
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: dashboardThresholdColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      remainingLimitCaption(remaining, 'گرم'),
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: remaining < 0
                            ? dashboardOverLimitColor
                            : const Color(0xFF657381),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Expanded(
                    child: _buildPieChart(
                        Colors.red[800]!, consumed, recommended)),
              ],
            ),
          );
        },
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(color: Colors.grey.shade200, blurRadius: 5, spreadRadius: 1)
      ],
    );
  }

  List<double> _constantSeries(double value) {
    return List<double>.filled(365, value);
  }

  double _valueForTitle(DailyDashboardData data, String title) {
    switch (title) {
      case 'کالری':
        return data.totalCalories;
      case 'اسید چرب':
        return data.totalTransFattyAcids;
      case 'چربی':
        return data.totalFat;
      case 'نمک':
        return data.totalSalt;
      case 'قند':
        return data.totalSugar;
      default:
        return 0;
    }
  }

  double _recommendedForTitle(DailyDashboardData data, String title) {
    switch (title) {
      case 'کالری':
        return data.recommendedCalories;
      case 'اسید چرب':
        return data.recommendedTransFattyAcids;
      case 'چربی':
        return data.recommendedFat;
      case 'نمک':
        return data.recommendedSalt;
      case 'قند':
        return data.recommendedSugar;
      default:
        return 0;
    }
  }

  double _simulatedForTitle(DailyDashboardData data, String title) {
    switch (title) {
      case 'کالری':
        return data.simulatedCalories ?? data.totalCalories;
      case 'اسید چرب':
        return data.simulatedTransFattyAcids ?? data.totalTransFattyAcids;
      case 'چربی':
        return data.simulatedFat ?? data.totalFat;
      case 'نمک':
        return data.simulatedSalt ?? data.totalSalt;
      case 'قند':
        return data.simulatedSugar ?? data.totalSugar;
      default:
        return 0;
    }
  }

  Widget _buildPieChart(
      Color pieColor, double currentAmount, double totalAmount) {
    final safeTotal = totalAmount <= 0 ? 1 : totalAmount;
    final percentage =
        ((currentAmount / safeTotal) * 100).clamp(0, 999.0).toDouble();
    final overLimit = currentAmount > totalAmount && totalAmount > 0;
    final chartColor = overLimit ? dashboardOverLimitColor : pieColor;
    return Align(
      alignment: Alignment.center,
      child: SfCircularChart(
        margin: EdgeInsets.zero,
        annotations: [
          CircularChartAnnotation(
            widget: Text(
              formatDashboardPercent(percentage),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: overLimit ? dashboardOverLimitColor : null,
              ),
            ),
          )
        ],
        series: [
          RadialBarSeries<_ChartData, String>(
            dataSource: [
              _ChartData(
                  'Used', percentage.clamp(0, 100).toDouble(), chartColor)
            ],
            xValueMapper: (data, _) => data.x,
            yValueMapper: (data, _) => data.y,
            pointColorMapper: (data, _) => data.color,
            maximumValue: 100,
            trackColor: Colors.grey.shade300,
            cornerStyle: CornerStyle.bothCurve,
            innerRadius: '85%',
            radius: '100%',
          ),
        ],
      ),
    );
  }
}

class _ChartData {
  final String x;
  final double y;
  final Color color;
  _ChartData(this.x, this.y, this.color);
}
