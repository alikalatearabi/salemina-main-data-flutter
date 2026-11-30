import 'package:flutter/material.dart';

import 'models/health_warning.dart';

/// Compact traffic-light summary of the last 7 days for a nutrient warning.
class WeekDayBandsRow extends StatelessWidget {
  final WeekDayBands bands;
  final bool compact;

  const WeekDayBandsRow({
    super.key,
    required this.bands,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (bands.green > 0)
        _BandChip(
          count: bands.green,
          label: 'سبز',
          color: const Color(0xFF018A08),
          bg: const Color(0xFFE0F2E9),
          compact: compact,
        ),
      if (bands.orange > 0)
        _BandChip(
          count: bands.orange,
          label: 'نارنجی',
          color: const Color(0xFFC45C00),
          bg: const Color(0xFFFFF0E0),
          compact: compact,
        ),
      if (bands.red > 0)
        _BandChip(
          count: bands.red,
          label: 'قرمز',
          color: const Color(0xFFC62828),
          bg: const Color(0xFFFFEBEE),
          compact: compact,
        ),
      if (bands.empty > 0)
        _BandChip(
          count: bands.empty,
          label: 'بدون ثبت',
          color: const Color(0xFF5F6B7A),
          bg: const Color(0xFFE8ECF0),
          compact: compact,
        ),
    ];

    if (chips.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!compact)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'وضعیت روزهای هفته',
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 6,
          runSpacing: 6,
          children: chips,
        ),
      ],
    );
  }
}

class _BandChip extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final Color bg;
  final bool compact;

  const _BandChip({
    required this.count,
    required this.label,
    required this.color,
    required this.bg,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$count $label',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: compact ? 11 : 12,
        ),
      ),
    );
  }
}
