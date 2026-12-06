import 'package:main_app/utility/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:main_app/screens/home_page/custom_bottom_navigation_bar.dart';
import 'package:main_app/screens/home_page/home_content.dart';
import 'package:main_app/screens/home_page/home_guide.dart';
import 'package:main_app/screens/home_page/home_guide_overlay.dart';
import 'package:main_app/services/auth_session.dart';
import 'package:main_app/services/auth_storage.dart';
import '../models/user_data_model.dart';
import '../services/home_service.dart';
import '../services/home_refresh_notifier.dart';
import '../../search_page/search_page.dart';
import '../product_scan_tab.dart';
import '../../dashboard_page/dashboard_page.dart';
import '../../profile_page/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  late Future<UserData> _userDataFuture;
  UserData? _latestUserData;
  Object? _loadError;
  final HomeService _homeService = HomeService();

  final HomeGuide _guide = HomeGuide();
  bool _guideVisible = false;
  bool _guideCheckPending = true;

  @override
  void initState() {
    super.initState();
    HomeRefreshNotifier.instance.tick.addListener(_onRefreshRequested);
    HomeGuideNotifier.instance.tick.addListener(_onGuideRequested);
    _attachLoad(_homeService.getHomePageData());
  }

  @override
  void dispose() {
    HomeRefreshNotifier.instance.tick.removeListener(_onRefreshRequested);
    HomeGuideNotifier.instance.tick.removeListener(_onGuideRequested);
    super.dispose();
  }

  void _onRefreshRequested() {
    _reloadData();
  }

  void _onGuideRequested() {
    // Switch to the home tab and force-show the guide.
    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
    }
    _maybeShowGuide(force: true);
  }

  Future<void> _maybeShowGuide({bool force = false}) async {
    if (!mounted) return;
    if (_latestUserData == null) return;
    if (!force && !_guideCheckPending) return;
    _guideCheckPending = false;

    bool shouldShow = force;
    if (!force) {
      final seen = await AuthStorage.readString(kHomeGuideSeenKey);
      shouldShow = seen == null || seen.isEmpty;
    }
    if (!mounted) return;
    if (shouldShow && !_guideVisible) {
      setState(() => _guideVisible = true);
    }
  }

  void _finishGuide() async {
    await AuthStorage.writeString(kHomeGuideSeenKey, 'true');
    if (!mounted) return;
    setState(() => _guideVisible = false);
  }

  void _onItemTapped(int index) {
    // The tour only describes the home tab.
    if (_guideVisible && index != 0) _finishGuide();
    final shouldRefreshHome = index == 0 && _selectedIndex != 0;
    setState(() {
      _selectedIndex = index;
    });
    if (shouldRefreshHome) {
      _reloadData();
    }
  }

  void _reloadData() {
    _attachLoad(_homeService.getHomePageData(), notify: true);
  }

  void _attachLoad(Future<UserData> future, {bool notify = false}) {
    _userDataFuture = future;
    _loadError = null;
    if (notify && mounted) {
      setState(() {});
    }
    future.then((data) {
      if (!mounted || !identical(_userDataFuture, future)) return;
      setState(() {
        _latestUserData = data;
        _loadError = null;
      });
      _maybeShowGuide();
    }).catchError((Object error) {
      if (!mounted || !identical(_userDataFuture, future)) return;
      if (handleSessionExpired(context, error)) return;
      setState(() => _loadError = error);
    });
  }

  Future<void> _onWaterTapped(int glass) async {
    await _homeService.updateWaterConsumed(glass);
  }

  Widget _buildPageContent(int index) {
    if (index == 0) {
      if (_latestUserData != null) {
        return HomeContent(
          userData: _latestUserData!,
          onWaterTap: _onWaterTapped,
          guide: _guide,
        );
      }
      if (_loadError != null) {
        final err = _loadError.toString();
        final isUnauthorized = isSessionExpiredError(_loadError!);
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('بارگذاری اطلاعات ممکن نشد.'),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  isUnauthorized
                      ? 'نشست شما منقضی شده است.'
                      : friendlyError(err),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),
              if (!isUnauthorized)
                ElevatedButton(
                  onPressed: _reloadData,
                  child: const Text('تلاش مجدد'),
                ),
              if (isUnauthorized)
                ElevatedButton(
                  onPressed: () => redirectToLogin(context),
                  child: const Text('ورود مجدد'),
                ),
            ],
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    // Return other pages based on index
    return [
      Container(), // Placeholder for HomeContent
      const SearchPage(),
      const ProductScanTab(),
      const DashboardPage(),
      const ProfilePage(),
    ][_selectedIndex];
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_selectedIndex != 0) {
          setState(() {
            _selectedIndex = 0;
          });
          _reloadData();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F5F7),
        body: Stack(
          children: [
            _buildPageContent(_selectedIndex),
            if (_guideVisible)
              HomeGuideOverlay(
                guide: _guide,
                onFinished: _finishGuide,
              ),
          ],
        ),
        bottomNavigationBar: CustomBottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
