import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/locale_service.dart';
import '../theme/app_theme.dart';

class SettingsController extends GetxController {
  final LocaleService _localeService = Get.find<LocaleService>();

  String get currentLocale => _localeService.currentLocale.value;
  Rx<String> get currentLocaleRx => _localeService.currentLocale;
  List<Map<String, String>> get supportedLocales => LocaleService.supportedLocales;

  ThemeMode get currentThemeMode => AppTheme.currentThemeMode;
  String get currentAccentColor => AppTheme.currentAccentColor;

  void changeLocale(String code) {
    _localeService.setLocale(code);
  }

  void changeThemeMode(ThemeMode mode) {
    AppTheme.setThemeMode(mode);
  }

  void changeAccentColor(String colorName) {
    AppTheme.setAccentColor(colorName);
  }

  void clearCache() {
    Get.snackbar('Success', 'Cache cleared');
  }

  void syncData() {
    Get.snackbar('Sync', 'Data sync started');
  }
}
