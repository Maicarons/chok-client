import 'package:dio/dio.dart';
import 'package:get/get.dart';

class ApiService extends GetxService {
  late final Dio _dio;

  // Default to localhost; override in production
  static const String defaultBaseUrl = 'http://localhost:8888';

  @override
  void onInit() {
    super.onInit();
    _dio = Dio(BaseOptions(
      baseUrl: defaultBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ));
  }

  Future<List<dynamic>> getHotApps({int limit = 20}) async {
    final resp = await _dio.get('/api/apps/hot', queryParameters: {'limit': limit});
    return resp.data['data'] ?? [];
  }

  Future<List<dynamic>> getLatestApps({int limit = 20}) async {
    final resp = await _dio.get('/api/apps/latest', queryParameters: {'limit': limit});
    return resp.data['data'] ?? [];
  }

  Future<Map<String, dynamic>> getAppDetail(String uid) async {
    final resp = await _dio.get('/api/apps/$uid');
    return resp.data['data'] ?? {};
  }

  Future<Map<String, dynamic>> getRanking({
    String type = 'all_time',
    int page = 1,
    int size = 20,
  }) async {
    final resp = await _dio.get('/api/apps/ranking', queryParameters: {
      'type': type,
      'page': page,
      'size': size,
    });
    return resp.data['data'] ?? {};
  }

  Future<List<dynamic>> searchApps(String query) async {
    final resp = await _dio.get('/api/apps/search', queryParameters: {'q': query});
    return resp.data['data'] ?? [];
  }

  Future<void> recordView(String uid) async {
    try {
      await _dio.post('/api/apps/view', data: {'uid': uid});
    } catch (_) {}
  }

  Future<void> recordDownload(String uid, String platform) async {
    try {
      await _dio.post('/api/apps/download', data: {
        'uid': uid,
        'platform': platform,
      });
    } catch (_) {}
  }

  Future<void> reportIssue({
    required String appUid,
    required String title,
    required String description,
  }) async {
    await _dio.post('/api/apps/report', data: {
      'app_uid': appUid,
      'issue_type': 'user_report',
      'title': title,
      'description': description,
    });
  }

  Future<List<dynamic>> getCollections() async {
    try {
      final resp = await _dio.get('/api/collections');
      return resp.data['data'] ?? [];
    } catch (_) {
      return [];
    }
  }

  Future<List<dynamic>> getIssues({String? appUid, String? status}) async {
    final params = <String, dynamic>{};
    if (appUid != null) params['app_uid'] = appUid;
    if (status != null) params['status'] = status;
    final resp = await _dio.get('/api/issues', queryParameters: params);
    return resp.data['data']['issues'] ?? [];
  }
}
