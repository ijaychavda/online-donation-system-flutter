import 'package:flutter/material.dart';

import '../hub_theme.dart';
import '../hub_utils.dart';
import '../models.dart';
import 'hub_common.dart';

class HubAdminUserCard extends StatelessWidget {
  final HubUser user;
  final bool isCurrent;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  const HubAdminUserCard({
    super.key,
    required this.user,
    required this.isCurrent,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return HubFrostedPanel(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HubAvatar(
                name: user.fullName,
                imagePath: user.avatarPath,
                size: 47,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        color: HubColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user.email,
                      style: const TextStyle(
                        color: HubColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              HubRoleBadge(role: user.role),
            ],
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if ((user.phone ?? '').isNotEmpty)
                HubPill(
                  label: user.phone!,
                  icon: Icons.phone_rounded,
                  color: HubColors.textSecondary,
                ),
              if (isCurrent)
                HubPill(
                  label: 'Current session',
                  icon: Icons.verified_rounded,
                  color: HubColors.mint,
                  background: HubColors.mint.withValues(alpha: 0.08),
                ),
            ],
          ),
          if ((user.bio ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 13),
            Text(
              user.bio!.trim(),
              style: const TextStyle(
                color: HubColors.textSecondary,
                fontSize: 12.8,
                height: 1.48,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: HubPrimaryButton(
                  label: 'Edit',
                  icon: Icons.edit_rounded,
                  compact: true,
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: HubOutlineButton(
                  label: 'Delete',
                  icon: Icons.delete_outline_rounded,
                  compact: true,
                  foreground: isCurrent ? HubColors.textMuted : HubColors.coral,
                  borderColor: isCurrent
                      ? HubColors.border
                      : HubColors.coral.withValues(alpha: 0.3),
                  onPressed: onDelete,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
