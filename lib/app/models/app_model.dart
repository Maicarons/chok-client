class AppModel {
  final String uid;
  final Map<String, String> names;
  final String logo;
  final String? latestVersionUrl;
  final Map<String, String> summaries;
  final Map<String, String>? descriptions;
  final String? website;
  final String? license;
  final List<String> categories;
  final Map<String, List<String>> downloads;
  final List<String>? tags;
  final List<String>? screenshots;
  final String? createdAt;
  final String? updatedAt;

  // Dynamic fields
  final int viewCount;
  final int downloadCount;
  final bool isRecommended;

  AppModel({
    required this.uid,
    required this.names,
    required this.logo,
    this.latestVersionUrl,
    required this.summaries,
    this.descriptions,
    this.website,
    this.license,
    required this.categories,
    required this.downloads,
    this.tags,
    this.screenshots,
    this.createdAt,
    this.updatedAt,
    this.viewCount = 0,
    this.downloadCount = 0,
    this.isRecommended = false,
  });

  factory AppModel.fromJson(Map<String, dynamic> json) {
    return AppModel(
      uid: json['uid'] ?? '',
      names: Map<String, String>.from(json['names'] ?? {}),
      logo: json['logo'] ?? '',
      latestVersionUrl: json['latest_version_url'],
      summaries: Map<String, String>.from(json['summaries'] ?? {}),
      descriptions: json['descriptions'] != null
          ? Map<String, String>.from(json['descriptions'])
          : null,
      website: json['website'],
      license: json['license'],
      categories: List<String>.from(json['categories'] ?? []),
      downloads: (json['downloads'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, List<String>.from(v)),
          ) ??
          {},
      tags:
          json['tags'] != null ? List<String>.from(json['tags']) : null,
      screenshots: json['screenshots'] != null
          ? List<String>.from(json['screenshots'])
          : null,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      viewCount: json['view_count'] ?? 0,
      downloadCount: json['download_count'] ?? 0,
      isRecommended: json['is_recommended'] ?? false,
    );
  }

  String name(String lang) => names[lang] ?? names['en'] ?? '';
  String summary(String lang) => summaries[lang] ?? summaries['en'] ?? '';
  String description(String lang) =>
      descriptions?[lang] ?? descriptions?['en'] ?? '';

  List<String> get platformNames => downloads.keys.toList();
  bool get hasDownload => downloads.isNotEmpty;
}
