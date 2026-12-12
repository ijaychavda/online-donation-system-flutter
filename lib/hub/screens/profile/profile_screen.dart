import 'package:flutter/material.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../models.dart';
import '../../widgets/hub_common.dart';
import '../../widgets/hub_drawer.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    final user = store.currentUser!;
    final campaignsSupported =
        store.myDonations.map((donation) => donation.campaignId).toSet().length;

    return Scaffold(
      drawer: const HubDrawer(current: 'Profile'),
      appBar: HubPageAppBar(
        title: 'Profile',
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            onPressed: () => Navigator.of(context).push(
              hubRoute(const EditProfileScreen()),
            ),
            icon: const Icon(Icons.edit_rounded, size: 22),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 23),
            decoration: BoxDecoration(
              gradient: HubColors.heroGradient,
              borderRadius: BorderRadius.circular(30),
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
              children: [
                HubAvatar(
                  name: user.fullName,
                  imagePath: user.avatarPath,
                  size: 92,
                  hero: true,
                ),
                const SizedBox(height: 16),
                const Text(
                  'MEMBER PROFILE',
                  style: TextStyle(
                    color: HubColors.primary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.fullName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: 27,
                        color: HubColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  user.email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: HubColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(
                    color: HubColors.primarySoft,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: HubColors.goldAlpha(0.2)),
                  ),
                  child: Text(
                    user.role.workspace.toUpperCase(),
                    style: const TextStyle(
                      color: HubColors.primary,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          HubFrostedPanel(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
            child: Row(
              children: [
                Expanded(
                  child: _ProfileStat(
                    value: '${store.myDonations.length}',
                    label: 'Donations',
                  ),
                ),
                const _StatDivider(),
                Expanded(
                  child: _ProfileStat(
                    value: HubFormat.inr(store.myDonationTotal),
                    label: 'Given',
                  ),
                ),
                const _StatDivider(),
                Expanded(
                  child: _ProfileStat(
                    value: '$campaignsSupported',
                    label: 'Causes',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _ProfileLabel('ABOUT'),
          const SizedBox(height: 9),
          HubFrostedPanel(
            padding: const EdgeInsets.all(18),
            child: Text(
              (user.bio ?? '').trim().isEmpty
                  ? 'Add a short bio from the profile page to tell the community about yourself.'
                  : user.bio!.trim(),
              style: TextStyle(
                color: (user.bio ?? '').trim().isEmpty
                    ? HubColors.textMuted
                    : HubColors.textSecondary,
                fontSize: 14,
                height: 1.55,
                fontStyle: (user.bio ?? '').trim().isEmpty
                    ? FontStyle.italic
                    : FontStyle.normal,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const _ProfileLabel('ACCOUNT DETAILS'),
          const SizedBox(height: 9),
          HubFrostedPanel(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                HubDetailRow(
                    label: 'Full name', value: user.fullName, strong: true),
                HubDetailRow(label: 'Email', value: user.email),
                HubDetailRow(
                  label: 'Phone',
                  value:
                      (user.phone ?? '').isEmpty ? 'Not provided' : user.phone!,
                ),
                HubDetailRow(label: 'Role', value: user.role.label),
                HubDetailRow(
                  label: 'Member since',
                  value: HubFormat.date(user.createdAt),
                ),
              ],
            ),
          ),
          if (user.isAdmin) ...[
            const SizedBox(height: 18),
            const HubInfoBanner(
              title: 'Admin account',
              message:
                  'Admin accounts can manage campaigns, users, and payments, but cannot make donations.',
              icon: Icons.admin_panel_settings_rounded,
              color: HubColors.primary,
            ),
          ],
          const SizedBox(height: 20),
          HubPrimaryButton(
            label: 'Edit profile',
            icon: Icons.edit_rounded,
            onPressed: () => Navigator.of(context).push(
              hubRoute(const EditProfileScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const _ProfileStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 19,
                color: HubColors.textPrimary,
              ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            color: HubColors.textSecondary,
            fontSize: 11.3,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      width: 1,
      color: HubColors.border,
    );
  }
}

class _ProfileLabel extends StatelessWidget {
  final String label;

  const _ProfileLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: HubColors.primary,
        fontSize: 11.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.4,
      ),
    );
  }
}
