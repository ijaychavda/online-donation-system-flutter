import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../presentation/providers/campaign_providers.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/loading_state.dart';
import '../../../widgets/error_state.dart';
import '../../../widgets/primary_button.dart';
import '../../../core/constants/app_routes.dart';

class CampaignDetailScreen extends ConsumerWidget {
  final String campaignId;

  const CampaignDetailScreen({super.key, required this.campaignId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignAsync = ref.watch(campaignByIdProvider(campaignId));
    final updatesAsync = ref.watch(campaignUpdatesProvider(campaignId));

    return Scaffold(
      appBar: AppBar(title: const Text('Campaign Details')),
      body: campaignAsync.when(
        data: (campaign) {
          if (campaign == null) {
            return const ErrorState(message: 'Campaign not found');
          }
          final progress = campaign.progress.clamp(0, 1).toDouble();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(campaign.title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(campaign.fullDescription),
              const SizedBox(height: 16),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 8),
              Text(
                '${Formatters.currency(campaign.raisedAmount)} raised of ${Formatters.currency(campaign.targetAmount)}',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Chip(label: Text(campaign.category.name)),
                  const SizedBox(width: 8),
                  if (campaign.urgent)
                    const Chip(
                      label: Text('Urgent'),
                      backgroundColor: Color(0xFFFFE4E4),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Beneficiary', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(campaign.beneficiaryName),
              const SizedBox(height: 8),
              Text(campaign.beneficiaryStory),
              const SizedBox(height: 16),
              Text('Campaign updates',
                  style: Theme.of(context).textTheme.titleMedium),
              updatesAsync.when(
                data: (updates) {
                  if (updates.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('No updates yet.'),
                    );
                  }
                  return Column(
                    children: updates
                        .map(
                          (update) => ListTile(
                            title: Text(update.title),
                            subtitle: Text(update.description),
                          ),
                        )
                        .toList(),
                  );
                },
                loading: () => const LoadingState(),
                error: (error, _) => ErrorState(message: error.toString()),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Donate now',
                onPressed: () => context.push('/donate/${campaign.id}'),
              ),
            ],
          );
        },
        loading: () => const LoadingState(),
        error: (error, _) => ErrorState(message: error.toString()),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.favorites),
        child: const Icon(Icons.favorite_border),
      ),
    );
  }
}
