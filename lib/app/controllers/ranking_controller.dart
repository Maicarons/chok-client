import 'package:get/get.dart';
import '../models/app_model.dart';
import '../services/api_service.dart';

class RankingController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final rankingItems = <RankingItem>[].obs;
  final isLoading = true.obs;
  final hasError = false.obs;
  final currentType = 'all_time'.obs;
  final currentPage = 1.obs;
  final totalCount = 0.obs;

  static const List<Map<String, String>> rankTypes = [
    {'value': 'most_downloaded', 'label': 'most_downloaded'},
    {'value': 'most_viewed', 'label': 'most_viewed'},
    {'value': 'weekly', 'label': 'weekly'},
    {'value': 'monthly', 'label': 'monthly'},
    {'value': 'all_time', 'label': 'all_time'},
  ];

  @override
  void onInit() {
    super.onInit();
    loadRanking();
  }

  Future<void> loadRanking({String? type, int page = 1}) async {
    if (type != null) currentType.value = type;
    currentPage.value = page;
    isLoading.value = true;
    hasError.value = false;
    try {
      final data = await _api.getRanking(
        type: currentType.value,
        page: page,
        size: 20,
      );
      final items = (data['items'] as List?)
              ?.map((e) => RankingItem.fromJson(e))
              .toList() ??
          [];
      totalCount.value = data['total'] ?? 0;
      if (page == 1) {
        rankingItems.value = items;
      } else {
        rankingItems.addAll(items);
      }
    } catch (e) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void changeType(String type) {
    if (currentType.value != type) {
      loadRanking(type: type, page: 1);
    }
  }

  void loadMore() {
    if (!isLoading.value && rankingItems.length < totalCount.value) {
      loadRanking(page: currentPage.value + 1);
    }
  }
}

class RankingItem {
  final AppModel app;
  final int position;
  final double score;

  RankingItem({required this.app, required this.position, required this.score});

  factory RankingItem.fromJson(Map<String, dynamic> json) {
    return RankingItem(
      app: AppModel.fromJson(json),
      position: json['position'] ?? 0,
      score: (json['score'] ?? 0).toDouble(),
    );
  }
}
