import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../controllers/navigation_controller.dart';
import '../controllers/ranking_controller.dart';
import '../controllers/settings_controller.dart';
import '../services/api_service.dart';
import '../services/locale_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ApiService(), permanent: true);
    Get.put(LocaleService(), permanent: true);
    Get.put(NavigationController(), permanent: true);
    Get.put(HomeController(), permanent: true);
    Get.put(RankingController(), permanent: true);
    Get.put(SettingsController(), permanent: true);
  }
}
