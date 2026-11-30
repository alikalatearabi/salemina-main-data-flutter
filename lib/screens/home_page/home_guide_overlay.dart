import 'package:flutter/material.dart';
import 'package:main_app/utility/english_to_persian_number.dart';

import 'home_guide.dart';

/// A full-screen spotlight tour overlay. Draws a dimmed background with a
/// transparent rounded-rect hole around the current target widget and a
/// tooltip card with the step's title + description and Next/Skip controls.
class HomeGuideOverlay extends StatefulWidget {
  final HomeGuide guide;
  final VoidCallback onFinished;

  const HomeGuideOverlay({
    super.key,
    required this.guide,
    required this.onFinished,
  });

  @override
  State<HomeGuideOverlay> createState() => _HomeGuideOverlayState();
}

class _HomeGuideOverlayState extends State<HomeGuideOverlay> {
  int _step = 0;
  Rect? _targetRect;

  @override
  void initState() {
    super.initState();
    _computeTarget();
  }

  void _computeTarget({int retry = 0}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final step = widget.guide.steps[_step];
      final ctx = step.key.currentContext;
      if (ctx == null || !ctx.mounted) {
        if (retry < 8) {
          // Target not laid out yet — retry on the next frame.
          setState(() => _targetRect = null);
          Future.delayed(const Duration(milliseconds: 40), () {
            if (mounted) _computeTarget(retry: retry + 1);
          });
        } else {
          setState(() => _targetRect = null);
        }
        return;
      }
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) {
        if (retry < 8) {
          Future.delayed(const Duration(milliseconds: 40), () {
            if (mounted) _computeTarget(retry: retry + 1);
          });
          return;
        }
        setState(() => _targetRect = null);
        return;
      }
      final pos = box.localToGlobal(Offset.zero);
      setState(() {
        _targetRect = pos & box.size;
      });
    });
  }

  void _next() {
    if (_step < widget.guide.steps.length - 1) {
      setState(() {
        _step++;
        _targetRect = null;
      });
      _computeTarget();
    } else {
      widget.onFinished();
    }
  }

  void _skip() => widget.onFinished();

  @override
  Widget build(BuildContext context) {
    final step = widget.guide.steps[_step];
    final size = MediaQuery.of(context).size;
    final padding = 8.0;
    final hole = _targetRect?.inflate(padding);

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: _next,
        child: Stack(
          children: [
            // Dimmed background with a transparent hole.
            CustomPaint(
              size: size,
              painter: _SpotlightPainter(hole: hole),
            ),
            if (hole != null) _buildTooltip(context, step, hole, size),
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    textDirection: TextDirection.rtl,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: _skip,
                        child: const Text(
                          'رد کردن',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        toPersianNumber('گام ${_step + 1} از ${widget.guide.steps.length}'),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTooltip(
    BuildContext context,
    HomeGuideStep step,
    Rect hole,
    Size screenSize,
  ) {
    final isBelow = hole.center.dy < screenSize.height / 2;
    final cardWidth = screenSize.width - 32.0;
    final left = (screenSize.width - cardWidth) / 2;
    final top = isBelow ? hole.bottom + 12 : null;
    final bottom = isBelow ? null : screenSize.height - hole.top - 12;

    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      width: cardWidth,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          textDirection: TextDirection.rtl,
          children: [
            Text(
              step.title,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF232A34),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              step.description,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                height: 1.6,
                color: Color(0xFF657381),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              textDirection: TextDirection.rtl,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF018A08),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _step < widget.guide.steps.length - 1 ? 'بعدی' : 'متوجه شدم',
                  ),
                ),
                TextButton(
                  onPressed: _skip,
                  child: const Text(
                    'بعدا',
                    style: TextStyle(color: Color(0xFF9AA3AE)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final Rect? hole;
  const _SpotlightPainter({this.hole});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xCC000000);
    if (hole == null) {
      canvas.drawRect(Offset.zero & size, paint);
      return;
    }
    final r = RRect.fromRectAndRadius(hole!, const Radius.circular(16));
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.zero),
      paint,
    );
    // Clear the hole.
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRRect(r, Paint()..blendMode = BlendMode.clear);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter old) => old.hole != hole;
}
