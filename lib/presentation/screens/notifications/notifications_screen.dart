import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../presentation/providers/notification_providers.dart';
import '../../../widgets/loading_state.dart';
import '../../../widgets/error_state.dart';
import '../../../widgets/empty_state.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider).value;
    if (auth == null) {
      return const Scaffold(body: Center(child: Text('Login to view notifications')));
    }
    final notificationsAsync = ref.watch(notificationsProvider(auth.uid));

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notificationsAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              title: 'No notifications',
              subtitle: 'We will notify you about updates and receipts here.',
            );
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final notification = items[index];
              return ListTile(
                leading: Icon(
                  notification.isRead ? Icons.notifications_none : Icons.notifications,
                ),
                title: Text(notification.title),
                subtitle: Text(notification.body),
              );
            },
          );
        },
        loading: () => const LoadingState(),
        error: (error, _) => ErrorState(message: error.toString()),
      ),
    );
  }
}
