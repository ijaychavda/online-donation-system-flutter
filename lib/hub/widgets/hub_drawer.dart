import 'package:flutter/material.dart';

import '../hub_theme.dart';
import '../hub_scope.dart';
import '../hub_utils.dart';
import '../models.dart';
import '../services/hub_store.dart';
import '../screens/admin/admin_panel_screen.dart';
import '../screens/admin/admin_payment_history_screen.dart';
import '../screens/admin/admin_payment_methods_screen.dart';
import '../screens/admin/admin_users_screen.dart';
import '../screens/campaigns/campaigns_screen.dart';
import '../screens/donations/donation_history_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';
import 'hub_common.dart';

class HubDrawer extends StatelessWidget {
  final String current;

  const HubDrawer({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    final user = store.currentUser;
    if (user == null) return const SizedBox.shrink();

    return Drawer(
      width: 326,
      backgroundColor: HubColors.backgroundSoft,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        side: BorderSide(color: HubColors.border),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFF4F7F2)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DrawerHeader(user: user),
                const SizedBox(height: 22),
                const _DrawerLabel('WORKSPACE'),
                _DrawerTile(
                  icon: Icons.grid_view_rounded,
                  label: 'Dashboard',
                  selected: current == 'Dashboard',
                  onTap: () => _toDashboard(context),
                ),
                _DrawerTile(
                  icon: Icons.volunteer_activism_rounded,
                  label: 'Campaigns',
                  selected: current == 'Campaigns',
                  onTap: () => _go(context, const CampaignsScreen(),
                      target: 'Campaigns'),
                ),
                _DrawerTile(
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  selected: current == 'Profile',
                  onTap: () =>
                      _go(context, const ProfileScreen(), target: 'Profile'),
                ),
                if (!user.isAdmin)
                  _DrawerTile(
                    icon: Icons.history_rounded,
                    label: 'Donation History',
                    selected: current == 'Donation history',
                    onTap: () => _go(
                      context,
                      const DonationHistoryScreen(),
                      target: 'Donation history',
                    ),
                  ),
                _DrawerTile(
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  selected: current == 'Settings',
                  onTap: () =>
                      _go(context, const SettingsScreen(), target: 'Settings'),
                ),
                if (user.isAdmin) ...[
                  const SizedBox(height: 8),
                  const _DrawerLabel('ADMIN TOOLS'),
                  _DrawerTile(
                    icon: Icons.admin_panel_settings_rounded,
                    label: 'Admin Panel',
                    selected: current == 'Admin panel',
                    onTap: () => _go(
                      context,
                      const AdminPanelScreen(),
                      target: 'Admin panel',
                    ),
                  ),
                  _DrawerTile(
                    icon: Icons.group_rounded,
                    label: 'Manage Users',
                    selected: current == 'Manage users',
                    onTap: () => _go(
                      context,
                      const AdminUsersScreen(),
                      target: 'Manage users',
                    ),
                  ),
                  _DrawerTile(
                    icon: Icons.payments_rounded,
                    label: 'Payment Methods',
                    selected: current == 'Payment methods',
                    onTap: () => _go(
                      context,
                      const AdminPaymentMethodsScreen(),
                      target: 'Payment methods',
                    ),
                  ),
                  _DrawerTile(
                    icon: Icons.receipt_long_rounded,
                    label: 'Payment History',
                    selected: current == 'Payment history',
                    onTap: () => _go(
                      context,
                      const AdminPaymentHistoryScreen(),
                      target: 'Payment history',
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                HubOutlineButton(
                  label: 'Logout',
                  icon: Icons.logout_rounded,
                  onPressed: () => _logout(context, store),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'DONATION HUB  •  PRIVATE WORKSPACE',
                    style: TextStyle(
                      color: HubColors.textMuted,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _toDashboard(BuildContext context) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.popUntil((route) => route.isFirst);
  }

  void _go(BuildContext context, Widget screen, {required String target}) {
    final navigator = Navigator.of(context);
    navigator.pop();
    if (current == 'Dashboard') {
      navigator.push(hubRoute(screen));
    } else {
      navigator.pushReplacement(hubRoute(screen));
    }
  }

  Future<void> _logout(BuildContext context, HubStore store) async {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.popUntil((route) => route.isFirst);
    await store.logout();
  }
}

class _DrawerHeader extends StatelessWidget {
  final HubUser user;

  const _DrawerHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 21, 20, 20),
      decoration: BoxDecoration(
        gradient: HubColors.heroGradient,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: HubColors.goldAlpha(0.17)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -38,
            top: -46,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: HubColors.goldAlpha(0.08)),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  HubAvatar(
                    name: user.fullName,
                    imagePath: user.avatarPath,
                    size: 68,
                    hero: true,
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: HubColors.primarySoft,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: HubColors.goldAlpha(0.2)),
                    ),
                    child: Text(
                      user.isAdmin ? 'ADMIN' : 'DONOR',
                      style: const TextStyle(
                        color: HubColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 9,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                user.fullName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 24,
                      color: HubColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 5),
              Text(
                user.email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: HubColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 15),
              Container(
                height: 1,
                decoration: const BoxDecoration(gradient: HubColors.goldLine),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 22,
                    height: 1.5,
                    color: HubColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    user.role.workspace.toUpperCase(),
                    style: const TextStyle(
                      color: HubColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 9.2,
                      letterSpacing: 1.3,
                    ),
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

class _DrawerLabel extends StatelessWidget {
  final String label;

  const _DrawerLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 5, 12, 9),
      child: Text(
        label,
        style: const TextStyle(
          color: HubColors.primary,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.25,
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: selected ? HubColors.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? HubColors.goldAlpha(0.14) : Colors.transparent,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 2.5,
                    height: 18,
                    decoration: BoxDecoration(
                      color: selected ? HubColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    icon,
                    color:
                        selected ? HubColors.primary : HubColors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: selected
                            ? HubColors.primary
                            : HubColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                  if (selected)
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: HubColors.primary,
                        shape: BoxShape.circle,
                      ),
                    )
                  else
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: HubColors.textMuted,
                      size: 18,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
