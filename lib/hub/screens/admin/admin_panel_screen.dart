import 'package:flutter/material.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../models.dart';
import '../../services/hub_store.dart';
import '../campaigns/campaign_form_screen.dart';
import '../campaigns/campaigns_screen.dart';
import '../../widgets/hub_admin_user_card.dart';
import '../../widgets/hub_common.dart';
import '../../widgets/hub_drawer.dart';
import 'admin_user_form_screen.dart';
import 'admin_users_screen.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    final current = store.currentUser;
    if (current == null || !current.isAdmin) {
      return Scaffold(
        appBar: const HubPageAppBar(title: 'Admin panel', showMenu: false),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: HubEmptyPanel(
            icon: Icons.lock_outline_rounded,
            title: 'Admin access required',
            message: 'Only an admin can open the control center.',
            action: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Go back'),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      drawer: const HubDrawer(current: 'Admin panel'),
      appBar: HubPageAppBar(
        title: 'Admin panel',
        actions: [
          IconButton(
            tooltip: 'Refresh admin workspace',
            onPressed:
                store.isRefreshing ? null : () => store.refreshWorkspace(),
            icon: const Icon(Icons.refresh_rounded, size: 25),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 105),
        children: [
          Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              gradient: HubColors.heroGradient,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: HubColors.goldAlpha(0.16)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ADMINISTRATION',
                  style: TextStyle(
                    color: HubColors.primary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.7,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Control center',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 9),
                const Text(
                  'A smoother admin workspace for users, campaigns, payment methods, and donation oversight.',
                  style: TextStyle(
                    color: HubColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: width,
                    child: HubMetricCard(
                      value: '${store.users.length}',
                      label: 'Users',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: HubMetricCard(
                      value: '${store.campaigns.length}',
                      label: 'Campaigns',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: HubMetricCard(
                      value: '${store.donations.length}',
                      label: 'Donations',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: HubMetricCard(
                      value: HubFormat.inr(store.totalRaised),
                      label: 'Raised',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          HubFrostedPanel(
            padding: const EdgeInsets.all(19),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'User administration',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 9),
                const Text(
                  'Create, edit, delete, and reassign roles for admin or donor accounts directly from the admin area.',
                  style: TextStyle(
                    color: HubColors.textSecondary,
                    fontSize: 13.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 17),
                HubPrimaryButton(
                  label: 'Add user',
                  icon: Icons.person_add_alt_1_rounded,
                  onPressed: () => Navigator.of(context).push(
                    hubRoute(const AdminUserFormScreen()),
                  ),
                ),
                const SizedBox(height: 10),
                HubPrimaryButton(
                  label: 'Open Manage Users',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () => Navigator.of(context).push(
                    hubRoute(const AdminUsersScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          HubFrostedPanel(
            padding: const EdgeInsets.all(19),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Campaign oversight',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 9),
                const Text(
                  'Create campaigns, update funding goals, feature causes, and keep every program current.',
                  style: TextStyle(
                    color: HubColors.textSecondary,
                    fontSize: 13.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 17),
                HubPrimaryButton(
                  label: 'New campaign',
                  icon: Icons.add_rounded,
                  onPressed: () => Navigator.of(context).push(
                    hubRoute(const CampaignFormScreen()),
                  ),
                ),
                const SizedBox(height: 10),
                HubPrimaryButton(
                  label: 'Manage campaigns',
                  icon: Icons.campaign_rounded,
                  onPressed: () => Navigator.of(context).push(
                    hubRoute(const CampaignsScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'User CRUD',
            style: TextStyle(
              color: HubColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 12),
          ...store.users.map(
            (user) => Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: HubAdminUserCard(
                user: user,
                isCurrent: user.id == current.id,
                onEdit: () => Navigator.of(context).push(
                  hubRoute(AdminUserFormScreen(existing: user)),
                ),
                onDelete: user.id == current.id
                    ? null
                    : () => _deleteUser(context, store, user),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteUser(
    BuildContext context,
    HubStore store,
    HubUser user,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete user?'),
        content: Text(
          'Delete ${user.fullName}, their donation history, and reassign owned campaigns to the logged-in admin?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: HubColors.coral),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final error = await store.deleteManagedUser(user);
    if (!context.mounted) return;
    showHubSnack(
      context,
      error ?? 'User deleted',
      error: error != null,
    );
  }
}
