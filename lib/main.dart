import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'app/bindings/app_bindings.dart';
import 'app/controllers/navigation_controller.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'app/services/locale_service.dart';
import 'app/utils/responsive.dart';

void main() {
  runApp(const CHOKApp());
}

class CHOKApp extends StatelessWidget {
  const CHOKApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localeService = Get.put(LocaleService(), permanent: true);

    return GetMaterialApp(
      title: 'CHOKAPP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: AppTheme.currentThemeMode,

      // Localization
      translations: AppTranslations(),
      locale: _toLocale(localeService.currentLocale.value),
      fallbackLocale: const Locale('en'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('zh', 'CN'),
        Locale('zh', 'TW'),
        Locale('ja'),
      ],

      // Initial binding
      initialBinding: InitialBinding(),

      // Routing
      initialRoute: AppRoutes.home,
      getPages: AppRoutes.pages,
      routingCallback: (routing) {
        final route = routing?.current;
        if (route != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Get.find<NavigationController>().currentRoute.value = route;
          });
        }
      },

      // Builder for shell
      builder: (context, child) {
        return _AppShell(child: child!);
      },
    );
  }

  Locale _toLocale(String code) {
    switch (code) {
      case 'zh_CN':
        return const Locale('zh', 'CN');
      case 'zh_TW':
        return const Locale('zh', 'TW');
      case 'ja':
        return const Locale('ja');
      default:
        return const Locale('en');
    }
  }
}

class _AppShell extends StatelessWidget {
  final Widget child;

  const _AppShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final navController = Get.find<NavigationController>();

    return Obx(() {
      final isDesktop = Responsive.isDesktop(context);
      final currentRoute = navController.currentRoute.value;
      final isDetailPage = currentRoute.startsWith('/app/');

      if (isDesktop) {
        return Row(
          children: [
            if (!isDetailPage)
              SizedBox(
                width: 88,
                child: HeroControllerScope.none(
                  child: Navigator(
                    onGenerateRoute: (_) => MaterialPageRoute(
                      builder: (_) => AppRoutes.desktopRail(),
                    ),
                  ),
                ),
              ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Material(
                type: MaterialType.transparency,
                child: child,
              ),
            ),
          ],
        );
      }

      return Column(
        children: [
          Expanded(child: child),
          if (!isDetailPage)
            HeroControllerScope.none(
              child: Navigator(
                onGenerateRoute: (_) => MaterialPageRoute(
                  builder: (_) => AppRoutes.mobileShell(),
                ),
              ),
            ),
        ],
      );
    });
  }
}
