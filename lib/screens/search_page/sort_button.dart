import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../services/auth_session.dart';
import 'ranking_profile_service.dart';

class SortButton extends StatefulWidget {
  final int? initialIndex;

  const SortButton({
    super.key,
    this.initialIndex,
  });

  @override
  State<SortButton> createState() => _SortButtonState();
}

class _SortButtonState extends State<SortButton> {
  late int selectedIndex;
  bool _profileExpanded = false;
  RankingProfileSummary? _profile;
  bool _profileLoading = false;
  String? _profileError;

  static const _accent = Color(0xFF018A08);
  static const _accentSoft = Color(0xFFF3FBF4);

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex ?? 0;
    if (selectedIndex == 6) {
      _profileExpanded = true;
      _loadProfile();
    }
  }

  void _toggleProfilePanel() {
    setState(() {
      _profileExpanded = !_profileExpanded;
    });
    if (_profileExpanded && _profile == null && !_profileLoading) {
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    setState(() {
      _profileLoading = true;
      _profileError = null;
    });
    try {
      final profile = await RankingProfileService.fetchProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _profileLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (handleSessionExpired(context, e)) return;
      setState(() {
        _profileError = e.toString();
        _profileLoading = false;
      });
    }
  }

  void _selectSort(int index) {
    setState(() => selectedIndex = index);
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) Navigator.pop(context, index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.only(
          bottom: 25 + bottomInset,
          left: 24,
          right: 24,
          top: 10,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.elliptical(600, 50),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                height: 5,
                width: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3E6EA),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'مرتب‌سازی بر اساس',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            _buildSortItem('سالمترین', 0),
            _buildSortItem('کمترین کالری', 1),
            _buildSortItem('کمترین قند', 2),
            _buildSortItem('کمترین چربی', 3),
            _buildSortItem('کمترین اسید چرب', 4),
            _buildSortItem('کمترین نمک', 5),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, color: Color(0xFFE8EBEF)),
            ),
            _buildPersonalizedSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalizedSection() {
    final isSelected = selectedIndex == 6;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: isSelected ? _accentSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? _accent.withValues(alpha: 0.35) : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _selectSort(6),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
              child: Row(
                children: [
                  IconButton(
                    tooltip: _profileExpanded ? 'بستن جزئیات' : 'مشاهده پروفایل سلامتی',
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      if (!isSelected) {
                        setState(() => selectedIndex = 6);
                      }
                      _toggleProfilePanel();
                    },
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _profileExpanded
                          ? Icon(
                              Icons.expand_less_rounded,
                              key: const ValueKey('expanded'),
                              color: _accent,
                            )
                          : SvgPicture.asset(
                              'assets/icons/info-circle.svg',
                              key: const ValueKey('info'),
                              width: 22,
                              height: 22,
                              colorFilter: const ColorFilter.mode(
                                Color(0xFF232A34),
                                BlendMode.srcIn,
                              ),
                            ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'ملاحظات شخصی',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.normal,
                            color: isSelected ? _accent : Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'بر اساس بیماری‌ها، BMI و ترجیحات شما',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Radio<int>(
                    value: 6,
                    groupValue: selectedIndex,
                    activeColor: _accent,
                    onChanged: (value) => _selectSort(value!),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstCurve: Curves.easeOut,
            secondCurve: Curves.easeIn,
            crossFadeState: _profileExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 260),
            sizeCurve: Curves.easeInOut,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: _buildProfilePanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePanel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: _toggleProfilePanel,
                    icon: const Icon(Icons.expand_more, size: 18),
                    label: const Text(
                      'بستن',
                      style: TextStyle(fontSize: 13),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey[700],
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'پروفایل سلامتی',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            if (_profileLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (_profileError != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'بارگذاری پروفایل ناموفق بود.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                    TextButton(
                      onPressed: _loadProfile,
                      child: const Text('تلاش مجدد'),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _accentSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.insights_outlined,
                            size: 18,
                            color: _accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'شاخص رتبه‌بندی: ${_profile?.profileLabel ?? '—'}',
                              style: const TextStyle(
                                color: _accent,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _healthItem(
                      'assets/icons/biking.svg',
                      'میزان فعالیت',
                      _profile?.activityLevelFa,
                    ),
                    _healthItem(
                      'assets/icons/stethoscope.svg',
                      'بیماری‌ها',
                      _profile?.illnessesLabel,
                    ),
                    _healthItem(
                      'assets/icons/dinner.svg',
                      'وضعیت اشتها',
                      _profile?.appetiteModeFa,
                    ),
                    _healthItem(
                      'assets/icons/apple.svg',
                      'ترجیحات غذایی',
                      _profile?.preferencesLabel,
                    ),
                    _healthItem(
                      'assets/icons/virus.svg',
                      'آلرژی‌ها',
                      _profile?.allergiesLabel,
                    ),
                    _healthItem(
                      'assets/icons/Glass of Water.svg',
                      'میزان آب',
                      _profile?.waterLabel,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortItem(String title, int index) {
    return InkWell(
      onTap: () => _selectSort(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[800],
                ),
              ),
            ),
            Radio<int>(
              value: index,
              groupValue: selectedIndex,
              activeColor: _accent,
              onChanged: (value) => _selectSort(value!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _healthItem(String iconPath, String title, String? value) {
    final display = (value == null || value.trim().isEmpty) ? '—' : value;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            iconPath,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(_accent, BlendMode.srcIn),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              display,
              textAlign: TextAlign.left,
              style: const TextStyle(
                color: _accent,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
