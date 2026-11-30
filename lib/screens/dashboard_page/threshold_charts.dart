import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

const Color dashboardThresholdColor = Color(0xFF018A08);
const Color dashboardOverLimitColor = Color(0xFFC62828);

class DashboardChartPoint {
  final String x;
  final double y;
  final Color color;

  const DashboardChartPoint(this.x, this.y, this.color);
}

double dashboardChartMaxY(List<double> values, List<double> thresholds) {
  var peak = 0.0;
  for (final value in values) {
    if (value > peak) peak = value;
  }
  for (final value in thresholds) {
    if (value > peak) peak = value;
  }
  return peak <= 0 ? 1 : peak * 1.2;
}

Color consumptionBarColor(double value, double threshold, Color base) {
  if (threshold > 0 && value > threshold) return dashboardOverLimitColor;
  return base;
}

NumericAxis dashboardHiddenNumericAxis({
  required List<double> values,
  required List<double> thresholds,
}) {
  return NumericAxis(
    isVisible: false,
    minimum: 0,
    maximum: dashboardChartMaxY(values, thresholds),
  );
}

LineSeries<DashboardChartPoint, String> dashboardThresholdSeries(
  List<DashboardChartPoint> points,
) {
  return LineSeries<DashboardChartPoint, String>(
    dataSource: points,
    xValueMapper: (point, _) => point.x,
    yValueMapper: (point, _) => point.y,
    color: dashboardThresholdColor,
    width: 1.6,
    dashArray: const <double>[7, 4],
    markerSettings: const MarkerSettings(isVisible: false),
    name: 'حد مجاز',
    enableTooltip: false,
  );
}

Widget dashboardThresholdLegend() {
  return const Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Text(
        'حد مجاز',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: dashboardThresholdColor,
        ),
      ),
      SizedBox(width: 6),
      _DashedLegendLine(),
    ],
  );
}

class _DashedLegendLine extends StatelessWidget {
  const _DashedLegendLine();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(22, 8),
      painter: _DashedLinePainter(),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = dashboardThresholdColor
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const dash = 4.0;
    const gap = 3.0;
    var x = 0.0;
    final y = size.height / 2;
    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset((x + dash).clamp(0, size.width), y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
