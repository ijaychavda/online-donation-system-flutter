import 'package:flutter/material.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../campaigns/campaigns_screen.dart';
import '../../widgets/hub_common.dart';
import '../../widgets/hub_drawer.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    return Scaffold(
      drawer: const HubDrawer(current: 'Settings'),
      appBar: const HubPageAppBar(title: 'Settings'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
        children: [
          HubFrostedPanel(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance & sync',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 9),
                const Text(
                  'Fine tune the app feel, refresh data, and keep an eye on connectivity.',
                  style: TextStyle(
                    color: HubColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                const Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Light theme',
                            style: TextStyle(
                              color: HubColors.textPrimary,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'The clean light workspace is active in this build.',
                            style: TextStyle(
                              color: HubColors.textSecondary,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    HubPill(
                      label: 'LIGHT',
                      color: HubColors.primary,
                      background: HubColors.primarySoft,
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                _SettingsActionRow(
                  icon: Icons.refresh_rounded,
                  title: 'Refresh data',
                  subtitle: 'Reload SQLite content and the public API feed.',
                  trailing: store.isRefreshing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onTap: store.isRefreshing
                      ? null
                      : () async {
                          await store.refreshWorkspace();
                          if (context.mounted) {
                            showHubSnack(context, 'Workspace refreshed');
                          }
                        },
                ),
                const SizedBox(height: 5),
                _SettingsActionRow(
                  icon: Icons.cloud_rounded,
                  title: 'API status',
                  subtitle: store.communityLive
                      ? 'Public REST API feed loaded successfully.'
                      : 'Community updates are using the local fallback feed.',
                  onTap: store.communityLoading
                      ? null
                      : () => store.loadCommunityFeed(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          HubFrostedPanel(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Project coverage',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 9),
                const Text(
                  'The app includes local auth, named routes, SQLite CRUD, API integration, admin tools, and device image support.',
                  style: TextStyle(
                    color: HubColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                _SettingsActionRow(
                  icon: Icons.info_outline_rounded,
                  title: 'Review campaigns module',
                  subtitle:
                      'Open the campaigns area to browse the refreshed UI.',
                  onTap: () => Navigator.of(context).push(
                    hubRoute(const CampaignsScreen()),
                  ),
                ),
                const SizedBox(height: 5),
                _SettingsActionRow(
                  icon: Icons.code_rounded,
                  title: 'Open campaigns module',
                  subtitle: 'Browse active campaigns and causes.',
                  onTap: () => Navigator.of(context).push(
                    hubRoute(const CampaignsScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          HubFrostedPanel(
            padding: const EdgeInsets.all(16),
            child: HubPrimaryButton(
              label: 'Logout',
              icon: Icons.logout_rounded,
              onPressed: () async {
                final navigator = Navigator.of(context);
                navigator.popUntil((route) => route.isFirst);
                await store.logout();
              },
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Donation Hub 1.1.0 • Local-first workspace',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: HubColors.textMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: HubColors.textSecondary, size: 25),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: HubColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: HubColors.textSecondary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: trailing!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
