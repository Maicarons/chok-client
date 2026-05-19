import 'package:get/get.dart';
import '../models/app_model.dart';
import '../services/api_service.dart';

class AppDetailController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final Rx<AppModel?> app = Rx<AppModel?>(null);
  final isLoading = true.obs;
  final hasError = false.obs;
  final isReporting = false.obs;
  final reportSubmitted = false.obs;

  String get uid => app.value?.uid ?? '';

  Future<void> loadApp(String uid) async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final data = await _api.getAppDetail(uid);
      app.value = AppModel.fromJson(data);
      _api.recordView(uid);
    } catch (e) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> recordDownload(String platform) async {
    if (app.value == null) return;
    await _api.recordDownload(app.value!.uid, platform);
  }

  Future<bool> submitReport(String title, String description) async {
    if (app.value == null) return false;
    isReporting.value = true;
    try {
      await _api.reportIssue(
        appUid: app.value!.uid,
        title: title,
        description: description,
      );
      reportSubmitted.value = true;
      return true;
    } catch (_) {
      return false;
    } finally {
      isReporting.value = false;
    }
  }
}
