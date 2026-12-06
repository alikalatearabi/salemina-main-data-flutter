import 'package:main_app/utility/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:main_app/screens/product_page/alternative_product_screen.dart';
import 'package:main_app/screens/product_page/calorie_analysis_card.dart';
import 'package:main_app/screens/product_page/cluster_consult_sheet.dart';
import 'package:main_app/screens/product_page/negative_attributes_card.dart';
import 'package:main_app/screens/product_page/positive_attributes_card.dart';
import 'package:main_app/screens/product_page/bottom_bar.dart';
import 'package:main_app/screens/product_page/product_detail_service.dart';
import 'package:main_app/screens/profile_page/scanned_products_service.dart';
import 'alternative_product.dart';
import 'alternative_product_item.dart';
import 'alternatives_empty_placeholder.dart';
import 'food_info_card.dart';
import 'food_item_data.dart';
import 'product_header.dart';

class ProductPage extends StatefulWidget {
  final String? barcode;

  const ProductPage({super.key, this.barcode});

  @override
  ProductPageState createState() => ProductPageState();
}

class ProductPageState extends State<ProductPage> {
  int? _productId;
  bool _isLoading = false;
  String? _error;
  String _headerProductName = 'محصول';
  String _headerBrand = 'برند';
  String _headerCluster = 'خوشه';
  String? _headerChildCluster;
  String? _headerPictureNew;
  String? _headerPictureOld;
  ProductHeaderNumbersDto? _headerNumbers;
  String _headerPhysicalType = 'solid';
  double? _servingSize;
  bool _hasClusterAdvice = false;
  bool _alternativesLocked = false;
  double _headerAverageRating = 0;
  int _headerReviewCount = 0;

  List<AlternativeProduct> alternativeProducts = const [];
  bool _alternativesPersonalized = false;
  String? _alternativesProfileLabel;

  @override
  void initState() {
    super.initState();
    if (widget.barcode != null && widget.barcode!.isNotEmpty) {
      _loadProductDetails(widget.barcode!);
    }
  }

  double _caloriePercent({
    required double nutrientGrams,
    required double kcalPerGram,
    required double totalCalories,
  }) {
    if (totalCalories <= 0) return 0;
    final pct = (nutrientGrams * kcalPerGram / totalCalories) * 100;
    if (!pct.isFinite || pct < 0) return 0;
    return pct;
  }

  Future<void> _loadProductDetails(String barcode) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final product = await ProductDetailService.fetchByBarcode(barcode);
      List<AlternativeProduct> alternatives = const [];
      String? alternativesProfileLabel;
      var alternativesPersonalized = false;
      try {
        final result = await ProductDetailService.fetchAlternativesByBarcode(
          barcode,
          limit: 12,
        );
        alternatives = result.products;
        alternativesProfileLabel = result.rankingProfileLabel;
        alternativesPersonalized = result.personalized;
      } catch (e) {
        // Product page still loads if alternatives fail.
        _alternativesLocked = '$e'.contains('(402)');
      }
      var hasClusterAdvice = false;
      final child = product.childCluster?.trim() ?? '';
      if (child.isNotEmpty) {
        try {
          hasClusterAdvice =
              await ProductDetailService.fetchClusterAdvice(child) != null;
        } catch (_) {}
      }
      if (!mounted) return;

      if (product.id > 0) {
        ScannedProductsService.recordProductView(
          productId: product.id,
          source: 'browse',
        );
      }

      final ifda = product.ifdaTrafficLights;
      final sugarStatus = ifda != null
          ? _statusFromIfda(ifda.sugar.level)
          : _statusForSugar(product.sugar);
      final fatStatus = ifda != null
          ? _statusFromIfda(ifda.totalFat.level)
          : _statusForFat(product.fat);
      final saltStatus = ifda != null
          ? _statusFromIfda(ifda.salt.level)
          : _statusForSalt(product.salt);
      final transStatus = ifda != null
          ? _statusFromIfda(ifda.transFat.level)
          : _statusForTransFat(product.transFattyAcids);

      setState(() {
        _servingSize = product.per;
        _hasClusterAdvice = hasClusterAdvice;
        _headerProductName =
            product.productName.isEmpty ? 'محصول' : product.productName;
        _productId = product.id > 0 ? product.id : null;
        _headerBrand = product.brand?.isNotEmpty == true ? product.brand! : 'برند';
        _headerCluster =
            product.cluster?.isNotEmpty == true ? product.cluster! : 'خوشه';
        _headerChildCluster = product.childCluster;
        _headerPictureNew = product.pictureNew;
        _headerPictureOld = product.pictureOld;
        _headerNumbers = product.productHeaderNumbers ??
            ProductHeaderNumbersDto(
              sugar: product.sugar,
              totalFat: product.fat,
              salt: product.salt,
              transFat: product.transFattyAcids,
              calorie: product.calorie,
            );
        _headerPhysicalType = product.ifdaTrafficLights?.physicalType ?? 'solid';
        _headerAverageRating = product.reviewSummary?.averageRating ?? 0;
        _headerReviewCount = product.reviewSummary?.reviewCount ?? 0;

        foodInfoItems = [
          _buildFoodItem('قند', product.sugar, 'گرم', sugarStatus),
          _buildFoodItem('چربی کل', product.fat, 'گرم', fatStatus,
              iconPath: 'assets/icons/bottle_2.svg'),
          _buildFoodItem('نمک', product.salt, 'گرم', saltStatus,
              iconPath: 'assets/icons/salt.svg'),
          _buildFoodItem('اسیدهای چرب ترانس', product.transFattyAcids, 'گرم',
              transStatus,
              iconPath: 'assets/icons/olives.svg'),
        ];

        final sugarCaloriesPct = _caloriePercent(
          nutrientGrams: product.sugar,
          kcalPerGram: 4,
          totalCalories: product.calorie,
        );
        final fatCaloriesPct = _caloriePercent(
          nutrientGrams: product.fat,
          kcalPerGram: 9,
          totalCalories: product.calorie,
        );

        calorieAnalysisItems = [
          FoodItemData(
            label: 'درصد کالری از قند',
            value: double.parse(sugarCaloriesPct.toStringAsFixed(1)),
            unit: '%',
            status: '',
            statusTextColor: const Color(0xFF286C9A),
            icon: SvgPicture.asset('assets/icons/sugar.svg', width: 24, height: 24),
          ),
          FoodItemData(
            label: 'درصد کالری از چربی',
            value: double.parse(fatCaloriesPct.toStringAsFixed(1)),
            unit: '%',
            status: '',
            statusTextColor: const Color(0xFFAE701E),
            icon: SvgPicture.asset('assets/icons/bottle_2.svg', width: 24, height: 24),
          ),
        ];

        final claims = product.nutrientClaims;
        final stop = product.stopLabels;
        if (claims != null) {
          positiveItems = [];

          final energyClaim = _statusFromClaim(claims.energy);
          if (energyClaim != null) {
            positiveItems.add(
              _buildFoodItem(
                'انرژی',
                product.calorie,
                'کیلوکالری',
                energyClaim,
                iconPath: 'assets/icons/fire.svg',
              ),
            );
          }
          final fatClaim = _statusFromClaim(claims.fat);
          if (fatClaim != null) {
            positiveItems.add(
              _buildFoodItem(
                'چربی کل',
                product.fat,
                'گرم',
                fatClaim,
                iconPath: 'assets/icons/bottle_2.svg',
              ),
            );
          }
          final sugarClaim = _statusFromClaim(claims.sugar);
          if (sugarClaim != null) {
            positiveItems.add(
              _buildFoodItem(
                'قند',
                product.sugar,
                'گرم',
                sugarClaim,
                iconPath: 'assets/icons/sugar.svg',
              ),
            );
          }
          final saltClaim = _statusFromClaim(claims.salt);
          if (saltClaim != null) {
            positiveItems.add(
              _buildFoodItem(
                'نمک',
                product.salt,
                'گرم',
                saltClaim,
                iconPath: 'assets/icons/salt.svg',
              ),
            );
          }

          if (stop?.transFatFree == true) {
            positiveItems.add(
              _buildFoodItem(
                'اسیدهای چرب ترانس',
                product.transFattyAcids,
                'گرم',
                _StatusInfo('بدون چربی ترانس', const Color(0xFF25A749)),
                iconPath: 'assets/icons/olives.svg',
              ),
            );
          }
        } else if (ifda != null) {
          positiveItems = [];
          if (ifda.sugar.level == 'green') {
            positiveItems.add(
              _buildFoodItem(
                'قند',
                product.sugar,
                'گرم',
                _StatusInfo('شاخص قند: اندک', const Color(0xFF25A749)),
              ),
            );
          }
          if (ifda.totalFat.level == 'green') {
            positiveItems.add(
              _buildFoodItem(
                'چربی کل',
                product.fat,
                'گرم',
                _StatusInfo('شاخص چربی: اندک', const Color(0xFF25A749)),
                iconPath: 'assets/icons/bottle_2.svg',
              ),
            );
          }
          if (ifda.salt.level == 'green') {
            positiveItems.add(
              _buildFoodItem(
                'نمک',
                product.salt,
                'گرم',
                _StatusInfo('شاخص نمک: اندک', const Color(0xFF25A749)),
                iconPath: 'assets/icons/salt.svg',
              ),
            );
          }
          if (ifda.transFat.level == 'green') {
            positiveItems.add(
              _buildFoodItem(
                'اسیدهای چرب ترانس',
                product.transFattyAcids,
                'گرم',
                _StatusInfo('شاخص ترانس: اندک', const Color(0xFF25A749)),
                iconPath: 'assets/icons/olives.svg',
              ),
            );
          }

          negativeItems = [];
          if (ifda.sugar.level == 'red') {
            negativeItems.add(
              _buildFoodItem(
                'قند',
                product.sugar,
                'گرم',
                _StatusInfo('شاخص قند: زیاد', const Color(0xFFD44661)),
              ),
            );
          }
          if (ifda.totalFat.level == 'red') {
            negativeItems.add(
              _buildFoodItem(
                'چربی کل',
                product.fat,
                'گرم',
                _StatusInfo('شاخص چربی: زیاد', const Color(0xFFD44661)),
                iconPath: 'assets/icons/bottle_2.svg',
              ),
            );
          }
          if (ifda.salt.level == 'red') {
            negativeItems.add(
              _buildFoodItem(
                'نمک',
                product.salt,
                'گرم',
                _StatusInfo('شاخص نمک: زیاد', const Color(0xFFD44661)),
                iconPath: 'assets/icons/salt.svg',
              ),
            );
          }
          if (ifda.transFat.level == 'red') {
            negativeItems.add(
              _buildFoodItem(
                'اسیدهای چرب ترانس',
                product.transFattyAcids,
                'گرم',
                _StatusInfo('شاخص ترانس: زیاد', const Color(0xFFD44661)),
                iconPath: 'assets/icons/olives.svg',
              ),
            );
          }
        } else {
          positiveItems = [
            if (transStatus.label == 'سالم')
              _buildFoodItem(
                'اسید چرب ترانس',
                product.transFattyAcids,
                'گرم',
                _StatusInfo('بدون اسید چرب ترانس', const Color(0xFF25A749)),
                iconPath: 'assets/icons/olives.svg',
              ),
          ];

          negativeItems = [
            if (fatStatus.label == 'ناسالم')
              _buildFoodItem(
                'چربی',
                product.fat,
                'گرم',
                _StatusInfo('چربی بالا', const Color(0xFFD44661)),
                iconPath: 'assets/icons/fire.svg',
              ),
            if (sugarStatus.label != 'سالم')
              _buildFoodItem(
                'قند',
                product.sugar,
                'گرم',
                _StatusInfo('قند ${sugarStatus.label}', const Color(0xFFD44661)),
                iconPath: 'assets/icons/sugar.svg',
              ),
          ];
        }

        if (stop != null) {
          negativeItems = [];
          if (stop.highCalories) {
            negativeItems.add(
              _buildFoodItem(
                'انرژی',
                product.calorie,
                'کیلوکالری',
                _StatusInfo('کالری بالا', const Color(0xFFD44661)),
                iconPath: 'assets/icons/fire.svg',
              ),
            );
          }
          if (stop.highSugar) {
            negativeItems.add(
              _buildFoodItem(
                'قند',
                product.sugar,
                'گرم',
                _StatusInfo('قند بالا', const Color(0xFFD44661)),
                iconPath: 'assets/icons/sugar.svg',
              ),
            );
          }
          if (stop.highSodium) {
            negativeItems.add(
              _buildFoodItem(
                'نمک',
                product.salt,
                'گرم',
                _StatusInfo('سدیم بالا', const Color(0xFFD44661)),
                iconPath: 'assets/icons/salt.svg',
              ),
            );
          }
          if (stop.hasTransFat) {
            negativeItems.add(
              _buildFoodItem(
                'اسیدهای چرب ترانس',
                product.transFattyAcids,
                'گرم',
                _StatusInfo('حاوی چربی ترانس', const Color(0xFFD44661)),
                iconPath: 'assets/icons/olives.svg',
              ),
            );
          }
        }

        alternativeProducts = alternatives;
        _alternativesPersonalized = alternativesPersonalized;
        _alternativesProfileLabel = alternativesProfileLabel;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  FoodItemData _buildFoodItem(
    String label,
    double value,
    String unit,
    _StatusInfo status, {
    String iconPath = 'assets/icons/sugar.svg',
  }) {
    return FoodItemData(
      label: label,
      value: double.parse(value.toStringAsFixed(2)),
      unit: unit,
      status: status.label,
      statusTextColor: status.color,
      icon: SvgPicture.asset(iconPath, width: 24, height: 24),
    );
  }

  _StatusInfo? _statusFromClaim(String claim) {
    switch (claim) {
      case 'free_calorie':
        return _StatusInfo('بدون کالری', const Color(0xFF25A749));
      case 'low_calorie':
        return _StatusInfo('کم کالری', const Color(0xFF25A749));
      case 'free_fat':
        return _StatusInfo('بدون چربی', const Color(0xFF25A749));
      case 'low_fat':
        return _StatusInfo('کم چربی', const Color(0xFF25A749));
      case 'free_sugar':
        return _StatusInfo('بدون قند', const Color(0xFF25A749));
      case 'low_sugar':
        return _StatusInfo('کم قند', const Color(0xFF25A749));
      case 'free_salt':
        return _StatusInfo('بدون نمک', const Color(0xFF25A749));
      case 'very_low_salt':
        return _StatusInfo('بسیار کم نمک', const Color(0xFF25A749));
      case 'low_salt':
        return _StatusInfo('کم نمک', const Color(0xFF25A749));
      case 'none':
        return null;
      default:
        return null;
    }
  }

  _StatusInfo _statusFromIfda(String level) {
    switch (level) {
      case 'green':
        return _StatusInfo('اندک', const Color(0xFF25A749));
      case 'orange':
        return _StatusInfo('متوسط', const Color(0xFFAE701E));
      case 'red':
        return _StatusInfo('زیاد', const Color(0xFFD44661));
      default:
        return _StatusInfo('نامشخص', const Color(0xFF657381));
    }
  }

  _StatusInfo _statusForSugar(double value) {
    if (value <= 5) return _StatusInfo('سالم', const Color(0xFF25A749));
    if (value <= 12) return _StatusInfo('متوسط', const Color(0xFFAE701E));
    return _StatusInfo('ناسالم', const Color(0xFFD44661));
  }

  _StatusInfo _statusForFat(double value) {
    if (value <= 3) return _StatusInfo('سالم', const Color(0xFF25A749));
    if (value <= 10) return _StatusInfo('متوسط', const Color(0xFFAE701E));
    return _StatusInfo('ناسالم', const Color(0xFFD44661));
  }

  _StatusInfo _statusForSalt(double value) {
    if (value <= 0.3) return _StatusInfo('سالم', const Color(0xFF25A749));
    if (value <= 1.0) return _StatusInfo('متوسط', const Color(0xFFAE701E));
    return _StatusInfo('ناسالم', const Color(0xFFD44661));
  }

  _StatusInfo _statusForTransFat(double value) {
    if (value <= 0.1) return _StatusInfo('سالم', const Color(0xFF25A749));
    if (value <= 0.5) return _StatusInfo('متوسط', const Color(0xFFAE701E));
    return _StatusInfo('ناسالم', const Color(0xFFD44661));
  }

  List<FoodItemData> foodInfoItems = [
    FoodItemData(
      label: 'قند',
      value: 6,
      unit: 'گرم',
      status: 'متوسط',
      statusTextColor: const Color(0xFFAE701E),
      icon: SvgPicture.asset(
        'assets/icons/sugar.svg',
        width: 24,
        height: 24,
      ),
    ),
    FoodItemData(
      label: 'چربی کل',
      value: 4,
      unit: 'گرم',
      status: 'متوسط',
      statusTextColor: const Color(0xFFAE701E),
      icon: SvgPicture.asset(
        'assets/icons/bottle_2.svg',
        width: 24,
        height: 24,
      ),
    ),
    FoodItemData(
      label: 'نمک',
      value: 0.07,
      unit: 'گرم',
      status: 'سالم',
      statusTextColor: const Color(0xFF25A749),
      icon: SvgPicture.asset(
        'assets/icons/salt.svg',
        width: 24,
        height: 24,
      ),
    ),
    FoodItemData(
      label: 'اسیدهای چرب ترانس',
      value: 0,
      unit: 'گرم',
      status: 'سالم',
      statusTextColor: const Color(0xFF25A749),
      icon: SvgPicture.asset(
        'assets/icons/olives.svg',
        width: 20,
        height: 20,
      ),
    ),
  ];

  List<FoodItemData> calorieAnalysisItems = [
    FoodItemData(
      label: 'کالری کل',
      value: 90,
      unit: 'کیلوکالری',
      status: '',
      statusTextColor: const Color(0xFF25A749),
      icon: SvgPicture.asset(
        'assets/icons/fire.svg',
        width: 24,
        height: 24,
      ),
    ),
    // FoodItemData(
    //   label: 'کالری حاصل از قند',
    //   value: 10,
    //   unit: 'کیلوکالری',
    //   status: '',
    //   statusTextColor: Color(0xFFAE701E),
    //   icon: SvgPicture.asset(
    //     'assets/icons/sugar.svg',
    //     width: 24,
    //     height: 24,
    //   ),
    // ),
    // FoodItemData(
    //   label: 'کالری حاصل از چربی',
    //   value: 0.8,
    //   unit: 'کیلوکالری',
    //   status: 'ناسالم',
    //   statusTextColor: Color(0xFFD44661),
    //   icon: SvgPicture.asset(
    //     'assets/icons/bottle_2.svg',
    //     width: 24,
    //     height: 24,
    //   ),
    // ),
  ];

  List<FoodItemData> positiveItems = [
    FoodItemData(
      label: 'اسید چرب ترانس',
      value: 0,
      unit: 'گرم',
      status: 'بدون اسید چرب ترانس',
      statusTextColor: const Color(0xFF25A749),
      icon: SvgPicture.asset(
        'assets/icons/fire.svg',
        width: 24,
        height: 24,
      ),
    ),
    // FoodItemData(
    //   label: 'چربی',
    //   value: 10,
    //   unit: 'گرم',
    //   status: 'Low Fat',
    //   statusTextColor: Color(0xFF25A749),
    //   icon: SvgPicture.asset(
    //     'assets/icons/bottle_2.svg',
    //     width: 24,
    //     height: 24,
    //   ),
    // ),
    // FoodItemData(
    //   label: 'شکر',
    //   value: 0.8,
    //   unit: 'گرم',
    //   status: 'Low Sugar',
    //   statusTextColor: Color(0xFF25A749),
    //   icon: SvgPicture.asset(
    //     'assets/icons/sugar.svg',
    //     width: 24,
    //     height: 24,
    //   ),
    // ),
    // FoodItemData(
    //   label: 'نمک',
    //   value: 0.4,
    //   unit: 'گرم',
    //   status: 'Low Salt',
    //   statusTextColor: Color(0xFF25A749),
    //   icon: SvgPicture.asset(
    //     'assets/icons/salt.svg',
    //     width: 24,
    //     height: 24,
    //   ),
    // ),
  ];

  List<FoodItemData> negativeItems = [
    FoodItemData(
      label: 'چربی',
      value: 2,
      unit: 'گرم',
      status: 'چربی اشباع شده',
      statusTextColor: const Color(0xFFD44661),
      icon: SvgPicture.asset(
        'assets/icons/fire.svg',
        width: 24,
        height: 24,
      ),
    ),
    FoodItemData(
      label: 'قند',
      value: 6,
      unit: 'گرم',
      status: 'قند متوسط',
      statusTextColor: const Color(0xFFD44661),
      icon: SvgPicture.asset(
        'assets/icons/sugar.svg',
        width: 24,
        height: 24,
      ),
    ),
    // FoodItemData(
    //   label: 'نمک',
    //   value: 0.4,
    //   unit: 'گرم',
    //   status: 'High Sodium',
    //   statusTextColor: Color(0xFFD44661),
    //   icon: SvgPicture.asset(
    //     'assets/icons/salt.svg',
    //     width: 24,
    //     height: 24,
    //   ),
    // ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'خطا در دریافت اطلاعات محصول',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            friendlyError(_error!),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              if (widget.barcode != null &&
                                  widget.barcode!.isNotEmpty) {
                                _loadProductDetails(widget.barcode!);
                              }
                            },
                            child: const Text('تلاش مجدد'),
                          ),
                        ],
                      ),
                    ),
                  )
                : CustomScrollView(
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: ProductHeaderDelegate(
                productRate: _headerAverageRating,
                rateCount: _headerReviewCount,
                productBrand: _headerBrand,
                productName: _headerProductName,
                productCluster: _headerCluster,
                pictureNew: _headerPictureNew,
                pictureOld: _headerPictureOld,
                barcode: widget.barcode,
                headerNumbers: _headerNumbers,
                physicalType: _headerPhysicalType,
                onReviewSubmitted: (newAverage, newCount) {
                  setState(() {
                    _headerAverageRating = newAverage;
                    _headerReviewCount = newCount;
                  });
                },
              ),
            ),
            SliverList(
              delegate: SliverChildListDelegate([
                SizedBox(
                  height: MediaQuery.of(context).size.height *
                      0.01017811704834605597964376590331,
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.of(context).size.height *
                        0.02035623409669211195928753180662,
                    vertical: MediaQuery.of(context).size.height *
                        0.01017811704834605597964376590331,
                  ),
                  color: Colors.white,
                  child: FoodInfoCard(
                    foodItems: foodInfoItems,
                    servingLabel: _servingSize == null
                        ? null
                        : 'در هر وعده ${toPersianNumber(_servingSize!.toStringAsFixed(_servingSize! % 1 == 0 ? 0 : 1))} ${_headerPhysicalType == 'liquid' ? 'میلی‌لیتر' : 'گرم'}',
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.of(context).size.height *
                        0.02035623409669211195928753180662,
                    vertical: MediaQuery.of(context).size.height *
                        0.01017811704834605597964376590331,
                  ),
                  color: Colors.white,
                  child: PositiveAttributesCard(foodItems: positiveItems),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.of(context).size.height *
                        0.02035623409669211195928753180662,
                    vertical: MediaQuery.of(context).size.height *
                        0.01017811704834605597964376590331,
                  ),
                  color: Colors.white,
                  child: NegativeAttributesCard(foodItems: negativeItems),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.of(context).size.height *
                        0.02035623409669211195928753180662,
                    vertical: MediaQuery.of(context).size.height *
                        0.01017811704834605597964376590331,
                  ),
                  color: Colors.white,
                  child: CalorieAnalysisCard(foodItems: calorieAnalysisItems),
                ),
                if (_hasClusterAdvice)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.of(context).size.height *
                          0.02035623409669211195928753180662,
                      vertical: MediaQuery.of(context).size.height *
                          0.01017811704834605597964376590331,
                    ),
                    color: Colors.white,
                    child: _buildConsultButton(),
                  ),
                SizedBox(
                  height: MediaQuery.of(context).size.height *
                      0.01017811704834605597964376590331,
                ),
                Container(
                  height: MediaQuery.of(context).size.height *
                      0.01017811704834605597964376590331,
                  color: const Color(0xFF03D929EAB).withOpacity(0.24),
                  margin: const EdgeInsets.symmetric(horizontal: 0),
                ),
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Row(
                        textDirection: TextDirection.ltr,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: alternativeProducts.isEmpty
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            AlternativeProductScreen(
                                          alternatives: alternativeProducts,
                                          personalized:
                                              _alternativesPersonalized,
                                          rankingProfileLabel:
                                              _alternativesProfileLabel,
                                          consumedBarcode: widget.barcode,
                                        ),
                                      ),
                                    );
                                  },
                            child: Text(
                              "مشاهده همه",
                              style: TextStyle(
                                color: alternativeProducts.isEmpty
                                    ? const Color(0xFFB0BEC5)
                                    : const Color(0xFF018A08),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const Text(
                            "محصولات جایگزین",
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      if (_alternativesPersonalized &&
                          _alternativesProfileLabel != null &&
                          _alternativesProfileLabel!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'پیشنهاد شخصی بر اساس: $_alternativesProfileLabel',
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              color: Color(0xFF018A08),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      alternativeProducts.isEmpty
                          ? AlternativesEmptyPlaceholder(
                              locked: _alternativesLocked,
                              personalized: _alternativesPersonalized,
                              rankingProfileLabel: _alternativesProfileLabel,
                            )
                          : SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.42,
                              child: ListView.separated(
                                itemCount: alternativeProducts.length,
                                separatorBuilder: (_, __) => const Divider(
                                  height: 20,
                                  color: Color(0xFFE8EBEF),
                                ),
                                itemBuilder: (context, index) {
                                  return AlternativeProductItem(
                                    product: alternativeProducts[index],
                                    consumedBarcode: widget.barcode,
                                  );
                                },
                              ),
                            ),
                    ],
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ProductBottomBar(
        productId: _productId,
        barcode: widget.barcode,
        productName: _headerProductName,
      ),
    );
  }

  Widget _buildConsultButton() {
    return InkWell(
      onTap: () {
        final childCluster = _headerChildCluster;
        if (childCluster == null || childCluster.trim().isEmpty) return;
        ClusterConsultSheet.show(context, childCluster.trim());
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF018A08).withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF018A08).withOpacity(0.24)),
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Icon(Icons.arrow_back_ios_new,
              size: 14, color: Color(0xFF018A08)),
            Expanded(
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  const Icon(Icons.support_agent,
                      color: Color(0xFF018A08), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'مشاوره خرید این دسته',
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        color: Color(0xFF015B05),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusInfo {
  final String label;
  final Color color;

  _StatusInfo(this.label, this.color);
}