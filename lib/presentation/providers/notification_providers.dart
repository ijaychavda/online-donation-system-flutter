import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/providers.dart';
import '../../models/app_notification.dart';

final notificationsProvider = StreamProvider.family<List<AppNotification>, String>((ref, userId) {
  return ref.watch(notificationRepositoryProvider).watchNotifications(userId);
});
