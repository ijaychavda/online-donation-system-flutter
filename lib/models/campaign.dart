import 'package:cloud_firestore/cloud_firestore.dart';

enum CampaignStatus { active, completed, pending, rejected }

enum CampaignCategory {
  education,
  health,
  disaster,
  animal,
  community,
  environment,
  other,
}

class Campaign {
  final String id;
  final String title;
  final String shortDescription;
  final String fullDescription;
  final CampaignCategory category;
  final double targetAmount;
  final double raisedAmount;
  final int donorCount;
  final DateTime startDate;
  final DateTime endDate;
  final String coverImage;
  final List<String> galleryImages;
  final String organizerName;
  final String organizerContact;
  final String beneficiaryName;
  final String beneficiaryStory;
  final String location;
  final List<String> documents;
  final CampaignStatus status;
  final bool featured;
  final bool urgent;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Campaign({
    required this.id,
    required this.title,
    required this.shortDescription,
    required this.fullDescription,
    required this.category,
    required this.targetAmount,
    required this.raisedAmount,
    required this.donorCount,
    required this.startDate,
    required this.endDate,
    required this.coverImage,
    required this.galleryImages,
    required this.organizerName,
    required this.organizerContact,
    required this.beneficiaryName,
    required this.beneficiaryStory,
    required this.location,
    required this.documents,
    required this.status,
    required this.featured,
    required this.urgent,
    required this.createdAt,
    required this.updatedAt,
  });

  double get progress => targetAmount == 0 ? 0 : (raisedAmount / targetAmount);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'shortDescription': shortDescription,
      'fullDescription': fullDescription,
      'category': category.name,
      'targetAmount': targetAmount,
      'raisedAmount': raisedAmount,
      'donorCount': donorCount,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'coverImage': coverImage,
      'galleryImages': galleryImages,
      'organizerName': organizerName,
      'organizerContact': organizerContact,
      'beneficiaryName': beneficiaryName,
      'beneficiaryStory': beneficiaryStory,
      'location': location,
      'documents': documents,
      'status': status.name,
      'featured': featured,
      'urgent': urgent,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory Campaign.fromJson(Map<String, dynamic> json) {
    return Campaign(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      shortDescription: json['shortDescription'] as String? ?? '',
      fullDescription: json['fullDescription'] as String? ?? '',
      category: _categoryFromString(json['category'] as String?),
      targetAmount: (json['targetAmount'] as num?)?.toDouble() ?? 0,
      raisedAmount: (json['raisedAmount'] as num?)?.toDouble() ?? 0,
      donorCount: (json['donorCount'] as num?)?.toInt() ?? 0,
      startDate: _toDateTime(json['startDate']),
      endDate: _toDateTime(json['endDate']),
      coverImage: json['coverImage'] as String? ?? '',
      galleryImages: List<String>.from(json['galleryImages'] ?? const []),
      organizerName: json['organizerName'] as String? ?? '',
      organizerContact: json['organizerContact'] as String? ?? '',
      beneficiaryName: json['beneficiaryName'] as String? ?? '',
      beneficiaryStory: json['beneficiaryStory'] as String? ?? '',
      location: json['location'] as String? ?? '',
      documents: List<String>.from(json['documents'] ?? const []),
      status: _statusFromString(json['status'] as String?),
      featured: json['featured'] as bool? ?? false,
      urgent: json['urgent'] as bool? ?? false,
      createdAt: _toDateTime(json['createdAt']),
      updatedAt: _toDateTime(json['updatedAt']),
    );
  }
}

CampaignCategory _categoryFromString(String? value) {
  return CampaignCategory.values.firstWhere(
    (e) => e.name == value,
    orElse: () => CampaignCategory.other,
  );
}

CampaignStatus _statusFromString(String? value) {
  return CampaignStatus.values.firstWhere(
    (e) => e.name == value,
    orElse: () => CampaignStatus.pending,
  );
}

DateTime _toDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
