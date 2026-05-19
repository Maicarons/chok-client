import 'package:flutter/material.dart';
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
    return GetMaterialApp(
      title: 'CHOKAPP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // Localization
      translations: AppTranslations(),
      locale: const Locale('en'),
      fallbackLocale: const Locale('en'),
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
        if (routing?.current != null) {
          final route = routing!.current!;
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
            if (!isDetailPage) AppRoutes.desktopRail(),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        );
      }

      return Column(
        children: [
          Expanded(child: child),
          if (!isDetailPage) AppRoutes.mobileShell(),
        ],
      );
    });
  }
}
