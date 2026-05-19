import 'package:get/get.dart';
import '../models/app_model.dart';
import '../models/collection_model.dart';
import '../services/api_service.dart';

class HomeController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final hotApps = <AppModel>[].obs;
  final latestApps = <AppModel>[].obs;
  final collections = <CollectionModel>[].obs;
  final isLoading = true.obs;
  final hasError = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final hotData = await _api.getHotApps(limit: 10);
      final latestData = await _api.getLatestApps(limit: 10);
      final colData = await _api.getCollections();
      hotApps.value = (hotData).map((e) => AppModel.fromJson(e)).toList();
      latestApps.value = (latestData).map((e) => AppModel.fromJson(e)).toList();
      collections.value = (colData).map((e) => CollectionModel.fromJson(e)).toList();
    } catch (e) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  Future<void> refresh() => loadData();

  Future<List<AppModel>> search(String query) async {
    if (query.isEmpty) return [];
    try {
      final results = await _api.searchApps(query);
      return results.map((e) => AppModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }
}
