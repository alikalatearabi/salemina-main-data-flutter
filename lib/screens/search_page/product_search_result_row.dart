import 'package:flutter/material.dart';

class ProductSearchResultRow extends StatelessWidget {
  final String productName;
  final String brandName;
  final String? clusterLabel;
  final String? pictureNewUrl;
  final String? pictureOldUrl;
  final VoidCallback? onTap;

  const ProductSearchResultRow({
    super.key,
    required this.productName,
    required this.brandName,
    this.clusterLabel,
    this.pictureNewUrl,
    this.pictureOldUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: const Color(0xFFF2F4F7),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: _buildProductImage(
                    pictureNewUrl: pictureNewUrl,
                    pictureOldUrl: pictureOldUrl,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    Text(
                      brandName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    if (clusterLabel != null && clusterLabel!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF7EE),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            clusterLabel!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF018A08),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage({
    String? pictureNewUrl,
    String? pictureOldUrl,
  }) {
    final newUrl = pictureNewUrl?.trim();
    final oldUrl = pictureOldUrl?.trim();
    final hasNew = newUrl != null && newUrl.isNotEmpty;
    final hasOld = oldUrl != null && oldUrl.isNotEmpty;

    if (hasNew) {
      return Image.network(
        newUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildMissingImagePlaceholder();
        },
        errorBuilder: (_, __, ___) {
          if (hasOld) {
            return Image.network(
              oldUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildMissingImagePlaceholder(),
            );
          }
          return _buildMissingImagePlaceholder();
        },
      );
    }

    if (hasOld) {
      return Image.network(
        oldUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildMissingImagePlaceholder(),
      );
    }

    return _buildMissingImagePlaceholder();
  }

  Widget _buildMissingImagePlaceholder() {
    return Container(
      color: const Color(0xFFEAF7EE),
      alignment: Alignment.center,
      child: const Icon(
        Icons.local_grocery_store_rounded,
        color: Color(0xFF53A86E),
        size: 22,
      ),
    );
  }
}
