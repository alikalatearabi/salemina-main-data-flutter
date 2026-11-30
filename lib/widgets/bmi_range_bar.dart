import 'package:flutter/material.dart';
import 'package:main_app/utility/bmi_calculator.dart';
import 'package:main_app/utility/english_to_persian_number.dart';

class BmiRangeBar extends StatelessWidget {
  final double bmi;
  final double? targetBmi;

  static const double _scaleMin = 15;
  static const double _scaleMax = 40;

  const BmiRangeBar({
    super.key,
    required this.bmi,
    this.targetBmi,
  });

  @override
  Widget build(BuildContext context) {
    final label = BmiCalculator.categoryFa(bmi);
    final bmiText = toPersianNumber(bmi.toStringAsFixed(1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          textDirection: TextDirection.rtl,
          children: [
            Text(
              'BMI شما: $bmiText',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF232A34),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: _categoryColor(bmi).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _categoryColor(bmi), width: 1.2),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _categoryColor(bmi),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return SizedBox(
              height: 28,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Row(
                      children: [
                        _zone(width, 15, 18.5, const Color(0xFF4BB4D7)),
                        _zone(width, 18.5, 25, const Color(0xFF018A08)),
                        _zone(width, 25, 30, const Color(0xFFF5AE32)),
                        _zone(width, 30, 40, const Color(0xFFF2506E)),
                      ],
                    ),
                    _marker(width, bmi, const Color(0xFF232A34)),
                    if (targetBmi != null)
                      _marker(width, targetBmi!, const Color(0xFF018A08), hollow: true),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ScaleLabel('کمبود'),
              _ScaleLabel('سالم'),
              _ScaleLabel('اضافه'),
              _ScaleLabel('چاقی'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _zone(double totalWidth, double from, double to, Color color) {
    final fraction = (to - from) / (_scaleMax - _scaleMin);
    return Container(
      width: totalWidth * fraction,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: from == _scaleMin
            ? const BorderRadius.horizontal(left: Radius.circular(6))
            : to == _scaleMax
                ? const BorderRadius.horizontal(right: Radius.circular(6))
                : null,
      ),
    );
  }

  Widget _marker(double width, double value, Color color, {bool hollow = false}) {
    final clamped = value.clamp(_scaleMin, _scaleMax);
    final left = ((clamped - _scaleMin) / (_scaleMax - _scaleMin)) * width - 7;
    return Positioned(
      left: left,
      top: -4,
      child: Container(
        width: 14,
        height: 18,
        decoration: BoxDecoration(
          color: hollow ? Colors.white : color,
          border: Border.all(color: color, width: 2.5),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Color _categoryColor(double value) {
    if (value < BmiCalculator.healthyMin) return const Color(0xFF4BB4D7);
    if (value <= BmiCalculator.healthyMax) return const Color(0xFF018A08);
    if (value < 30) return const Color(0xFFF5AE32);
    return const Color(0xFFF2506E);
  }
}

class _ScaleLabel extends StatelessWidget {
  final String text;
  const _ScaleLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        color: Color(0xFF657381),
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
