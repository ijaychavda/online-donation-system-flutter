import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'hub_theme.dart';

class HubFormat {
  static String inr(num amount) {
    final rounded = amount.round();
    return 'INR $rounded';
  }

  static String inrDetailed(num amount) {
    final formatter = NumberFormat('#,##0.##', 'en_IN');
    return 'INR ${formatter.format(amount)}';
  }

  static String dateTime(DateTime value) {
    return DateFormat('dd/MM/yyyy HH:mm').format(value.toLocal());
  }

  static String date(DateTime value) {
    return DateFormat('dd MMM yyyy').format(value.toLocal());
  }

  static String initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'DH';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return ('${parts.first[0]}${parts.last[0]}').toUpperCase();
  }

  static String maskUpi(String? value) {
    final upi = (value ?? '').trim();
    if (!upi.contains('@')) return 'UPI';
    final parts = upi.split('@');
    final prefix =
        parts.first.length >= 2 ? parts.first.substring(0, 2) : parts.first;
    return '$prefix***@${parts.last}';
  }

  static String maskAccount(String? value) {
    final account = (value ?? '').replaceAll(' ', '');
    if (account.length <= 4) return '••••';
    return '•••• ${account.substring(account.length - 4)}';
  }

  static String firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'there';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  static String relative(DateTime value) {
    final diff = DateTime.now().difference(value);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return date(value);
  }
}

class HubSync {
  static String maskReference(String value) {
    if (value.length <= 8) return value;
    return '${value.substring(0, 6)}...${value.substring(value.length - 4)}';
  }
}

void showHubSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? const Color(0xFF341B1C) : null,
      ),
    );
}

Route<T> hubRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.025, 0.02),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class HubSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const HubSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 2,
                decoration: const BoxDecoration(
                  gradient: HubColors.goldGradient,
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                ),
              ),
              const SizedBox(height: 9),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              if (subtitle != null) ...[
                const SizedBox(height: 5),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: HubColors.textSecondary,
                      ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class HubPill extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? background;
  final IconData? icon;

  const HubPill({
    super.key,
    required this.label,
    this.color,
    this.background,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = color ?? HubColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: background ?? HubColors.cardSoft,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: HubColors.goldAlpha(0.09)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 7),
          ],
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class HubErrorPanel extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const HubErrorPanel({
    super.key,
    this.title = 'Something needs attention',
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: HubColors.cardGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: HubColors.goldAlpha(0.09)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded,
              color: HubColors.textMuted, size: 34),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try again'),
            ),
          ],
        ],
      ),
    );
  }
}

class HubEmptyPanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const HubEmptyPanel({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: HubColors.cardGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: HubColors.goldAlpha(0.09)),
      ),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: HubColors.primarySoft,
              shape: BoxShape.circle,
              border: Border.all(color: HubColors.goldAlpha(0.2)),
            ),
            child: Icon(icon, color: HubColors.primary, size: 27),
          ),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (action != null) ...[
            const SizedBox(height: 16),
            action!,
          ],
        ],
      ),
    );
  }
}
