class BannerItem {
  final String id;
  final String title;
  final String imageUrl;
  final String? actionUrl;
  final bool active;

  const BannerItem({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.actionUrl,
    required this.active,
  });

  factory BannerItem.fromJson(Map<String, dynamic> json) {
    return BannerItem(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      actionUrl: json['actionUrl'] as String?,
      active: json['active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imageUrl': imageUrl,
      'actionUrl': actionUrl,
      'active': active,
    };
  }
}
