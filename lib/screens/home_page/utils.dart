import 'package:flutter/material.dart';
import 'package:main_app/screens/product_page/product_barcode_scan_flow.dart';
import 'package:main_app/screens/search_page/search_page.dart';

// Utility function to convert English digits to Persian digits
String toPersianNumber(String number) {
  const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '.'];
  const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹', '٫'];
  
  for (int i = 0; i < english.length; i++) {
    number = number.replaceAll(english[i], persian[i]);
  }
  return number;
}

Widget buildInfoBox(BuildContext context, String text, Widget icon) {
  return Container(
    width: MediaQuery.of(context).size.width * 0.42,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(height: 10),
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFF018A08),
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

String formatGrams(num value) {
  final rounded = (value * 10).round() / 10;
  if (rounded == rounded.roundToDouble()) {
    return toPersianNumber(rounded.toInt().toString());
  }
  return toPersianNumber(rounded.toStringAsFixed(1));
}

Widget buildHealthFactor(BuildContext context, String name, num consumed, num total) {
  final safeTotal = total <= 0 ? 1 : total;
  final ratio = consumed / safeTotal;
  final int percentage = (ratio * 100).round();
  final bool isOverLimit = percentage > 100;

  return Directionality(
    textDirection: TextDirection.rtl,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 3),
        Container(
          width: MediaQuery.of(context).size.width * 0.18846153846153846153846153846154,
          height: 8,
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(color: Colors.white, width: 1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: isOverLimit ? 1 : ratio.clamp(0, 1).toDouble(),
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(
                isOverLimit ? Colors.red : Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              '${formatGrams(consumed)} گرم',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '(${toPersianNumber(percentage.toString())}%)',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isOverLimit ? Colors.red : Colors.white,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget buildProductOptionsModal(BuildContext context) {
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          tooltip: 'بستن',
          icon: const Icon(
            Icons.close,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(height: 12),
        buildModalButton(
          context,
          'اسکن محصول',
          Icons.qr_code_scanner,
          () async {
            await scanProductBarcodeAndOpenDetails(
              context,
              popOverlayRoute: true,
            );
          },
        ),
        const SizedBox(height: 16),
        buildModalButton(
          context,
          'جست و جوی محصول',
          Icons.search,
          () {
            final navigator = Navigator.of(context);
            navigator.pop();
            navigator.push(
              MaterialPageRoute(
                builder: (context) => const SearchPage(),
              ),
            );
          },
        ),
      ],
    ),
  );
}

Widget buildModalButton(
    BuildContext context, String text, IconData icon, VoidCallback onPressed) {
  return SizedBox(
    width: MediaQuery.of(context).size.width * 0.7,
    child: ElevatedButton(
      onPressed: onPressed,
      child: Align(
        alignment: Alignment.centerRight,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0x14018A08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF018A08),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                text,
                style: const TextStyle(
                  color: Color(0xFF018A08),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        side: const BorderSide(
          color: Color(0xFF018A08),
          width: 3,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(
          vertical: 20,
          horizontal: 16,
        ),
      ),
    ),
  );
}
