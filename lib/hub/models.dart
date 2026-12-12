enum HubRole { donor, admin }

extension HubRoleLabel on HubRole {
  String get label => this == HubRole.admin ? 'ADMIN' : 'USER';

  String get workspace =>
      this == HubRole.admin ? 'Admin workspace' : 'Donor workspace';
}

class HubUser {
  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final HubRole role;
  final String? bio;
  final String? avatarPath;
  final DateTime createdAt;

  const HubUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    required this.role,
    this.bio,
    this.avatarPath,
    required this.createdAt,
  });

  bool get isAdmin => role == HubRole.admin;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'DH';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return ('${parts.first[0]}${parts.last[0]}').toUpperCase();
  }

  factory HubUser.fromMap(Map<String, Object?> map) {
    return HubUser(
      id: map['id'] as String,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String?,
      role: (map['role'] as String?) == 'admin' ? HubRole.admin : HubRole.donor,
      bio: map['bio'] as String?,
      avatarPath: map['avatar_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'role': role == HubRole.admin ? 'admin' : 'donor',
      'bio': bio,
      'avatar_path': avatarPath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  HubUser copyWith({
    String? fullName,
    String? email,
    String? phone,
    HubRole? role,
    String? bio,
    String? avatarPath,
  }) {
    return HubUser(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      bio: bio ?? this.bio,
      avatarPath: avatarPath ?? this.avatarPath,
      createdAt: createdAt,
    );
  }
}

class HubCampaign {
  final String id;
  final String title;
  final String shortDescription;
  final String fullDescription;
  final String category;
  final String status;
  final String imageUrl;
  final double targetAmount;
  final double raisedAmount;
  final int donorCount;
  final bool featured;
  final String ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const HubCampaign({
    required this.id,
    required this.title,
    required this.shortDescription,
    required this.fullDescription,
    required this.category,
    required this.status,
    required this.imageUrl,
    required this.targetAmount,
    required this.raisedAmount,
    required this.donorCount,
    required this.featured,
    required this.ownerId,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == 'active';
  bool get isCompleted => status == 'completed';

  double get progress {
    if (targetAmount <= 0) return 0;
    return (raisedAmount / targetAmount).clamp(0.0, 1.0);
  }

  int get progressPercent => (progress * 100).round();

  factory HubCampaign.fromMap(Map<String, Object?> map) {
    return HubCampaign(
      id: map['id'] as String,
      title: map['title'] as String,
      shortDescription: map['short_description'] as String,
      fullDescription: (map['full_description'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Community',
      status: (map['status'] as String?) ?? 'active',
      imageUrl: (map['image_url'] as String?) ?? '',
      targetAmount: (map['target_amount'] as num?)?.toDouble() ?? 0,
      raisedAmount: (map['raised_amount'] as num?)?.toDouble() ?? 0,
      donorCount: (map['donor_count'] as num?)?.toInt() ?? 0,
      featured: ((map['is_featured'] as num?)?.toInt() ?? 0) == 1,
      ownerId: (map['owner_id'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'short_description': shortDescription,
      'full_description': fullDescription,
      'category': category,
      'status': status,
      'image_url': imageUrl,
      'target_amount': targetAmount,
      'raised_amount': raisedAmount,
      'donor_count': donorCount,
      'is_featured': featured ? 1 : 0,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  HubCampaign copyWith({
    String? title,
    String? shortDescription,
    String? fullDescription,
    String? category,
    String? status,
    String? imageUrl,
    double? targetAmount,
    double? raisedAmount,
    int? donorCount,
    bool? featured,
    String? ownerId,
    DateTime? updatedAt,
  }) {
    return HubCampaign(
      id: id,
      title: title ?? this.title,
      shortDescription: shortDescription ?? this.shortDescription,
      fullDescription: fullDescription ?? this.fullDescription,
      category: category ?? this.category,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      targetAmount: targetAmount ?? this.targetAmount,
      raisedAmount: raisedAmount ?? this.raisedAmount,
      donorCount: donorCount ?? this.donorCount,
      featured: featured ?? this.featured,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class HubDonation {
  final String id;
  final String campaignId;
  final String campaignTitle;
  final String userId;
  final String donorName;
  final String donorEmail;
  final double amount;
  final String method;
  final String status;
  final String reference;
  final String? message;
  final bool isAnonymous;
  final String? upiId;
  final String? merchantUpi;
  final String? accountHolder;
  final String? bankName;
  final String? accountNumber;
  final String? walletProvider;
  final String? qrToken;
  final String? channel;
  final DateTime createdAt;

  const HubDonation({
    required this.id,
    required this.campaignId,
    required this.campaignTitle,
    required this.userId,
    required this.donorName,
    required this.donorEmail,
    required this.amount,
    required this.method,
    required this.status,
    required this.reference,
    this.message,
    required this.isAnonymous,
    this.upiId,
    this.merchantUpi,
    this.accountHolder,
    this.bankName,
    this.accountNumber,
    this.walletProvider,
    this.qrToken,
    this.channel,
    required this.createdAt,
  });

  String get displayDonor => isAnonymous ? 'Anonymous' : donorName;

  factory HubDonation.fromMap(Map<String, Object?> map) {
    return HubDonation(
      id: map['id'] as String,
      campaignId: map['campaign_id'] as String,
      campaignTitle: map['campaign_title'] as String,
      userId: map['user_id'] as String,
      donorName: map['donor_name'] as String,
      donorEmail: map['donor_email'] as String,
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      method: map['method'] as String,
      status: (map['status'] as String?) ?? 'success',
      reference: (map['reference'] as String?) ?? '',
      message: map['message'] as String?,
      isAnonymous: ((map['is_anonymous'] as num?)?.toInt() ?? 0) == 1,
      upiId: map['upi_id'] as String?,
      merchantUpi: map['merchant_upi'] as String?,
      accountHolder: map['account_holder'] as String?,
      bankName: map['bank_name'] as String?,
      accountNumber: map['account_number'] as String?,
      walletProvider: map['wallet_provider'] as String?,
      qrToken: map['qr_token'] as String?,
      channel: map['channel'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'campaign_id': campaignId,
      'campaign_title': campaignTitle,
      'user_id': userId,
      'donor_name': donorName,
      'donor_email': donorEmail,
      'amount': amount,
      'method': method,
      'status': status,
      'reference': reference,
      'message': message,
      'is_anonymous': isAnonymous ? 1 : 0,
      'upi_id': upiId,
      'merchant_upi': merchantUpi,
      'account_holder': accountHolder,
      'bank_name': bankName,
      'account_number': accountNumber,
      'wallet_provider': walletProvider,
      'qr_token': qrToken,
      'channel': channel,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class HubPaymentMethod {
  final String id;
  final String label;
  final bool enabled;
  final int sortOrder;
  final String? merchantUpiId;
  final String? accountHolder;
  final String? bankName;
  final String? accountNumber;

  const HubPaymentMethod({
    required this.id,
    required this.label,
    required this.enabled,
    required this.sortOrder,
    this.merchantUpiId,
    this.accountHolder,
    this.bankName,
    this.accountNumber,
  });

  String get description {
    switch (id) {
      case 'upi':
        return 'Pay directly from any UPI app using the merchant UPI ID.';
      case 'scan':
        return 'Scan the secure UPI QR from any payment app.';
      case 'card':
        return 'Use a debit or credit card for this contribution.';
      case 'netbanking':
        return 'Choose a bank and complete the contribution securely.';
      case 'wallet':
        return 'Use a supported wallet such as Amazon Pay.';
      default:
        return 'Payment option for donors.';
    }
  }

  factory HubPaymentMethod.fromMap(Map<String, Object?> map) {
    return HubPaymentMethod(
      id: map['id'] as String,
      label: map['label'] as String,
      enabled: ((map['enabled'] as num?)?.toInt() ?? 1) == 1,
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      merchantUpiId: map['merchant_upi_id'] as String?,
      accountHolder: map['account_holder'] as String?,
      bankName: map['bank_name'] as String?,
      accountNumber: map['account_number'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'label': label,
      'enabled': enabled ? 1 : 0,
      'sort_order': sortOrder,
      'merchant_upi_id': merchantUpiId,
      'account_holder': accountHolder,
      'bank_name': bankName,
      'account_number': accountNumber,
    };
  }

  HubPaymentMethod copyWith({
    String? label,
    bool? enabled,
    int? sortOrder,
    String? merchantUpiId,
    String? accountHolder,
    String? bankName,
    String? accountNumber,
  }) {
    return HubPaymentMethod(
      id: id,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      sortOrder: sortOrder ?? this.sortOrder,
      merchantUpiId: merchantUpiId ?? this.merchantUpiId,
      accountHolder: accountHolder ?? this.accountHolder,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
    );
  }
}

class HubCommunityPost {
  final int id;
  final String title;
  final String body;

  const HubCommunityPost({
    required this.id,
    required this.title,
    required this.body,
  });
}

class DonationDraft {
  final HubCampaign campaign;
  final double amount;
  final String method;
  final String? message;
  final bool isAnonymous;
  final String? upiId;
  final String? merchantUpi;
  final String? accountHolder;
  final String? bankName;
  final String? accountNumber;
  final String? walletProvider;
  final String? qrToken;
  final String? channel;
  final String? reference;

  const DonationDraft({
    required this.campaign,
    required this.amount,
    required this.method,
    this.message,
    required this.isAnonymous,
    this.upiId,
    this.merchantUpi,
    this.accountHolder,
    this.bankName,
    this.accountNumber,
    this.walletProvider,
    this.qrToken,
    this.channel,
    this.reference,
  });
}

String hubMethodLabel(String method) {
  switch (method) {
    case 'upi':
      return 'UPI';
    case 'scan':
      return 'Scan & Pay';
    case 'card':
      return 'Card';
    case 'netbanking':
      return 'Net Banking';
    case 'wallet':
      return 'Wallet';
    default:
      return method;
  }
}
