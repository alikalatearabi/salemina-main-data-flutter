import 'package:main_app/utility/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:main_app/services/subscription_service.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:main_app/screens/home_page/action_button_with_modal.dart';
import 'package:main_app/screens/home_page/consumption_history_section.dart';
import 'package:main_app/screens/home_page/health_helpers.dart';
import 'package:main_app/screens/home_page/health_warnings_page.dart';
import 'package:main_app/screens/home_page/home_guide.dart';
import 'package:main_app/screens/home_page/user_health_state.dart';
import 'package:main_app/screens/home_page/utils.dart';
import 'package:main_app/screens/comparison_page/comparison_page.dart';
import 'package:main_app/screens/product_page/ai_chat_sheet.dart';
import 'package:main_app/screens/search_page/cluster_ranking_page.dart';
import 'home_header_widget.dart';
import 'models/user_data_model.dart';
import 'water_tracker_widget.dart';

class HomeContent extends StatefulWidget {
  final UserData userData;
  final Future<void> Function(int glass)? onWaterTap;
  final HomeGuide? guide;

  const HomeContent({
    super.key,
    required this.userData,
    this.onWaterTap,
    this.guide,
  });

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  late int _consumedGlasses;
  bool _isUpdatingWater = false;

  @override
  void initState() {
    super.initState();
    _consumedGlasses = widget.userData.waterConsumed.toInt();
    SubscriptionService.refresh();
  }

  @override
  void didUpdateWidget(covariant HomeContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userData.waterConsumed != widget.userData.waterConsumed &&
        !_isUpdatingWater) {
      _consumedGlasses = widget.userData.waterConsumed.toInt();
    }
  }

  Future<void> _handleWaterTap(int glass) async {
    if (_isUpdatingWater) return;
    final previous = _consumedGlasses;
    setState(() {
      _consumedGlasses = glass;
      _isUpdatingWater = true;
    });

    try {
      await widget.onWaterTap?.call(glass);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _consumedGlasses = previous;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(friendlyError(e)),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingWater = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine screen size for responsive layouts
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // TODO: The health level logic should be mapped from userData.healthStatus
    final HealthLevel currentUserHealthLevel =
        _mapHealthStatus(widget.userData.healthStatus);
    final HealthStatusInfo statusInfo = getHealthStatusInfo(currentUserHealthLevel);

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                HomeHeaderWidget(
                  calories: widget.userData.calories,
                  nutrients: widget.userData.nutrients,
                  subscriptionType: widget.userData.subscriptionType,
                ),
                Positioned(
                  // Use responsive positioning
                  top: screenHeight * 0.405,
                  child: ActionButtonWithModal(
                    key: widget.guide?.mealButtonKey,
                    label: 'مصرف وعده غذایی',
                    icon: Icons.add,
                    modalBuilder: (context) {
                      return GestureDetector(
                        onTap: () {},
                        child: buildProductOptionsModal(context),
                      );
                    },
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05, vertical: 0),
              child: Column(
                children: [
                  // Use LayoutBuilder for more complex responsive scenarios if needed
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: GestureDetector(
                          key: widget.guide?.clusterRankingKey,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ClusterRankingPage(),
                              ),
                            );
                          },
                          child: buildInfoBox(
                            context,
                            'رتبه بندی خوشه ها',
                            SvgPicture.asset(
                              'assets/icons/category.svg',
                              width: 56,
                              height: 56,
                            ),
                          ),
                        ),
                      ),
                      Flexible(
                        child: GestureDetector(
                          key: widget.guide?.comparisonKey,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ComparisonScreen(),
                              ),
                            );
                          },
                          child: buildInfoBox(
                            context,
                            'مقایسه محصولات',
                            SvgPicture.asset(
                              'assets/icons/compare.svg',
                              width: 56,
                              height: 56,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 0),
                  HealthStatusWidget(
                    key: widget.guide?.healthStatusKey,
                    statusInfo: statusInfo,
                    onWarningPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HealthWarningsPage(statusInfo: statusInfo),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 0),
                  WaterTrackerWidget(
                    key: widget.guide?.waterTrackerKey,
                    consumedGlasses: _consumedGlasses,
                    totalGlasses: widget.userData.waterGoal.toInt(),
                    onGlassTap: _handleWaterTap,
                  ),
                  const SizedBox(height: 8),
                  ConsumptionHistorySection(
                    key: widget.guide?.historySectionKey,
                  ),
                  const SizedBox(height: 16),
                  _buildConsultButton(context),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper to map string status from backend to enum
  HealthLevel _mapHealthStatus(String status) {
    switch (status) {
      case 'perfect':
        return HealthLevel.perfect;
      case 'normal':
        return HealthLevel.normal;
      case 'atRisk':
        return HealthLevel.atRisk;
      case 'mediumRisk':
        return HealthLevel.mediumRisk;
      case 'highRisk':
        return HealthLevel.highRisk;
      default:
        return HealthLevel.normal;
    }
  }

  Widget _buildConsultButton(BuildContext context) {
    return GestureDetector(
      key: widget.guide?.consultButtonKey,
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => const AiChatSheet.general(),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF018A08).withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF018A08).withOpacity(0.24)),
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF018A08).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.support_agent,
                  color: Color(0xFF018A08), size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                textDirection: TextDirection.rtl,
                children: const [
                  Text(
                    'مشاوره هوشمند تغذیه',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: Color(0xFF015B05),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'پاسخ‌های شخصی‌سازی‌شده بر اساس پروفایل شما',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: Color(0xFF018A08),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF018A08), Color(0xFF3FAE45)],
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, size: 13, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'شروع',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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

  Widget _buildComingSoonDisabledInfoBox({
    required BuildContext context,
    required String title,
    required String iconAssetPath,
  }) {
    return IgnorePointer(
      ignoring: true,
      child: Opacity(
        opacity: 0.72,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            buildInfoBox(
              context,
              title,
              SvgPicture.asset(
                iconAssetPath,
                width: 56,
                height: 56,
              ),
            ),
            Positioned(
              top: -10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF018A08), Color(0xFF3FAE45)],
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22018A08),
                      blurRadius: 6,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.schedule_rounded, size: 13, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'بزودی',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
