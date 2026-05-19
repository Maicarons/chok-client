import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/navigation_controller.dart';
import '../modules/home/home_page.dart';
import '../modules/ranking/ranking_page.dart';
import '../modules/settings/settings_page.dart';
import '../modules/app_detail/app_detail_page.dart';

class AppRoutes {
  static const String home = '/';
  static const String ranking = '/ranking';
  static const String settings = '/settings';
  static const String appDetail = '/app/:uid';

  static List<GetPage> get pages => [
        GetPage(name: home, page: () => const HomePage()),
        GetPage(name: ranking, page: () => const RankingPage()),
        GetPage(name: settings, page: () => const SettingsPage()),
        GetPage(
          name: appDetail,
          page: () {
            final uid = Get.parameters['uid'] ?? '';
            return AppDetailPage(uid: uid);
          },
        ),
      ];

  static Widget mobileShell() {
    return const _MobileNavigation();
  }

  static Widget desktopRail() {
    return const _DesktopNavigation();
  }
}

class _MobileNavigation extends StatelessWidget {
  const _MobileNavigation();

  @override
  Widget build(BuildContext context) {
    final navController = Get.find<NavigationController>();

    return Obx(() {
      final currentRoute = navController.currentRoute.value;
      if (currentRoute.startsWith('/app/')) {
        return const SizedBox.shrink();
      }

      int currentIndex = 0;
      if (currentRoute == AppRoutes.ranking) currentIndex = 1;
      if (currentRoute == AppRoutes.settings) currentIndex = 2;

      return NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              Get.offAllNamed(AppRoutes.home);
              break;
            case 1:
              Get.offAllNamed(AppRoutes.ranking);
              break;
            case 2:
              Get.offAllNamed(AppRoutes.settings);
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard),
            label: 'Ranking',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      );
    });
  }
}

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation();

  @override
  Widget build(BuildContext context) {
    final navController = Get.find<NavigationController>();

    return Obx(() {
      final currentRoute = navController.currentRoute.value;

      int selectedIndex = 0;
      if (currentRoute == AppRoutes.ranking) selectedIndex = 1;
      if (currentRoute == AppRoutes.settings) selectedIndex = 2;

      return NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              Get.offAllNamed(AppRoutes.home);
              break;
            case 1:
              Get.offAllNamed(AppRoutes.ranking);
              break;
            case 2:
              Get.offAllNamed(AppRoutes.settings);
              break;
          }
        },
        labelType: NavigationRailLabelType.all,
        leading: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Icon(Icons.apps, size: 32,
              color: Theme.of(context).colorScheme.primary),
        ),
        destinations: const [
          NavigationRailDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: Text('Home'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard),
            label: Text('Ranking'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: Text('Settings'),
          ),
        ],
      );
    });
  }
}
