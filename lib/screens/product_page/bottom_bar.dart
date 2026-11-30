
import 'package:flutter/material.dart';

import 'adding_meal.dart';
import 'ai_chat_sheet.dart';
import 'coming_soon_popup.dart';

class ProductBottomBar extends StatelessWidget {
  final int? productId;
  final String? barcode;
  final String productName;

  const ProductBottomBar({
    super.key,
    required this.productId,
    this.barcode,
    this.productName = 'محصول',
  });

  void _openAiConsult(BuildContext context) {
    final code = barcode;
    if (code == null || code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'اطلاعات محصول هنوز بارگذاری نشده است.',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
          ),
        ),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AiChatSheet.forProduct(
        barcode: code,
        productName: productName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.12213740458015267175572519083969,
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Colors.grey, width: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 3,
            blurRadius: 10,
            offset: const Offset(3, 0),
          ),
        ],
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: <Widget>[
          // Consult (AI) — opens the AI consult sheet (#20)
          Expanded(
            child: OutlinedButton(
              onPressed: () => _openAiConsult(context),
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFF5F6F8),
                foregroundColor: const Color(0xFF018A08),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                side: const BorderSide(color: Color(0xFFD6DBE1)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.support_agent, size: 18, color: Color(0xFF018A08)),
                  SizedBox(width: 6),
                  Text(
                    'مشاوره',
                    style: TextStyle(
                      color: Color(0xFF018A08),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          // Buy — coming soon popup (#19)
          Expanded(
            child: OutlinedButton(
              onPressed: () => ComingSoonPopup.show(
                context,
                title: 'خرید محصول',
                message:
                    'امکان خرید مستقیم محصول به‌زودی در سالمینا فراهم خواهد شد.',
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFF5F6F8),
                foregroundColor: const Color(0xFF018A08),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                side: const BorderSide(color: Color(0xFFD6DBE1)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined,
                      size: 18, color: Color(0xFF018A08)),
                  SizedBox(width: 6),
                  Text(
                    'خرید',
                    style: TextStyle(
                      color: Color(0xFF018A08),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          // Add to meal — primary CTA
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: productId == null || productId! <= 0
                  ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'اطلاعات محصول هنوز بارگذاری نشده است.',
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                  : () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => AddingMeal(productId: productId),
                      );
                    },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: const Color(0xFF018A08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              child: const Text(
                'افزودن به لیست مصرف',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
