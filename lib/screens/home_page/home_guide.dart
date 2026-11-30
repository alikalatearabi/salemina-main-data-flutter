import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Storage key for the "has seen the home guide" flag (persisted via
/// AuthStorage secure storage).
const kHomeGuideSeenKey = 'has_seen_home_guide';

/// Holds the GlobalKeys for the home-page widgets that the guide spotlights,
/// plus the explanatory text for each step.
class HomeGuide {
  final GlobalKey mealButtonKey = GlobalKey();
  final GlobalKey clusterRankingKey = GlobalKey();
  final GlobalKey comparisonKey = GlobalKey();
  final GlobalKey healthStatusKey = GlobalKey();
  final GlobalKey waterTrackerKey = GlobalKey();
  final GlobalKey historySectionKey = GlobalKey();
  final GlobalKey consultButtonKey = GlobalKey();

  List<HomeGuideStep> get steps => [
        HomeGuideStep(
          key: mealButtonKey,
          title: 'ثبت وعده غذایی',
          description:
              'با این دکمه می‌توانید وعده‌های غذایی مصرفی خود را ثبت کنید تا سالمینا مصرف کالری و مواد مغذی شما را تحلیل کند.',
        ),
        HomeGuideStep(
          key: clusterRankingKey,
          title: 'رتبه‌بندی خوشه‌ها',
          description:
              'در این بخش، محصولات بر اساس شاخص‌های سلامتی در هر خوشه رتبه‌بندی شده‌اند تا سالم‌ترین گزینه‌ها را به‌راحتی پیدا کنید.',
        ),
        HomeGuideStep(
          key: comparisonKey,
          title: 'مقایسه محصولات',
          description:
              'دو محصول را کنار هم مقایسه کنید تا تفاوت کالری، قند، چربی، نمک و ترانس را ببینید و انتخاب سالم‌تری داشته باشید.',
        ),
        HomeGuideStep(
          key: healthStatusKey,
          title: 'وضعیت سلامت',
          description:
              'این بخش وضعیت سلامت شما را بر اساس مصرف ثبت‌شده نمایش می‌دهد. با کلیک روی هشدارها، علت آن‌ها را ببینید.',
        ),
        HomeGuideStep(
          key: waterTrackerKey,
          title: 'ردیاب آب',
          description:
              'مصرف روزانه آب خود را اینجا ثبت کنید. روی هر لیوان بزنید تا تعداد به‌روزرسانی شود.',
        ),
        HomeGuideStep(
          key: historySectionKey,
          title: 'تاریخچه مصرف',
          description:
              'محصولات اسکن و مصرف‌شده اخیر شما اینجا دیده می‌شوند. با «مشاهده همه» جزئیات کامل را ببینید.',
        ),
        HomeGuideStep(
          key: consultButtonKey,
          title: 'مشاوره هوشمند',
          description:
              'برای دریافت مشاوره تخصصی تغذیه می‌توانید از این بخش استفاده کنید.',
        ),
      ];
}

class HomeGuideStep {
  final GlobalKey key;
  final String title;
  final String description;

  const HomeGuideStep({
    required this.key,
    required this.title,
    required this.description,
  });
}

/// Singleton notifier used to request the home guide be shown (e.g. from the
/// profile page "راهنمای استفاده" row, or automatically on first run).
class HomeGuideNotifier {
  HomeGuideNotifier._();
  static final HomeGuideNotifier instance = HomeGuideNotifier._();

  final ValueNotifier<int> tick = ValueNotifier(0);

  /// Request the home page to show the guide. The caller is responsible for
  /// ensuring the home tab is visible.
  void requestShow() {
    tick.value++;
  }
}
