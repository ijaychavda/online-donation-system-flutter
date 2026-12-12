import 'package:flutter/material.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../models.dart';
import '../../services/hub_store.dart';
import '../../widgets/hub_admin_user_card.dart';
import '../../widgets/hub_common.dart';
import '../../widgets/hub_drawer.dart';
import 'admin_user_form_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    final current = store.currentUser;
    if (current == null || !current.isAdmin) {
      return Scaffold(
        appBar: const HubPageAppBar(title: 'Manage users', showMenu: false),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: HubEmptyPanel(
            icon: Icons.lock_outline_rounded,
            title: 'Admin access required',
            message: 'Only an admin can manage user accounts.',
            action: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Go back'),
            ),
          ),
        ),
      );
    }

    final query = _search.text.trim().toLowerCase();
    final filtered = store.users.where((user) {
      return query.isEmpty ||
          user.fullName.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          (user.phone ?? '').contains(query);
    }).toList();
    final admins = store.users.where((user) => user.isAdmin).length;
    final donors = store.users.length - admins;

    return Scaffold(
      drawer: const HubDrawer(current: 'Manage users'),
      appBar: HubPageAppBar(
        title: 'Manage users',
        actions: [
          IconButton(
            tooltip: 'Add user',
            onPressed: () => Navigator.of(context).push(
              hubRoute(const AdminUserFormScreen()),
            ),
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 23),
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
            HubFrostedPanel(
              padding: const EdgeInsets.all(19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'People & access',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Manage donor and admin accounts, contact details, bios, and role assignments from one place.',
                    style: TextStyle(
                      color: HubColors.textSecondary,
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _UserCount(
                          value: '${store.users.length}',
                          label: 'Users',
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _UserCount(
                          value: '$admins',
                          label: 'Admins',
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _UserCount(value: '$donors', label: 'Donors'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  HubPrimaryButton(
                    label: 'Add user',
                    icon: Icons.person_add_alt_1_rounded,
                    onPressed: () => Navigator.of(context).push(
                      hubRoute(const AdminUserFormScreen()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search by name, email, or phone',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  '${filtered.length} accounts',
                  style: const TextStyle(
                    color: HubColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                const HubPill(
                  label: 'USER CRUD',
                  color: HubColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              const HubEmptyPanel(
                icon: Icons.group_off_rounded,
                title: 'No users found',
                message: 'Try a different name, email, or phone number.',
              )
            else
              ...filtered.map(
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
    showHubSnack(context, error ?? 'User deleted', error: error != null);
  }
}

class _UserCount extends StatelessWidget {
  final String value;
  final String label;

  const _UserCount({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: HubColors.cardSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: HubColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: HubColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
