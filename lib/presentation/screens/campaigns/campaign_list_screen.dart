import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/campaign.dart';
import '../../../presentation/providers/campaign_providers.dart';
import '../../../widgets/campaign_card.dart';
import '../../../widgets/loading_state.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/error_state.dart';

class CampaignListScreen extends ConsumerWidget {
  const CampaignListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignsAsync = ref.watch(campaignsProvider);
    final filter = ref.watch(campaignFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Campaigns'),
        actions: [
          IconButton(
            onPressed: () => _showFilterSheet(context, ref, filter),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search campaigns',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                ref.read(campaignFilterProvider.notifier).state =
                    filter.copyWith(query: value);
              },
            ),
          ),
          Expanded(
            child: campaignsAsync.when(
              data: (items) {
                final filtered = _applyFilter(items, filter);
                if (filtered.isEmpty) {
                  return const EmptyState(
                    title: 'No campaigns found',
                    subtitle: 'Try adjusting your search or filters.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final campaign = filtered[index];
                    return CampaignCard(
                      campaign: campaign,
                      onTap: () => context.push('/campaigns/${campaign.id}'),
                    );
                  },
                );
              },
              loading: () => const LoadingState(),
              error: (error, _) => ErrorState(message: error.toString()),
            ),
          ),
        ],
      ),
    );
  }

  List<Campaign> _applyFilter(List<Campaign> campaigns, CampaignFilter filter) {
    return campaigns.where((campaign) {
      final matchesQuery = filter.query.isEmpty ||
          campaign.title.toLowerCase().contains(filter.query.toLowerCase()) ||
          campaign.shortDescription
              .toLowerCase()
              .contains(filter.query.toLowerCase());
      final matchesCategory =
          filter.category == null || campaign.category == filter.category;
      final matchesUrgent = filter.urgent == null || campaign.urgent == filter.urgent;
      final matchesStatus =
          filter.status == null || campaign.status == filter.status;
      return matchesQuery && matchesCategory && matchesUrgent && matchesStatus;
    }).toList();
  }

  void _showFilterSheet(
    BuildContext context,
    WidgetRef ref,
    CampaignFilter filter,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            runSpacing: 12,
            children: [
              const Text('Filter campaigns', style: TextStyle(fontSize: 18)),
              DropdownButtonFormField<CampaignCategory>(
                value: filter.category,
                hint: const Text('Category'),
                items: [
                  for (final category in CampaignCategory.values)
                    DropdownMenuItem(value: category, child: Text(category.name)),
                ],
                onChanged: (value) {
                  ref.read(campaignFilterProvider.notifier).state =
                      filter.copyWith(category: value);
                },
              ),
              DropdownButtonFormField<CampaignStatus>(
                value: filter.status,
                hint: const Text('Status'),
                items: [
                  for (final status in CampaignStatus.values)
                    DropdownMenuItem(value: status, child: Text(status.name)),
                ],
                onChanged: (value) {
                  ref.read(campaignFilterProvider.notifier).state =
                      filter.copyWith(status: value);
                },
              ),
              SwitchListTile(
                value: filter.urgent ?? false,
                onChanged: (value) {
                  ref.read(campaignFilterProvider.notifier).state =
                      filter.copyWith(urgent: value);
                },
                title: const Text('Urgent only'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Apply'),
              ),
            ],
          ),
        );
      },
    );
  }
}
