import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/providers.dart';
import '../../../core/constants/app_routes.dart';
import '../../../presentation/providers/auth_providers.dart';
import '../../../widgets/profile_avatar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text('Loading profile...'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  ProfileAvatar(
                    initials: profile.fullName.isNotEmpty
                        ? profile.fullName.substring(0, 1)
                        : 'U',
                    imageUrl: profile.profileImage,
                    radius: 32,
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.fullName,
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(profile.email),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit profile'),
                onTap: () => context.push(AppRoutes.editProfile),
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Settings'),
                onTap: () => context.push(AppRoutes.settings),
              ),
              ListTile(
                leading: const Icon(Icons.help_outline),
                title: const Text('FAQ'),
                onTap: () => context.push(AppRoutes.faq),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Terms & Privacy'),
                onTap: () => context.push(AppRoutes.terms),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }
}
