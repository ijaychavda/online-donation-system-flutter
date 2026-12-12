import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../presentation/providers/admin_providers.dart';
import '../../../widgets/loading_state.dart';
import '../../../widgets/error_state.dart';

class ManageUsersScreen extends ConsumerWidget {
  const ManageUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(usersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Users')),
      body: usersAsync.when(
        data: (items) {
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final user = items[index];
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(user.fullName),
                subtitle: Text(user.email),
                trailing: Text(user.role.name),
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
