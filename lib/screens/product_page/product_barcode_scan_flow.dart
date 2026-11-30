import 'package:flutter/material.dart';

import 'package:main_app/screens/home_page/barcode_scanner_screen.dart';
import 'package:main_app/screens/product_page/product_detail_service.dart';
import 'package:main_app/screens/product_page/product_page.dart';
import 'package:main_app/screens/product_page/widgets/product_not_found_bottom_sheet.dart';
import 'package:main_app/screens/profile_page/scanned_products_service.dart';

/// Opens [BarcodeScannerScreen], validates the code with the backend, then
/// navigates to [ProductPage], or shows session / not-found UI.
///
/// [onLoadingChanged] is optional (e.g. search page shows a spinner while
/// validating). [popOverlayRoute] pops one route first (e.g. modal sheet) before
/// opening product details.
Future<void> scanProductBarcodeAndOpenDetails(
  BuildContext context, {
  void Function(bool isLoading)? onLoadingChanged,
  bool popOverlayRoute = false,
}) async {
  final navigator = Navigator.of(context);

  final scannedCode = await navigator.push<String>(
    MaterialPageRoute(
      builder: (context) => const BarcodeScannerScreen(),
    ),
  );

  if (!navigator.mounted) return;
  if (scannedCode == null || scannedCode.trim().isEmpty) return;

  final barcode = scannedCode.trim();

  onLoadingChanged?.call(true);
  try {
    final product = await ProductDetailService.fetchByBarcode(barcode);
    if (!navigator.mounted) return;
    onLoadingChanged?.call(false);
    if (product.id > 0) {
      ScannedProductsService.recordProductView(
        productId: product.id,
        source: 'scan',
      );
    }
    if (popOverlayRoute) {
      navigator.pop();
    }
    if (!navigator.mounted) return;
    await navigator.push(
      MaterialPageRoute(
        builder: (context) => ProductPage(barcode: barcode),
      ),
    );
  } catch (e) {
    if (!navigator.mounted) return;
    onLoadingChanged?.call(false);
    if (e is ProductNotFoundException) {
      await showProductNotFoundAddSheet(
        navigator.context,
        barcode: e.barcode,
      );
      return;
    }
    final message = e.toString();
    final isSession = message.contains('401 Unauthorized') ||
        message.contains('Session expired');
    ScaffoldMessenger.of(navigator.context).showSnackBar(
      SnackBar(
        content: Text(
          isSession
              ? 'جلسه شما منقضی شده؛ لطفاً دوباره وارد شوید.'
              : 'خطا در بررسی بارکد. دوباره تلاش کنید.',
        ),
      ),
    );
  }
}
