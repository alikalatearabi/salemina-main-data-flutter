import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:main_app/screens/product_page/rate_and_review_modal.dart';
import '../../widgets/one_attribute_list.dart';
import '../../widgets/one_attribute_list_item.dart';
import '../comparison_page/comparison_page.dart';
import 'custom_indicator_bottom_sheet.dart';
import 'product_detail_service.dart';
import 'radial_chart_widget.dart';

String toPersianNumber(String number) {
  const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '.'];
  const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹', '٫'];
  for (int i = 0; i < english.length; i++) {
    number = number.replaceAll(english[i], persian[i]);
  }
  return number;
}

class ProductHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double productRate;
  final int rateCount;
  final String productBrand;
  final String productName;
  final String productCluster;
  final String? pictureNew;
  final String? pictureOld;
  final String? barcode;
  final ProductHeaderNumbersDto? headerNumbers;
  final String physicalType;
  final void Function(double newAverage, int newCount)? onReviewSubmitted;

  ProductHeaderDelegate({
    required this.productBrand,
    required this.productName,
    required this.productCluster,
    required this.productRate,
    required this.rateCount,
    this.pictureNew,
    this.pictureOld,
    this.barcode,
    this.headerNumbers,
    this.physicalType = 'solid',
    this.onReviewSubmitted,
  });

  final ValueNotifier<bool> _allQuestionsRatedNotifier = ValueNotifier(false);
  final GlobalKey<RateAndReviewModalState> _rateAndReviewModalKey = GlobalKey<RateAndReviewModalState>();
  final ValueNotifier<double?> _userAverageRatingNotifier = ValueNotifier(null);
  final ValueNotifier<bool> _isSubmitting = ValueNotifier(false);

  List<OneAttributeList> _reviewProductItems() {
    final newUrl = pictureNew?.trim();
    final oldUrl = pictureOld?.trim();
    final imageUrl = _isUsableRemoteImageUrl(newUrl)
        ? newUrl
        : (_isUsableRemoteImageUrl(oldUrl) ? oldUrl : null);

    final calorie = headerNumbers?.calorie;
    final calorieText = calorie == null
        ? '—'
        : toPersianNumber(
            calorie % 1 == 0
                ? calorie.toInt().toString()
                : calorie.toStringAsFixed(calorie < 10 ? 1 : 0),
          );
    final unitLabel = physicalType == 'liquid' ? 'میلی‌لیتر' : 'گرم';

    return [
      OneAttributeList(
        barcode: barcode,
        imagePath: 'assets/milk.png',
        imageUrl: imageUrl,
        name: productName,
        indicator: 'کالری',
        value: calorieText,
        weight: '${toPersianNumber('100')} $unitLabel',
      ),
    ];
  }

  Color _getRatingColor(double rate) {
    if (rate < 2) return const Color(0xFFF2506E);
    if (rate < 3) return const Color(0xFFF5AE32);
    if (rate <= 4) return const Color(0xFF464E59);
    return const Color(0xFF018A08);
  }

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final double progress = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          if (progress > 0.95)
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildCollapsedLayout(context, screenWidth),
          Positioned(
            top: -shrinkOffset,
            left: 0,
            right: 0,
            height: maxExtent,
            child: Container(
              color: Colors.white,
              child: _buildExpandedLayout(context),
            ),
          ),
        ],
      ),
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

  Widget _buildExpandedLayout(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.0615),
      child: Column(
        children: [
          Expanded(flex: 2, child: _buildTopRow(context)),
          Expanded(flex: 3, child: _buildMiddleRow(context)),
          Expanded(flex: 3, child: _buildBottomRow()),
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Text(
              'دایره‌ها: مقدار در هر ۱۰۰ گرم یا میلی‌لیتر',
              textDirection: TextDirection.rtl,
              style: TextStyle(fontSize: 10, color: Color(0xFF657381)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollapsedLayout(BuildContext context, double screenWidth) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.0615),
      child: Row(
        textDirection: TextDirection.rtl,
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            child: SvgPicture.asset('assets/icons/arrow-right.svg', width: 20, height: 20),
          ),
          const SizedBox(width: 8),
          _buildProductImage(40, 40),
          const Spacer(),
          Expanded(
            flex: 8,
            child: Column(
              textDirection: TextDirection.ltr,
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  productName,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  "$productCluster  ·  $productBrand",
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(color: Color(0xFF018A08), fontSize: 12),
                ),
              ],
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: () {
              showModalBottomSheet(
                context: context,
                builder: (_) => const CustomIndicatorBottomSheet(
                  title: 'راهنمای شاخص‌های سلامتی',
                  description:
                      'در صفحه محصول، شاخص‌های تغذیه‌ای (کالری، قند، چربی، نمک و اسید چرب ترانس) بر اساس استاندارد سازمان غذا و دارو (IFDA) ارزیابی می‌شوند.\n\n'
                      'برای دیدن توضیحات هر شاخص، روی آیکون ℹ کنار آن بزنید.',
                  minValue: 0,
                  maxValue: 100,
                  initialValue: 50,
                ),
              );
            },
            child: SvgPicture.asset('assets/icons/info-circle.svg', width: 18, height: 18),
          ),
          const SizedBox(width: 16),
          InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ComparisonScreen(
                  initialBarcode1: barcode,
                ),
              ),
            ),
            child: SvgPicture.asset('assets/icons/compare2.svg', width: 18, height: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildTopRow(BuildContext context) {
    return Row(
      textDirection: TextDirection.ltr,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildActionButton(context, 'مقایسه', 'assets/icons/compare2.svg', () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ComparisonScreen(
                initialBarcode1: barcode,
              ),
            ),
          );
        }),
        const SizedBox(width: 24),
        _buildActionButton(context, 'راهنما', 'assets/icons/info-circle.svg', () {
          showModalBottomSheet(
            context: context,
            builder: (_) => const CustomIndicatorBottomSheet(
              title: 'راهنمای شاخص‌های سلامتی',
              description:
                  'در صفحه محصول، شاخص‌های تغذیه‌ای (کالری، قند، چربی، نمک و اسید چرب ترانس) بر اساس استاندارد سازمان غذا و دارو (IFDA) ارزیابی می‌شوند.\n\n'
                  'برای دیدن توضیحات هر شاخص، روی آیکون ℹ کنار آن بزنید.',
              minValue: 0,
              maxValue: 100,
              initialValue: 50,
            ),
          );
        }),
        const Spacer(),
        InkWell(
          onTap: () => Navigator.pop(context),
          child: SvgPicture.asset('assets/icons/arrow-right.svg', width: 20, height: 20),
        ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context, String label, String iconPath, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF018A08), fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(width: 8),
          SvgPicture.asset(iconPath, width: 18, height: 18),
        ],
      ),
    );
  }

  Widget _buildMiddleRow(BuildContext context) {
    return Row(
      textDirection: TextDirection.ltr,
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                productName,
                textDirection: TextDirection.rtl,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, height: 1.3, color: Colors.black),
              ),
              Text(
                "$productCluster · $productBrand",
                textDirection: TextDirection.rtl,
                style: const TextStyle(color: Color(0xFF018A08), fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _buildRatingDisplay(context),
                  const SizedBox(width: 8),
                  _buildUserRatingButton(context),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        _buildProductImage(
          MediaQuery.of(context).size.width * 0.2,
          MediaQuery.of(context).size.width * 0.2,
        ),
      ],
    );
  }

  Widget _buildProductImage(double width, double height) {
    final newUrl = pictureNew?.trim();
    final oldUrl = pictureOld?.trim();
    final hasNew = _isUsableRemoteImageUrl(newUrl);
    final hasOld = _isUsableRemoteImageUrl(oldUrl);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: width,
        height: height,
        color: const Color(0xFFF2F4F7),
        child: hasNew
            ? Image.network(
                newUrl!,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return _buildMissingImagePlaceholder(width, height);
                },
                errorBuilder: (_, __, ___) {
                  if (hasOld) {
                    return Image.network(
                      oldUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return _buildMissingImagePlaceholder(width, height);
                      },
                      errorBuilder: (_, __, ___) =>
                          _buildMissingImagePlaceholder(width, height),
                    );
                  }
                  return _buildMissingImagePlaceholder(width, height);
                },
              )
            : hasOld
                ? Image.network(
                    oldUrl!,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return _buildMissingImagePlaceholder(width, height);
                    },
                    errorBuilder: (_, __, ___) =>
                        _buildMissingImagePlaceholder(width, height),
                  )
                : _buildMissingImagePlaceholder(width, height),
      ),
    );
  }

  Widget _buildMissingImagePlaceholder(double width, double height) {
    final iconSize = (width < height ? width : height) * 0.52;
    final badgeSize = iconSize * 0.42;

    return Container(
      color: const Color(0xFFEAF7EE),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.local_grocery_store_rounded,
            color: const Color(0xFF53A86E),
            size: iconSize,
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Icon(
              Icons.hide_image_rounded,
              color: const Color(0xCC36543F),
              size: badgeSize,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingDisplay(BuildContext context) {
    if (productRate <= 0 || rateCount <= 0) {
      return Row(
        textDirection: TextDirection.rtl,
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/icons/star.svg',
            width: 16,
            height: 16,
            colorFilter: const ColorFilter.mode(
                Color(0xFFB0BEC5), BlendMode.srcIn),
          ),
          const SizedBox(width: 4),
          const Text(
            'بدون امتیاز',
            style: TextStyle(color: Color(0xFF9AA3AE), fontSize: 13),
          ),
        ],
      );
    }
    final color = _getRatingColor(productRate);
    return Row(
      textDirection: TextDirection.rtl,
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          'assets/icons/star.svg',
          width: 16,
          height: 16,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        ),
        const SizedBox(width: 4),
        Text(toPersianNumber(productRate.toStringAsFixed(1)), style: TextStyle(color: color, fontSize: 14)),
        const SizedBox(width: 4),
        Text(
          "(${toPersianNumber(rateCount.toString())} نفر)",
          style: const TextStyle(color: Color(0xFF657380), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildUserRatingButton(BuildContext context) {
    return ValueListenableBuilder<double?>(
      valueListenable: _userAverageRatingNotifier,
      builder: (context, userAverageRating, child) {
        if (userAverageRating != null) {
          return ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEEEFF1),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: Text(
              "امتیاز شما: ${toPersianNumber(userAverageRating.toStringAsFixed(1))}",
              style: const TextStyle(color: CupertinoColors.black, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          );
        }
        return ElevatedButton(
          onPressed: () => _showRatingModal(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF018A08).withOpacity(0.16),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          child: Row(
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "ثبت امتیاز",
                style: TextStyle(color: Color(0xFF015B05), fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 4),
              SvgPicture.asset('assets/icons/star_linear.svg', width: 16, height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomRow() {
    final isLiquid = physicalType == 'liquid';
    final saltMax = isLiquid ? 0.75 : 1.5;
    final sugarMax = isLiquid ? 11.25 : 22.5;
    final transMax = 2.0;
    final fatMax = isLiquid ? 8.75 : 17.5;
    const calorieMax = 500.0;

    final numbers = headerNumbers;
    final salt = numbers?.salt;
    final sugar = numbers?.sugar;
    final transFat = numbers?.transFat;
    final totalFat = numbers?.totalFat;
    final calorie = numbers?.calorie;

    return Row(
      textDirection: TextDirection.ltr,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        RadialChartWidget(
          label: 'نمک',
          centerText: _formatHeaderAmount(salt, unit: ' گ'),
          fillPercent: _fillPercent(salt, saltMax),
          color: const Color(0xFF4BB4D8),
        ),
        RadialChartWidget(
          label: 'قند',
          centerText: _formatHeaderAmount(sugar, unit: ' گ'),
          fillPercent: _fillPercent(sugar, sugarMax),
          color: const Color(0xFFF2506E),
        ),
        RadialChartWidget(
          label: 'اسید چرب',
          centerText: _formatHeaderAmount(transFat, unit: ' گ'),
          fillPercent: _fillPercent(transFat, transMax),
          color: const Color(0xFF8348F9),
        ),
        RadialChartWidget(
          label: 'چربی',
          centerText: _formatHeaderAmount(totalFat, unit: ' گ'),
          fillPercent: _fillPercent(totalFat, fatMax),
          color: const Color(0xFFF5AE32),
        ),
        RadialChartWidget(
          label: 'کالری',
          centerText: _formatHeaderAmount(calorie),
          fillPercent: _fillPercent(calorie, calorieMax),
          color: Colors.black,
        ),
      ],
    );
  }

  String _formatHeaderAmount(double? value, {String? unit}) {
    if (value == null) return '—';
    final text = value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(value < 10 ? 1 : 0);
    final localized = toPersianNumber(text);
    if (unit == null) return localized;
    return '$localized$unit';
  }

  double _fillPercent(double? value, double max) {
    if (value == null || max <= 0) return 0;
    return (value / max) * 100;
  }

  void _showRatingModal(BuildContext context) {
    _allQuestionsRatedNotifier.value = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: MediaQuery.of(ctx).viewInsets,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.9),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12, left: 24, right: 24, top: 10),
                    child: Column(
                      children: [
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          height: 5,
                          width: 50,
                          decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                        ),
                        Row(
                          textDirection: TextDirection.ltr,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(CupertinoIcons.multiply, size: 20),
                            ),
                            const Text('ثبت امتیاز', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                            const SizedBox(width: 40),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          Builder(
                            builder: (context) {
                              final reviewProduct = _reviewProductItems();
                              return ListView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: reviewProduct.length,
                                itemBuilder: (context, index) =>
                                    OneAttributeListItem(
                                  product: reviewProduct[index],
                                  enableTap: false,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'در صورت استفاده از این محصول، امتیاز خود را به موارد زیر بین ۱ (بد) تا ۵ (عالی) مشخص کنید.',
                            textDirection: TextDirection.rtl,
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 24),
                          RateAndReviewModal(
                            key: _rateAndReviewModalKey,
                            onAllRatedChanged: (allRated) => _allQuestionsRatedNotifier.value = allRated,
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildModalSubmitButton(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModalSubmitButton(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: ValueListenableBuilder<bool>(
        valueListenable: _allQuestionsRatedNotifier,
        builder: (context, allRated, child) {
          return ValueListenableBuilder<bool>(
            valueListenable: _isSubmitting,
            builder: (context, submitting, child) {
              return ElevatedButton(
                onPressed: submitting
                    ? null
                    : () async {
                        if (!allRated) {
                          _rateAndReviewModalKey.currentState
                              ?.highlightUnratedQuestions();
                          _showErrorSnackBar(
                              context, 'لطفا امتیاز به تمام موارد را مشخص کنید.');
                          return;
                        }
                        final submission = _rateAndReviewModalKey.currentState
                            ?.getSubmission();
                        if (submission == null || barcode == null) {
                          _showErrorSnackBar(
                              context, 'خطا در دریافت اطلاعات امتیاز.');
                          return;
                        }
                        _isSubmitting.value = true;
                        try {
                          final summary =
                              await ProductDetailService.submitReview(
                            barcode: barcode!,
                            packaging: submission.packaging,
                            valueForPrice: submission.valueForPrice,
                            taste: submission.taste,
                            printQuality: submission.printQuality,
                            comment: submission.comment,
                          );
                          final userAvg =
                              (submission.packaging +
                                      submission.valueForPrice +
                                      submission.taste +
                                      submission.printQuality) /
                              4.0;
                          _userAverageRatingNotifier.value = userAvg;
                          onReviewSubmitted
                              ?.call(summary.averageRating, summary.reviewCount);
                          Navigator.of(context).pop();
                          _showSuccessSnackBar(
                              context, 'امتیاز شما با موفقیت ثبت شد.');
                        } catch (e) {
                          _showErrorSnackBar(context,
                              'خطا در ثبت امتیاز. لطفاً دوباره تلاش کنید.');
                        } finally {
                          _isSubmitting.value = false;
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: allRated
                      ? const Color(0xFF018A08)
                      : const Color(0xFF018A08).withOpacity(0.7),
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: submitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('تایید و ثبت امتیاز',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
              );
            },
          );
        },
      ),
    );
  }

  void _showSuccessSnackBar(BuildContext context, String message) {
    _showCustomSnackBar(context, message, SvgPicture.asset('assets/icons/ic_check.svg', width: 24, height: 24));
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    _showCustomSnackBar(context, message, const Icon(Icons.error_outline, color: Colors.white));
  }

  void _showCustomSnackBar(BuildContext context, String message, Widget icon) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
        content: Row(
          textDirection: TextDirection.ltr,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => messenger.hideCurrentSnackBar(),
              icon: const Icon(Icons.close, size: 20, color: Color(0xFF647482)),
            ),
            Expanded(
              child: Text(message, textDirection: TextDirection.rtl, textAlign: TextAlign.center),
            ),
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(color: const Color(0xFF284740), borderRadius: BorderRadius.circular(8)),
              child: Center(child: icon),
            ),
          ],
        ),
      ),
    );
  }

  @override
  double get maxExtent => MediaQueryData.fromWindow(WidgetsBinding.instance.window).size.height * 0.36;

  @override
  double get minExtent => MediaQueryData.fromWindow(WidgetsBinding.instance.window).size.height * 0.081;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => true;
}