import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LocaleService extends GetxService {
  static const List<Map<String, String>> supportedLocales = [
    {'code': 'en', 'name': 'English'},
    {'code': 'zh_CN', 'name': '简体中文'},
    {'code': 'zh_TW', 'name': '繁體中文'},
    {'code': 'ja', 'name': '日本語'},
  ];

  Rx<String> currentLocale = 'en'.obs;

  @override
  void onInit() {
    super.onInit();
    currentLocale.value = _detectSystemLocale();
  }

  String _detectSystemLocale() {
    final systemLocale = ui.PlatformDispatcher.instance.locale;
    final fullCode = '${systemLocale.languageCode}_${systemLocale.countryCode}';

    const exactMatches = ['zh_CN', 'zh_TW'];
    if (exactMatches.contains(fullCode)) return fullCode;

    final langMatch = supportedLocales
        .where((l) => l['code']!.startsWith(systemLocale.languageCode));
    if (langMatch.isNotEmpty) return langMatch.first['code']!;

    return 'en';
  }

  void setLocale(String localeCode) {
    currentLocale.value = localeCode;
    Get.updateLocale(_toLocale(localeCode));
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

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en': {
          'app_name': 'CHOKAPP',
          'hot_apps': 'Hot Apps',
          'latest_apps': 'Latest Apps',
          'recommended': 'Recommended',
          'collections': 'Collections',
          'ranking': 'Ranking',
          'settings': 'Settings',
          'download': 'Download',
          'report_issue': 'Report Issue',
          'view_details': 'View Details',
          'search': 'Search',
          'no_data': 'No data available',
          'loading': 'Loading...',
          'most_downloaded': 'Most Downloaded',
          'most_viewed': 'Most Viewed',
          'weekly': 'Weekly',
          'monthly': 'Monthly',
          'all_time': 'All Time',
          'website': 'Website',
          'license': 'License',
          'categories': 'Categories',
          'platforms': 'Platforms',
          'screenshots': 'Screenshots',
          'description': 'Description',
          'version': 'Version',
          'tags': 'Tags',
          'info': 'Information',
          'actions': 'Actions',
          'issue_title': 'Issue Title',
          'issue_description': 'Describe the issue...',
          'submit': 'Submit',
          'cancel': 'Cancel',
          'language': 'Language',
          'theme': 'Theme',
          'theme_light': 'Light',
          'theme_dark': 'Dark',
          'theme_system': 'System',
          'accent_color': 'Accent Color',
          'about': 'About',
          'data_sync': 'Data Sync',
          'cache_clear': 'Clear Cache',
          'retry': 'Retry',
          'error_loading': 'Error loading data',
        },
        'zh_CN': {
          'app_name': 'CHOKAPP',
          'hot_apps': '热门应用',
          'latest_apps': '最新应用',
          'recommended': '推荐',
          'collections': '合集',
          'ranking': '排行榜',
          'settings': '设置',
          'download': '下载',
          'report_issue': '问题反馈',
          'view_details': '查看详情',
          'search': '搜索',
          'no_data': '暂无数据',
          'loading': '加载中...',
          'most_downloaded': '下载最多',
          'most_viewed': '浏览最多',
          'weekly': '周榜',
          'monthly': '月榜',
          'all_time': '总榜',
          'website': '官方网站',
          'license': '开源协议',
          'categories': '分类',
          'platforms': '平台',
          'screenshots': '截图',
          'description': '详细介绍',
          'version': '版本',
          'tags': '标签',
          'info': '信息',
          'actions': '操作',
          'issue_title': '问题标题',
          'issue_description': '描述问题...',
          'submit': '提交',
          'cancel': '取消',
          'language': '语言',
          'theme': '主题',
          'theme_light': '浅色',
          'theme_dark': '深色',
          'theme_system': '跟随系统',
          'accent_color': '主题色',
          'about': '关于',
          'data_sync': '数据同步',
          'cache_clear': '清除缓存',
          'retry': '重试',
          'error_loading': '加载失败',
        },
        'zh_TW': {
          'app_name': 'CHOKAPP',
          'hot_apps': '熱門應用',
          'latest_apps': '最新應用',
          'recommended': '推薦',
          'collections': '合集',
          'ranking': '排行榜',
          'settings': '設定',
          'download': '下載',
          'report_issue': '問題回饋',
          'view_details': '查看詳情',
          'search': '搜尋',
          'no_data': '暫無資料',
          'loading': '載入中...',
          'most_downloaded': '下載最多',
          'most_viewed': '瀏覽最多',
          'weekly': '週榜',
          'monthly': '月榜',
          'all_time': '總榜',
          'website': '官方網站',
          'license': '開源協議',
          'categories': '分類',
          'platforms': '平台',
          'screenshots': '截圖',
          'description': '詳細介紹',
          'version': '版本',
          'tags': '標籤',
          'info': '資訊',
          'actions': '操作',
          'issue_title': '問題標題',
          'issue_description': '描述問題...',
          'submit': '提交',
          'cancel': '取消',
          'language': '語言',
          'theme': '主題',
          'theme_light': '淺色',
          'theme_dark': '深色',
          'theme_system': '跟隨系統',
          'accent_color': '主題色',
          'about': '關於',
          'data_sync': '資料同步',
          'cache_clear': '清除快取',
          'retry': '重試',
          'error_loading': '載入失敗',
        },
        'ja': {
          'app_name': 'CHOKAPP',
          'hot_apps': '人気アプリ',
          'latest_apps': '最新アプリ',
          'recommended': 'おすすめ',
          'collections': 'コレクション',
          'ranking': 'ランキング',
          'settings': '設定',
          'download': 'ダウンロード',
          'report_issue': '問題報告',
          'view_details': '詳細を見る',
          'search': '検索',
          'no_data': 'データなし',
          'loading': '読み込み中...',
          'most_downloaded': 'ダウンロード数',
          'most_viewed': '閲覧数',
          'weekly': '週間',
          'monthly': '月間',
          'all_time': '全体',
          'website': 'ウェブサイト',
          'license': 'ライセンス',
          'categories': 'カテゴリ',
          'platforms': 'プラットフォーム',
          'screenshots': 'スクリーンショット',
          'description': '説明',
          'version': 'バージョン',
          'tags': 'タグ',
          'info': '情報',
          'actions': 'アクション',
          'issue_title': '問題タイトル',
          'issue_description': '問題を説明...',
          'submit': '送信',
          'cancel': 'キャンセル',
          'language': '言語',
          'theme': 'テーマ',
          'theme_light': 'ライト',
          'theme_dark': 'ダーク',
          'theme_system': 'システム',
          'accent_color': 'アクセントカラー',
          'about': 'について',
          'data_sync': 'データ同期',
          'cache_clear': 'キャッシュクリア',
          'retry': 'リトライ',
          'error_loading': '読み込みエラー',
        },
      };
}
