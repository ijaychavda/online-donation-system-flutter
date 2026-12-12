import 'package:cloud_firestore/cloud_firestore.dart';

class CampaignUpdate {
  final String id;
  final String campaignId;
  final String title;
  final String description;
  final DateTime createdAt;

  const CampaignUpdate({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.description,
    required this.createdAt,
  });

  factory CampaignUpdate.fromJson(Map<String, dynamic> json) {
    return CampaignUpdate(
      id: json['id'] as String,
      campaignId: json['campaignId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      createdAt: _toDateTime(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'campaignId': campaignId,
      'title': title,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

DateTime _toDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
