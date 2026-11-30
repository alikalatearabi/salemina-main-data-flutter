import 'package:flutter/material.dart';
import 'package:main_app/screens/product_page/product_detail_service.dart';

/// Bottom sheet that shows consulting advice for a product's child cluster.
/// The advice text is fetched from `GET /products/clusters/advice/:childCluster`.
class ClusterConsultSheet extends StatefulWidget {
  final String childCluster;

  const ClusterConsultSheet({super.key, required this.childCluster});

  /// Opens the sheet as a modal bottom sheet.
  static Future<void> show(BuildContext context, String childCluster) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ClusterConsultSheet(childCluster: childCluster),
    );
  }

  @override
  State<ClusterConsultSheet> createState() => _ClusterConsultSheetState();
}

class _ClusterConsultSheetState extends State<ClusterConsultSheet> {
  bool _loading = true;
  bool _notAvailable = false;
  String? _advice;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAdvice();
  }

  Future<void> _loadAdvice() async {
    try {
      final advice =
          await ProductDetailService.fetchClusterAdvice(widget.childCluster);
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (advice == null) {
          _notAvailable = true;
        } else {
          _advice = advice;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Container(
      constraints: BoxConstraints(
        maxHeight: screenHeight * 0.8,
        minHeight: screenHeight * 0.3,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.elliptical(600, 50),
        ),
      ),
      child: Column(
        textDirection: TextDirection.rtl,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            height: 5,
            width: 50,
            decoration: const BoxDecoration(
              color: Color(0xFFE3E6EA),
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              textDirection: TextDirection.rtl,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'مشاوره خرید: ${widget.childCluster}',
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF232A34),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.close, color: Color(0xFF657381)),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE3E6EA)),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: _buildBody(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF018A08).withOpacity(0.16),
                  elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'متوجه شدم',
                  style: TextStyle(
                    color: Color(0xFF015B05),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: CircularProgressIndicator(color: Color(0xFF018A08)),
        ),
      );
    }
    if (_notAvailable) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Text(
            'مشاوره‌ای برای این خوشه موجود نیست.',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF657381), fontSize: 14),
          ),
        ),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            'خطا در دریافت اطلاعات. لطفاً دوباره تلاش کنید.',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFD24661), fontSize: 14),
          ),
        ),
      );
    }
    return SingleChildScrollView(
      child: Text(
        _advice ?? '',
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        style: const TextStyle(
          fontSize: 14,
          height: 1.6,
          color: Color(0xFF232A34),
        ),
      ),
    );
  }
}
