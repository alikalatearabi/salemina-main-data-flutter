import 'package:flutter/material.dart';
import 'package:main_app/screens/product_page/product_page.dart';

import 'ai_explainer_sheet.dart';
import 'alternative_product.dart';
import 'product_detail_service.dart';

class AlternativeProductItem extends StatelessWidget {
  final AlternativeProduct product;
  final String? consumedBarcode;

  const AlternativeProductItem({
    super.key,
    required this.product,
    this.consumedBarcode,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imageUrl?.trim();
    final canUseUrl = _isUsableRemoteImageUrl(imageUrl);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductPage(barcode: product.barcode),
          ),
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.1846,
                height: MediaQuery.of(context).size.height * 0.0916,
                child: canUseUrl
                    ? Image.network(
                        imageUrl!,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return _fallbackImage(context);
                        },
                        errorBuilder: (_, __, ___) => _fallbackImage(context),
                      )
                    : _fallbackImage(context),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6512,
                  child: Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    textDirection: TextDirection.rtl,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (product.brand != null && product.brand!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.6512,
                    child: Text(
                      product.brand!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF657380),
                      ),
                      textDirection: TextDirection.rtl,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6512,
                  child: Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      Text(
                        product.calories,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'در هر ${product.weight}',
                        style: const TextStyle(
                          color: Color(0xFF657380),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (product.caloriePer100 != null) ...[
                  const SizedBox(height: 2),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.6512,
                    child: Text(
                      '${_formatNum(product.caloriePer100!)} کالری در 100 گرم',
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        color: Color(0xFF657380),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
                if (product.reasons.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.6512,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      textDirection: TextDirection.rtl,
                      children: product.reasons
                          .map((reason) => _buildReasonChip(reason))
                          .toList(),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6512,
                  child: Row(
                    textDirection: TextDirection.rtl,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildValueIndicator('چربی', product.fat),
                      _buildValueIndicator('اسید چرب', product.transFat),
                      _buildValueIndicator('نمک', product.salt),
                      _buildValueIndicator('قند', product.sugar),
                    ],
                  ),
                ),
                if (consumedBarcode != null && consumedBarcode!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.6512,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _buildAiButton(context),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiButton(BuildContext context) {
    return InkWell(
      onTap: () {
        AiExplainerSheet.show(
          context,
          title: 'چرا این جایگزین سالم‌تر است؟',
          future: ProductDetailService.explainAlternative(
            consumedBarcode: consumedBarcode!,
            alternativeBarcode: product.barcode,
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF018A08).withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF018A08).withOpacity(0.24)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 14, color: Color(0xFF018A08)),
            SizedBox(width: 5),
            Text(
              'توضیح هوشمند',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF015B05),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatNum(double value) {
    return value % 1 == 0
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
  }

  Widget _buildReasonChip(String reason) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7EE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFB9E2C6)),
      ),
      child: Text(
        reason,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF015B05),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _fallbackImage(BuildContext context) {
    return Container(
      color: const Color(0xFFEAF7EE),
      alignment: Alignment.center,
      child: const Icon(
        Icons.local_grocery_store_rounded,
        color: Color(0xFF53A86E),
      ),
    );
  }

  Widget _buildValueIndicator(String title, AlternativeNutrientInfo nutrient) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF657380),
          ),
        ),
        const SizedBox(height: 2),
        Row(
          textDirection: TextDirection.rtl,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 8, color: nutrient.color),
            const SizedBox(width: 2),
            Text(
              nutrient.formattedValue,
              style: TextStyle(
                fontSize: 11,
                color: nutrient.color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  bool _isUsableRemoteImageUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    if (!(uri.scheme == 'http' || uri.scheme == 'https')) return false;
    final host = uri.host.toLowerCase();
    if (host.isEmpty || host == 'localhost' || host == '127.0.0.1') {
      return false;
    }
    if (host.startsWith('10.') ||
        host.startsWith('192.168.') ||
        host.startsWith('172.16.') ||
        host.startsWith('172.17.') ||
        host.startsWith('172.18.') ||
        host.startsWith('172.19.') ||
        host.startsWith('172.20.') ||
        host.startsWith('172.21.') ||
        host.startsWith('172.22.') ||
        host.startsWith('172.23.') ||
        host.startsWith('172.24.') ||
        host.startsWith('172.25.') ||
        host.startsWith('172.26.') ||
        host.startsWith('172.27.') ||
        host.startsWith('172.28.') ||
        host.startsWith('172.29.') ||
        host.startsWith('172.30.') ||
        host.startsWith('172.31.')) {
      return false;
    }
    return true;
  }
}
