import 'package:flutter/material.dart';

/// A reusable bottom sheet that runs a one-shot AI generation (via [future])
/// and shows a loading spinner, then the resulting text with a disclaimer.
///
/// Used by the alternative-product and health-warning explainers.
class AiExplainerSheet extends StatefulWidget {
  final String title;
  final Future<String> future;

  const AiExplainerSheet({
    super.key,
    required this.title,
    required this.future,
  });

  /// Convenience: opens the sheet modally.
  static Future<void> show(
    BuildContext context, {
    required String title,
    required Future<String> future,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AiExplainerSheet(title: title, future: future),
    );
  }

  @override
  State<AiExplainerSheet> createState() => _AiExplainerSheetState();
}

class _AiExplainerSheetState extends State<AiExplainerSheet> {
  late Future<String> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.future;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Center(
              child: Container(
                height: 5,
                width: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3E6EA),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF018A08).withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.auto_awesome,
                      color: Color(0xFF018A08), size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF232A34),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF657381)),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 20, color: Color(0xFFE8EBEF)),
            Expanded(
              child: FutureBuilder<String>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          CircularProgressIndicator(
                            color: Color(0xFF018A08),
                          ),
                          SizedBox(height: 14),
                          Text(
                            'در حال تهیه پاسخ هوشمند...',
                            style: TextStyle(
                                fontSize: 13, color: Color(0xFF657381)),
                          ),
                        ],
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.error_outline,
                              size: 40, color: Colors.red.shade300),
                          const SizedBox(height: 10),
                          const Text(
                            'متاسفم، الان نمی‌تونم پاسخ بدم. کمی بعد دوباره تلاش کنید.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13, color: Color(0xFF657381)),
                          ),
                        ],
                      ),
                    );
                  }
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          snapshot.data ?? '',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.8,
                            color: Color(0xFF232A34),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'این توضیح هوشمند است و جایگزین نظر پزشک یا متخصص تغذیه نیست.',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF9AA6B2),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: bottomInset),
          ],
        ),
      ),
    );
  }
}
