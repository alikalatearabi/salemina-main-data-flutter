// lib/widgets/product_card_widgets.dart
import 'package:flutter/material.dart';

Widget buildEditIcon({double size = 20, VoidCallback? onTap}) {
  final icon = Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: const Color(0xFFE6F4EA).withOpacity(0.7),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Icon(Icons.edit_outlined, color: Colors.green[700], size: size),
  );

  if (onTap == null) return icon;
  return GestureDetector(onTap: onTap, child: icon);
}

Widget buildFullProductCard(
  Map<String, dynamic>? productData,
  BuildContext context, {
  VoidCallback? onEditTap,
}) {
  if (productData == null) {
    return SizedBox(width: MediaQuery.of(context).size.width / 2 - 20);
  }

  final imageUrl = productData['imageUrl'] as String?;

  return Container(
    width: MediaQuery.of(context).size.width / 2 - 20,
    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          textDirection: TextDirection.rtl,
          children: [
            buildEditIcon(onTap: onEditTap),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: _buildProductImage(imageUrl),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          productData['name'] ?? '',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          textAlign: TextAlign.right,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          productData['brand'] ?? '',
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          textAlign: TextAlign.right,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

Widget _buildProductImage(String? imageUrl) {
  if (imageUrl != null && imageUrl.isNotEmpty) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      height: 80,
      errorBuilder: (context, exception, stackTrace) {
        return _placeholderImage();
      },
    );
  }
  return _placeholderImage();
}

Widget _placeholderImage() {
  return Container(
    height: 80,
    color: Colors.grey[300],
    child: Icon(Icons.broken_image, color: Colors.grey[600]),
  );
}

Widget buildAddProductFullCardButton({
  required BuildContext context,
  required VoidCallback onTap,
  required double height,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: MediaQuery.of(context).size.width / 2 - 20,
      height: height,
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[200]!, width: 1),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.add, color: Colors.green[700], size: 30),
          const SizedBox(height: 8),
          Text(
            'افزودن محصول',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.green[700], fontSize: 13),
          ),
        ],
      ),
    ),
  );
}

Widget buildStickyProductSummary(
  Map<String, dynamic> productData, {
  VoidCallback? onEditTap,
}) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        textDirection: TextDirection.rtl,
        children: [
          buildEditIcon(size: 18, onTap: onEditTap),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  productData['name'] ?? '',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  productData['brand'] ?? '',
                  style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
