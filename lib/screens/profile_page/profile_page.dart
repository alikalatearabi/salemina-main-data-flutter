import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:main_app/screens/authentication_page/phone_number_page.dart';
import 'package:main_app/screens/home_page/home_guide.dart';
import 'package:main_app/screens/profile_page/edit_personal_info.dart';
import 'package:main_app/screens/profile_page/profile_header_widget.dart';
import 'package:main_app/services/auth_session.dart';
import 'package:main_app/services/auth_storage.dart';
import 'package:main_app/services/profile_service.dart';

import '../buy_subscription/buy_subscription_manager.dart';
import '../../services/subscription_service.dart';
import '../home_page/services/home_service.dart';
import 'scanned_products_bottom_sheet.dart';

/// Profile tab: loads user (`GET /api/users/me`), edit/save (`PUT /users/:id`),
/// logout (clear tokens → login).
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  ProfileUser? _user;
  int _userScore = 0;
  int _scannedProductsCount = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _confirmAndLogout() async {
    const logoutPink = Color(0xFFF2506E);
    const cancelText = Color(0xFF232A34);

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.elliptical(600, 50),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      height: 5,
                      width: 50,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3E6EA),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'خروج از حساب کاربری',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF013C04),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                          icon: const Icon(Icons.close, color: Color(0xFF232A34)),
                          onPressed: () => Navigator.of(ctx).pop(false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'آیا می‌خواهید از حساب کاربری خود خارج شوید؟',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF464E59),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: logoutPink,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'خروج از حساب کاربری',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: cancelText,
                        elevation: 0,
                        side: const BorderSide(color: cancelText, width: 1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'انصراف',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }
    await AuthStorage.clearTokens();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const PhoneNumberPage()),
      (route) => false,
    );
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    SubscriptionService.refresh();
    try {
      final user = await ProfileService.fetchCurrentUser();
      var userScore = 0;
      var scannedProducts = 0;
      try {
        final home = await HomeService().getHomePageData();
        userScore = home.userScore;
        scannedProducts = home.scannedProductsCount;
      } catch (_) {
        // Home can fail independently (e.g. network); still show profile.
      }
      if (!mounted) return;
      setState(() {
        _user = user;
        _userScore = userScore;
        _scannedProductsCount = scannedProducts;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (handleSessionExpired(context, e)) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorBody(context)
              : _buildLoadedBody(context),
    );
  }

  Widget _buildErrorBody(BuildContext context) {
    final err = _error ?? '';
    final isUnauthorized =
        err.contains('401') || err.contains('Session expired');
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'خطا در بارگذاری پروفایل',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              err,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            if (!isUnauthorized)
              ElevatedButton(
                onPressed: _loadProfile,
                child: const Text('تلاش مجدد'),
              ),
            if (isUnauthorized)
              ElevatedButton(
                onPressed: () => redirectToLogin(context),
                child: const Text('ورود مجدد'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedBody(BuildContext context) {
    final user = _user!;
    final mq = MediaQuery.of(context);
    final screenH = mq.size.height;
    final headerH = screenH * 0.16;
    final avatarTop = headerH - 14;
    // Stack only sizes to non-positioned children; the avatar is Positioned and
    // extends below the header. Without extra height, taps on the avatar/edit
    // fall through to the ScrollView (RenderBox.hitTest ignores outside size).
    final stackHitHeight = math.max(headerH, avatarTop + 100);
    final displayName =
        (user.name != null && user.name!.trim().isNotEmpty) ? user.name! : '—';
    final displayEmail = (user.email != null && user.email!.trim().isNotEmpty)
        ? user.email!
        : null;

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(width: mq.size.width, height: stackHitHeight),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: headerH,
              child: ProfileHeaderWidget(screenHeight: screenH),
            ),
            Positioned(
              top: avatarTop,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 100,
                  height: 100,
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF018A08),
                            width: 3,
                          ),
                          image: const DecorationImage(
                            fit: BoxFit.cover,
                            image: AssetImage('assets/profile_avatar.png'),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () async {
                              final saved = await showModalBottomSheet<bool>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) => EditPersonalInfo(
                                  userId: user.id,
                                  initialName: user.name,
                                  initialPhone: user.phone,
                                  initialEmail: user.email,
                                ),
                              );
                              if (!mounted) {
                                return;
                              }
                              if (saved == true) {
                                _loadProfile();
                              }
                            },
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF018A08),
                              ),
                              alignment: Alignment.center,
                              child: SvgPicture.asset(
                                'assets/icons/edit_profile.svg',
                                width: 22,
                                height: 22,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(top: 40, left: 20, right: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          color: Color(0xFF013C04),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        user.phone,
                        style: const TextStyle(
                          color: Color(0xFF018A08),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (displayEmail != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          displayEmail,
                          style: const TextStyle(
                            color: Color(0xFF464E59),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      buildInfoBox(context, 'امتیاز کاربری', _userScore),
                      buildInfoBox(
                        context,
                        'محصولات اسکن شده',
                        _scannedProductsCount,
                        onTap: () => showScannedProductsBottomSheet(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: MediaQuery.of(context).size.width,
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
                        Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFEBF6EB),
                              ),
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: FittedBox(
                                    child: SvgPicture.asset(
                                      'assets/icons/user.svg',
                                      width: 24,
                                      height: 24,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'اطلاعات کاربری',
                              style: TextStyle(
                                color: Color(0xFF013C04),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => HomeGuideNotifier.instance.requestShow(),
                          child: Row(
                            textDirection: TextDirection.rtl,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFFEBF6EB),
                                ),
                                child: Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: FittedBox(
                                      child: SvgPicture.asset(
                                        'assets/icons/info-circle.svg',
                                        width: 24,
                                        height: 24,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'راهنمای استفاده',
                                style: TextStyle(
                                  color: Color(0xFF013C04),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFEBF6EB),
                              ),
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: FittedBox(
                                    child: SvgPicture.asset(
                                      'assets/icons/message-question.svg',
                                      width: 24,
                                      height: 24,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'درباره سالمینا',
                              style: TextStyle(
                                color: Color(0xFF013C04),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _confirmAndLogout,
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                textDirection: TextDirection.rtl,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFFEF1F3),
                                    ),
                                    child: Center(
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: FittedBox(
                                          child: SvgPicture.asset(
                                            'assets/icons/logout.svg',
                                            width: 24,
                                            height: 24,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'خروج از حساب کاربری',
                                    style: TextStyle(
                                      color: Color(0xFF013C04),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: MediaQuery.of(context).size.width,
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
                      textDirection: TextDirection.rtl,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ValueListenableBuilder<String?>(
                          valueListenable: activePlan,
                          builder: (_, plan, __) => Text(
                            plan == null ? 'بدون اشتراک' : 'اشتراک $plan فعال',
                            style: TextStyle(
                              color: plan == null
                                  ? const Color(0xFFF2506E)
                                  : const Color(0xFF018A08),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          textDirection: TextDirection.rtl,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ValueListenableBuilder<String?>(
                              valueListenable: activePlan,
                              builder: (_, plan, __) => Text(
                                plan == null
                                    ? 'برای استفاده از تمام امکانات اشتراک تهیه کنید.'
                                    : 'همه‌ی امکانات سالمینا برای شما فعال است.',
                                textDirection: TextDirection.rtl,
                                style: const TextStyle(
                                  color: Color(0xFF013C04),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                showSalminaPurchaseModals(context);
                              },
                              child: SvgPicture.asset(
                                'assets/icons/close.svg',
                                width: 24,
                                height: 24,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildInfoBox(
    BuildContext context,
    String text,
    int value, {
    VoidCallback? onTap,
  }) {
    final child = Container(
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
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF013C04),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            value.toString(),
            style: const TextStyle(
              color: Color(0xFF018A08),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );

    if (onTap == null) return child;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: child,
      ),
    );
  }
}
