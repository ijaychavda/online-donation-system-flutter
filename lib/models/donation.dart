import 'package:cloud_firestore/cloud_firestore.dart';

enum PaymentStatus { success, failed, pending }

enum PaymentMethod { razorpay, upi, card, netbanking, wallet }

class Donation {
  final String donationId;
  final String userId;
  final String campaignId;
  final String donorName;
  final String donorEmail;
  final String? donorPhone;
  final double amount;
  final String currency;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String transactionId;
  final bool isAnonymous;
  final String? donorMessage;
  final String receiptNumber;
  final DateTime donatedAt;

  const Donation({
    required this.donationId,
    required this.userId,
    required this.campaignId,
    required this.donorName,
    required this.donorEmail,
    this.donorPhone,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.transactionId,
    required this.isAnonymous,
    this.donorMessage,
    required this.receiptNumber,
    required this.donatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'donationId': donationId,
      'userId': userId,
      'campaignId': campaignId,
      'donorName': donorName,
      'donorEmail': donorEmail,
      'donorPhone': donorPhone,
      'amount': amount,
      'currency': currency,
      'paymentMethod': paymentMethod.name,
      'paymentStatus': paymentStatus.name,
      'transactionId': transactionId,
      'isAnonymous': isAnonymous,
      'donorMessage': donorMessage,
      'receiptNumber': receiptNumber,
      'donatedAt': Timestamp.fromDate(donatedAt),
    };
  }

  factory Donation.fromJson(Map<String, dynamic> json) {
    return Donation(
      donationId: json['donationId'] as String,
      userId: json['userId'] as String,
      campaignId: json['campaignId'] as String,
      donorName: json['donorName'] as String? ?? '',
      donorEmail: json['donorEmail'] as String? ?? '',
      donorPhone: json['donorPhone'] as String?,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'INR',
      paymentMethod: _methodFromString(json['paymentMethod'] as String?),
      paymentStatus: _statusFromString(json['paymentStatus'] as String?),
      transactionId: json['transactionId'] as String? ?? '',
      isAnonymous: json['isAnonymous'] as bool? ?? false,
      donorMessage: json['donorMessage'] as String?,
      receiptNumber: json['receiptNumber'] as String? ?? '',
      donatedAt: _toDateTime(json['donatedAt']),
    );
  }
}

PaymentMethod _methodFromString(String? value) {
  return PaymentMethod.values.firstWhere(
    (e) => e.name == value,
    orElse: () => PaymentMethod.razorpay,
  );
}

PaymentStatus _statusFromString(String? value) {
  return PaymentStatus.values.firstWhere(
    (e) => e.name == value,
    orElse: () => PaymentStatus.pending,
  );
}

DateTime _toDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
