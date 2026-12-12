import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../models/campaign.dart';
import '../../../presentation/providers/campaign_providers.dart';
import '../../../widgets/campaign_card.dart';
import '../../../widgets/section_header.dart';
import '../../../widgets/loading_state.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/error_state.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredCampaignsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Causes'),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.notifications),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(featuredCampaignsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _QuickActionsRow(),
            const SizedBox(height: 16),
            SectionHeader(
              title: 'Featured campaigns',
              actionLabel: 'View all',
              onAction: () => context.go(AppRoutes.campaignList),
            ),
            featured.when(
              data: (items) => _CampaignList(items: items),
              loading: () => const LoadingState(),
              error: (error, _) => ErrorState(message: error.toString()),
            ),
            const SizedBox(height: 16),
            SectionHeader(title: 'Impact stories'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Your donations have funded 120+ surgeries this year.'),
                    SizedBox(height: 8),
                    Text('Read the full story in campaign updates.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _QuickAction(
          icon: Icons.favorite_border,
          label: 'Favorites',
          onTap: () => context.push(AppRoutes.favorites),
        ),
        const SizedBox(width: 12),
        _QuickAction(
          icon: Icons.support_agent,
          label: 'Support',
          onTap: () => context.push(AppRoutes.support),
        ),
        const SizedBox(width: 12),
        _QuickAction(
          icon: Icons.info_outline,
          label: 'About',
          onTap: () => context.push(AppRoutes.about),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 8),
                Text(label),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CampaignList extends StatelessWidget {
  final List<Campaign> items;

  const _CampaignList({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const EmptyState(
        title: 'No featured campaigns yet',
        subtitle: 'Check back soon for curated causes.',
      );
    }
    return Column(
      children: items
          .take(3)
          .map((campaign) => CampaignCard(
                campaign: campaign,
                onTap: () => context.push('/campaigns/${campaign.id}'),
              ))
          .toList(),
    );
  }
}
