import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:main_app/screens/home_page/view/home_page.dart';
import 'package:main_app/services/auth_http_client.dart';
import 'package:main_app/services/auth_storage.dart';

import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    String? access;
    String? refresh;
    try {
      access = await AuthStorage.getAccessToken();
      refresh = await AuthStorage.getRefreshToken();
    } catch (_) {
      access = null;
      refresh = null;
    }

    // If we still have a refresh token, silently renew before entering the app.
    if ((access == null || access.isEmpty) &&
        refresh != null &&
        refresh.isNotEmpty) {
      await tryRefreshAccessToken();
      access = await AuthStorage.getAccessToken();
    } else if (access != null &&
        access.isNotEmpty &&
        refresh != null &&
        refresh.isNotEmpty) {
      // Proactively refresh near-expired sessions on cold start.
      await tryRefreshAccessToken();
      access = await AuthStorage.getAccessToken();
    }

    if (!mounted) return;

    final next = access != null && access.isNotEmpty
        ? const HomePage()
        : const OnboardingScreen();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SvgPicture.asset(
          'assets/images/onboarding_screen/splash.svg',
          width: MediaQuery.of(context).size.width * 0.76,
        ),
      ),
    );
  }
}
