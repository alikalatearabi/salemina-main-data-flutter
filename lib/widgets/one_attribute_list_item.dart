import 'package:flutter/material.dart';
import 'package:main_app/screens/product_page/product_page.dart';
import 'package:main_app/widgets/one_attribute_list.dart';

class OneAttributeListItem extends StatelessWidget {
  final OneAttributeList product;
  final bool enableTap;

  const OneAttributeListItem({
    super.key,
    required this.product,
    this.enableTap = true,
  });

  @override
  Widget build(BuildContext context) {
    final imageSize =
        MediaQuery.of(context).size.width * 0.12307692307692307692307692307692;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InkWell(
        onTap: !enableTap
            ? null
            : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProductPage(barcode: product.barcode),
                  ),
                ),
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: imageSize,
                height: imageSize,
                child: _buildProductImage(),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6512,
                  child: Text(
                    product.name,
                    style: const TextStyle(fontSize: 14),
                    textDirection: TextDirection.rtl,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    product.icon,
                    const SizedBox(width: 4),
                    Text(
                      product.value,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        color: product.color,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "در هر ${product.weight}",
                      style: const TextStyle(
                        color: Color(0xFF657380),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage() {
    final url = product.imageUrl?.trim();
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildPlaceholder();
        },
        errorBuilder: (_, __, ___) => Image.asset(
          product.imagePath,
          fit: BoxFit.cover,
        ),
      );
    }

    return Image.asset(
      product.imagePath,
      fit: BoxFit.cover,
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFEAF7EE),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: Color(0xFF018A08),
        size: 24,
      ),
    );
  }
}
