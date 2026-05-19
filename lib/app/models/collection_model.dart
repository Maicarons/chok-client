class CollectionModel {
  final int id;
  final String name;
  final String description;
  final String? coverImage;
  final List<String> appUids;
  final int sortOrder;

  CollectionModel({
    required this.id,
    required this.name,
    required this.description,
    this.coverImage,
    required this.appUids,
    this.sortOrder = 0,
  });

  factory CollectionModel.fromJson(Map<String, dynamic> json) {
    return CollectionModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      coverImage: json['cover_image'],
      appUids: List<String>.from(json['app_uids'] ?? []),
      sortOrder: json['sort_order'] ?? 0,
    );
  }
}
