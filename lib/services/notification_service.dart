import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_collections.dart';

class NotificationService {
  final FirebaseMessaging messaging;
  final FirebaseFirestore firestore;

  NotificationService({required this.messaging, required this.firestore});

  Future<void> requestPermission() async {
    await messaging.requestPermission();
  }

  Future<void> saveDeviceToken(String userId) async {
    final token = await messaging.getToken();
    if (token == null) return;
    await firestore
        .collection(AppCollections.deviceTokens)
        .doc(userId)
        .set({'token': token, 'updatedAt': Timestamp.now()}, SetOptions(merge: true));
  }
}
