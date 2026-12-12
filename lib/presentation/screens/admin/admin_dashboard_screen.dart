import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../presentation/providers/admin_providers.dart';
import '../../../presentation/providers/campaign_providers.dart';
import '../../../presentation/providers/donation_providers.dart';
import '../../../widgets/stat_card.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignsAsync = ref.watch(campaignsProvider);
    final donationsAsync = ref.watch(allDonationsProvider);
    final usersAsync = ref.watch(usersProvider);

    final campaignCount = campaignsAsync.asData?.value.length ?? 0;
    final donationCount = donationsAsync.asData?.value.length ?? 0;
    final userCount = usersAsync.asData?.value.length ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Total donors',
                  value: userCount.toString(),
                  icon: Icons.people,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Donations',
                  value: donationCount.toString(),
                  icon: Icons.receipt_long,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StatCard(
            label: 'Active campaigns',
            value: campaignCount.toString(),
            icon: Icons.campaign,
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.campaign),
            title: const Text('Manage campaigns'),
            onTap: () => context.push(AppRoutes.manageCampaigns),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Manage donations'),
            onTap: () => context.push(AppRoutes.manageDonations),
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Manage users'),
            onTap: () => context.push(AppRoutes.manageUsers),
          ),
        ],
      ),
    );
  }
}
