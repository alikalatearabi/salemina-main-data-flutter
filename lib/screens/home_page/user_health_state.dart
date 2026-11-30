import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'health_helpers.dart';
import 'services/warning_service.dart';
import 'utils.dart' show toPersianNumber;

class HealthStatusWidget extends StatefulWidget {
  final HealthStatusInfo statusInfo;
  final int maxHealthLevel;
  final VoidCallback? onWarningPressed;

  const HealthStatusWidget({
    super.key,
    required this.statusInfo,
    this.maxHealthLevel = 5,
    this.onWarningPressed,
  });

  @override
  State<HealthStatusWidget> createState() => _HealthStatusWidgetState();
}

class _HealthStatusWidgetState extends State<HealthStatusWidget> {
  int? _warningCount;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadWarningCount();
  }

  Future<void> _loadWarningCount() async {
    try {
      final warnings = await WarningService().getHealthWarnings();
      if (!mounted) return;
      setState(() {
        _warningCount = warnings.length;
        _loaded = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loaded = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool showWarningButton = widget.statusInfo.levelValue < widget.maxHealthLevel;

    return Container(
      margin: const EdgeInsets.only(top: 16),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(
            widget.statusInfo.iconAsset,
            width: 56,
            height: 56,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.statusInfo.title,
                      style: TextStyle(
                        color: widget.statusInfo.color,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (showWarningButton) _buildWarningButton(),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: List.generate(widget.maxHealthLevel, (index) {
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        height: 8,
                        decoration: BoxDecoration(
                          color: index < widget.statusInfo.levelValue
                              ? widget.statusInfo.color
                              : const Color(0xFFE0E0E0),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningButton() {
    final count = _warningCount;
    final label = (_loaded && count != null && count > 0)
        ? '+${toPersianNumber(count.toString())} هشدار'
        : 'هشدارها';
    return InkWell(
      onTap: widget.onWarningPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFDE7EA),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFD93F54),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.arrow_right_rounded,
              color: Color(0xFFD93F54),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
