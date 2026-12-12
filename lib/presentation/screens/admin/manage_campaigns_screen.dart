import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../presentation/providers/campaign_providers.dart';
import '../../../widgets/loading_state.dart';
import '../../../widgets/error_state.dart';
import '../../../core/constants/app_routes.dart';

class ManageCampaignsScreen extends ConsumerWidget {
  const ManageCampaignsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignsAsync = ref.watch(campaignsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Campaigns')),
      body: campaignsAsync.when(
        data: (items) {
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final campaign = items[index];
              return ListTile(
                title: Text(campaign.title),
                subtitle: Text(campaign.status.name),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => context.push(AppRoutes.editCampaign, extra: campaign),
                ),
              );
            },
          );
        },
        loading: () => const LoadingState(),
        error: (error, _) => ErrorState(message: error.toString()),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.editCampaign),
        child: const Icon(Icons.add),
      ),
    );
  }
}
