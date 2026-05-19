import 'package:get/get.dart';
import '../services/locale_service.dart';

class SettingsController extends GetxController {
  final LocaleService _localeService = Get.find<LocaleService>();

  String get currentLocale => _localeService.currentLocale.value;
  List<Map<String, String>> get supportedLocales => LocaleService.supportedLocales;

  void changeLocale(String code) {
    _localeService.setLocale(code);
  }

  void clearCache() {
    Get.snackbar('Success', 'Cache cleared');
  }

  void syncData() {
    Get.snackbar('Sync', 'Data sync started');
  }
}
