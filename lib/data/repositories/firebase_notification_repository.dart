import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_collections.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../models/app_notification.dart';

class FirebaseNotificationRepository implements NotificationRepository {
  final FirebaseFirestore firestore;

  FirebaseNotificationRepository(this.firestore);

  @override
  Stream<List<AppNotification>> watchNotifications(String userId) {
    return firestore
        .collection(AppCollections.notifications)
        .doc(userId)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppNotification.fromJson(doc.data()))
              .toList(),
        );
  }

  @override
  Future<void> markRead(String userId, String notificationId) async {
    await firestore
        .collection(AppCollections.notifications)
        .doc(userId)
        .collection('items')
        .doc(notificationId)
        .update({'isRead': true});
  }
}
