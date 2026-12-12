import 'package:flutter/material.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../models.dart';
import '../../services/hub_store.dart';
import '../../widgets/hub_campaign_card.dart';
import '../../widgets/hub_common.dart';
import '../../widgets/hub_drawer.dart';
import '../campaigns/campaigns_screen.dart';
import '../campaigns/campaign_detail_screen.dart';
import '../admin/admin_panel_screen.dart';
import '../admin/admin_payment_history_screen.dart';
import '../admin/admin_payment_methods_screen.dart';
import '../admin/admin_users_screen.dart';
import '../donations/donation_history_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    final user = store.currentUser!;

    return Scaffold(
      drawer: const HubDrawer(current: 'Dashboard'),
      appBar: HubPageAppBar(
        title: 'Dashboard',
        actions: [
          IconButton(
            tooltip: 'Refresh workspace',
            onPressed:
                store.isRefreshing ? null : () => store.refreshWorkspace(),
            icon: store.isRefreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded, size: 25),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: HubColors.primary,
        backgroundColor: HubColors.cardRaised,
        onRefresh: store.refreshWorkspace,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
          children: [
            _DashboardHero(
              user: user,
              communityLive: store.communityLive,
              paymentMethods: store.activePaymentMethodCount,
            ),
            const SizedBox(height: 18),
            _MetricGrid(store: store),
            const SizedBox(height: 24),
            const HubSectionHeader(title: 'Quick actions'),
            const SizedBox(height: 12),
            _QuickActions(isAdmin: user.isAdmin),
            const SizedBox(height: 28),
            HubSectionHeader(
              title: 'Featured campaigns',
              subtitle: 'The causes getting the most attention right now.',
              trailing: TextButton(
                onPressed: () => Navigator.of(context).push(
                  hubRoute(const CampaignsScreen()),
                ),
                child: const Text('See all'),
              ),
            ),
            const SizedBox(height: 14),
            if (store.featuredCampaigns.isEmpty)
              const HubEmptyPanel(
                icon: Icons.campaign_outlined,
                title: 'No featured campaigns',
                message: 'Featured causes will appear here once they are live.',
              )
            else
              ...store.featuredCampaigns.map(
                (campaign) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: HubCampaignCard(
                    campaign: campaign,
                    onTap: () => Navigator.of(context).push(
                      hubRoute(
                        CampaignDetailScreen(campaignId: campaign.id),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            _CommunitySection(store: store),
          ],
        ),
      ),
    );
  }
}

class _DashboardHero extends StatelessWidget {
  final HubUser user;
  final bool communityLive;
  final int paymentMethods;

  const _DashboardHero({
    required this.user,
    required this.communityLive,
    required this.paymentMethods,
  });

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final salutation = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Container(
      padding: const EdgeInsets.fromLTRB(23, 22, 23, 23),
      decoration: BoxDecoration(
        gradient: HubColors.heroGradient,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: HubColors.goldAlpha(0.17)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: HubColors.primary.withValues(alpha: 0.05),
            blurRadius: 40,
            spreadRadius: -6,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -52,
            top: -68,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: HubColors.goldAlpha(0.09),
                  width: 1,
                ),
              ),
            ),
          ),
          Positioned(
            right: -12,
            top: -28,
            child: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    HubColors.primary.withValues(alpha: 0.14),
                    HubColors.primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: -28,
            bottom: -44,
            child: Icon(
              Icons.volunteer_activism_rounded,
              size: 156,
              color: HubColors.primary.withValues(alpha: 0.045),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: HubColors.goldGradient,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.34),
                      ),
                    ),
                    child: const Icon(
                      Icons.volunteer_activism_rounded,
                      color: HubColors.ink,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Text(
                    'DONATION HUB',
                    style: TextStyle(
                      color: HubColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 10.8,
                      letterSpacing: 2.1,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: HubColors.border,
                      ),
                    ),
                    child: const Text(
                      'MEMBER',
                      style: TextStyle(
                        color: HubColors.textSecondary,
                        fontWeight: FontWeight.w700,
                        fontSize: 9.5,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Text(
                '$salutation, ${HubFormat.firstName(user.fullName)}.',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: 34,
                      color: HubColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                'A considered space for discovering causes, making meaningful contributions, and overseeing the platform with confidence.',
                style: TextStyle(
                  color: HubColors.textPrimary.withValues(alpha: 0.68),
                  fontSize: 14,
                  height: 1.55,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 19),
              Container(
                height: 1,
                decoration: const BoxDecoration(gradient: HubColors.goldLine),
              ),
              const SizedBox(height: 17),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  _HeroChip(
                    icon: Icons.cloud_done_rounded,
                    label: communityLive
                        ? 'Live public API feed'
                        : 'Community feed standby',
                  ),
                  _HeroChip(
                    icon: Icons.account_balance_wallet_rounded,
                    label: '$paymentMethods payment methods active',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: HubColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: HubColors.primary, size: 15),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: HubColors.textSecondary,
              fontSize: 11.8,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  final HubStore store;

  const _MetricGrid({required this.store});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 12) / 2;
        return Column(
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: width,
                  child: HubMetricCard(
                    value: '${store.activeCampaignCount}',
                    label: 'Active campaigns',
                    icon: Icons.wb_sunny_outlined,
                    iconColor: HubColors.primary,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: HubMetricCard(
                    value: '${store.completedCampaignCount}',
                    label: 'Completed',
                    icon: Icons.check_circle_outline_rounded,
                    iconColor: HubColors.mint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ImpactCard(totalRaised: store.totalRaised),
          ],
        );
      },
    );
  }
}

class _ImpactCard extends StatelessWidget {
  final double totalRaised;

  const _ImpactCard({required this.totalRaised});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 19, 20, 19),
      decoration: BoxDecoration(
        gradient: HubColors.goldGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.32)),
        boxShadow: [
          BoxShadow(
            color: HubColors.primary.withValues(alpha: 0.14),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -16,
            bottom: -34,
            child: Icon(
              Icons.currency_rupee_rounded,
              size: 132,
              color: HubColors.ink.withValues(alpha: 0.06),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL RAISED',
                      style: TextStyle(
                        color: Color(0xB3FFFFFF),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      HubFormat.inr(totalRaised),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontSize: 32,
                                color: HubColors.ink,
                                height: 1.05,
                              ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Across every Donation Hub campaign',
                      style: TextStyle(
                        color: Color(0xA6FFFFFF),
                        fontSize: 11.8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: HubColors.ink.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: HubColors.ink.withValues(alpha: 0.22),
                  ),
                ),
                child: const Icon(
                  Icons.trending_up_rounded,
                  color: HubColors.ink,
                  size: 22,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final bool isAdmin;

  const _QuickActions({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final actions = isAdmin
        ? <_QuickAction>[
            _QuickAction(
              icon: Icons.admin_panel_settings_rounded,
              title: 'Admin panel',
              subtitle: 'Control center',
              color: HubColors.primary,
              builder: () => const AdminPanelScreen(),
            ),
            _QuickAction(
              icon: Icons.group_rounded,
              title: 'Manage users',
              subtitle: 'Roles and access',
              color: HubColors.mint,
              builder: () => const AdminUsersScreen(),
            ),
            _QuickAction(
              icon: Icons.payments_rounded,
              title: 'Payment methods',
              subtitle: 'UPI, card, and more',
              color: HubColors.mint,
              builder: () => const AdminPaymentMethodsScreen(),
            ),
            _QuickAction(
              icon: Icons.receipt_long_rounded,
              title: 'Payment history',
              subtitle: 'Audit all payments',
              color: HubColors.primary,
              builder: () => const AdminPaymentHistoryScreen(),
            ),
          ]
        : <_QuickAction>[
            _QuickAction(
              icon: Icons.explore_rounded,
              title: 'Browse campaigns',
              subtitle: 'Find a cause to support',
              color: HubColors.mint,
              builder: () => const CampaignsScreen(),
            ),
            _QuickAction(
              icon: Icons.history_rounded,
              title: 'Donation history',
              subtitle: 'Track every payment',
              color: HubColors.mint,
              builder: () => const DonationHistoryScreen(),
            ),
            _QuickAction(
              icon: Icons.person_rounded,
              title: 'Profile',
              subtitle: 'Identity and bio',
              color: HubColors.primary,
              builder: () => const ProfileScreen(),
            ),
            _QuickAction(
              icon: Icons.settings_rounded,
              title: 'Settings',
              subtitle: 'Theme and data status',
              color: HubColors.mint,
              builder: () => const SettingsScreen(),
            ),
          ];

    return HubFrostedPanel(
      padding: const EdgeInsets.all(10),
      borderRadius: BorderRadius.circular(24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - 10) / 2;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var index = 0; index < actions.length; index++)
                SizedBox(
                  width: width,
                  height: 140,
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFFFFFF), Color(0xFFF7FAF6)],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: HubColors.border,
                        ),
                      ),
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                          hubRoute(actions[index].builder()),
                        ),
                        borderRadius: BorderRadius.circular(18),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  HubIconBox(
                                    icon: actions[index].icon,
                                    color: actions[index].color,
                                    size: 40,
                                    iconSize: 20,
                                  ),
                                  const Spacer(),
                                  Text(
                                    '0${index + 1}',
                                    style: TextStyle(
                                      color: HubColors.primary
                                          .withValues(alpha: 0.45),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Text(
                                actions[index].title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: HubColors.textPrimary,
                                  fontSize: 14,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                actions[index].subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: HubColors.textMuted,
                                  fontSize: 11.2,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Widget Function() builder;

  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.builder,
  });
}

class _CommunitySection extends StatelessWidget {
  final HubStore store;

  const _CommunitySection({required this.store});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HubSectionHeader(
          title: 'Community feed',
          subtitle: 'A live stream of updates from the public community space.',
          trailing: IconButton(
            tooltip: 'Refresh community feed',
            onPressed:
                store.communityLoading ? null : () => store.loadCommunityFeed(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            HubPill(
              label: store.communityLoading
                  ? 'Syncing'
                  : store.communityLive
                      ? 'Live feed'
                      : 'Offline updates',
              color: store.communityLive
                  ? HubColors.mint
                  : HubColors.textSecondary,
              background: store.communityLive
                  ? HubColors.mint.withValues(alpha: 0.09)
                  : HubColors.cardSoft,
              icon: store.communityLive
                  ? Icons.public_rounded
                  : Icons.cloud_off_rounded,
            ),
            const SizedBox(width: 10),
            const Text(
              'jsonplaceholder.typicode.com',
              style: TextStyle(
                color: HubColors.textMuted,
                fontSize: 11.2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        if (store.communityLoading && store.communityPosts.isEmpty)
          const HubFrostedPanel(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          )
        else
          ...store.communityPosts.take(3).map(
                (post) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _CommunityPostCard(post: post),
                ),
              ),
        if (store.communityError != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              store.communityError!,
              style: const TextStyle(
                color: HubColors.textMuted,
                fontSize: 11.5,
              ),
            ),
          ),
      ],
    );
  }
}

class _CommunityPostCard extends StatelessWidget {
  final HubCommunityPost post;

  const _CommunityPostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return HubFrostedPanel(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const HubIconBox(
                icon: Icons.forum_rounded,
                color: HubColors.primary,
                size: 40,
                iconSize: 19,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  post.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: HubColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '#${post.id}',
                style: const TextStyle(
                  color: HubColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Text(
            post.body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: HubColors.textSecondary,
              fontSize: 13,
              height: 1.48,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 9),
          const Row(
            children: [
              Icon(Icons.link_rounded, size: 14, color: HubColors.textMuted),
              SizedBox(width: 6),
              Text(
                'Public API post',
                style: TextStyle(
                  color: HubColors.textMuted,
                  fontSize: 10.8,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
