import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../hub_theme.dart';
import '../hub_utils.dart';

class HubLogo extends StatelessWidget {
  final double size;
  const HubLogo({super.key, this.size = 58});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: HubColors.goldGradient,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: HubColors.primary.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        Icons.volunteer_activism_rounded,
        color: HubColors.ink,
        size: size * 0.48,
      ),
    );
  }
}

class HubAvatar extends StatelessWidget {
  final String name;
  final String? imagePath;
  final double size;
  final bool hero;

  const HubAvatar({
    super.key,
    required this.name,
    this.imagePath,
    this.size = 48,
    this.hero = false,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: hero ? HubColors.goldGradient : null,
        color: hero ? null : HubColors.cardRaised,
        shape: BoxShape.circle,
        border: Border.all(
          color: hero ? Colors.white.withValues(alpha: 0.4) : HubColors.border,
        ),
      ),
      child: Text(
        HubFormat.initials(name),
        style: TextStyle(
          color: hero ? HubColors.ink : HubColors.primary,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.31,
          letterSpacing: -0.4,
        ),
      ),
    );

    final path = imagePath?.trim() ?? '';
    if (path.isEmpty) return fallback;

    Widget image;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      image = CachedNetworkImage(
        imageUrl: path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorWidget: (context, url, error) => fallback,
        placeholder: (context, url) => fallback,
      );
    } else if (File(path).existsSync()) {
      image = Image.file(
        File(path),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    } else {
      return fallback;
    }

    return ClipOval(
      child: SizedBox(width: size, height: size, child: image),
    );
  }
}

class HubNetworkImage extends StatelessWidget {
  final String url;
  final String label;
  final double? height;
  final double? width;
  final BorderRadius? borderRadius;

  const HubNetworkImage({
    super.key,
    required this.url,
    required this.label,
    this.height,
    this.width,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      height: height,
      width: width,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE7EEE7), Color(0xFFF7F9F5)],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.volunteer_activism_rounded,
          size: 46,
          color: HubColors.primary.withValues(alpha: 0.4),
        ),
      ),
    );

    Widget image;
    if (url.trim().isEmpty) {
      image = fallback;
    } else if (!url.startsWith('http://') && !url.startsWith('https://')) {
      final file = File(url);
      image = file.existsSync()
          ? Image.file(
              file,
              height: height,
              width: width,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallback,
            )
          : fallback;
    } else {
      image = CachedNetworkImage(
        imageUrl: url,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorWidget: (context, url, error) => fallback,
        placeholder: (context, url) => Container(
          height: height,
          width: width,
          color: HubColors.cardRaised,
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      );
    }

    if (borderRadius == null) return image;
    return ClipRRect(borderRadius: borderRadius!, child: image);
  }
}

class HubFrostedPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Color? color;
  final Gradient? gradient;
  final Border? border;

  const HubFrostedPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.color,
    this.gradient,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        gradient: gradient ?? (color == null ? HubColors.cardGradient : null),
        borderRadius: borderRadius,
        border: border ?? Border.all(color: HubColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class HubPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool compact;

  const HubPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: HubColors.goldGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: HubColors.primary.withValues(alpha: 0.18),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedOpacity(
            opacity: enabled ? 1 : 0.55,
            duration: const Duration(milliseconds: 160),
            child: SizedBox(
              height: compact ? 46 : 58,
              width: double.infinity,
              child: Center(
                child: loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.3,
                          color: HubColors.ink,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(icon, color: HubColors.ink, size: 20),
                            const SizedBox(width: 10),
                          ],
                          Text(
                            label,
                            style: TextStyle(
                              color: HubColors.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: compact ? 14 : 15.5,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HubOutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? foreground;
  final Color? borderColor;
  final bool compact;

  const HubOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.foreground,
    this.borderColor,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size.fromHeight(compact ? 46 : 54),
        foregroundColor: foreground ?? HubColors.textPrimary,
        side: BorderSide(
          color: borderColor ?? HubColors.goldAlpha(0.24),
        ),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 19),
            const SizedBox(width: 9),
          ],
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: compact ? 13.5 : 15,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class HubIconBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color? background;
  final double size;
  final double iconSize;

  const HubIconBox({
    super.key,
    required this.icon,
    required this.color,
    this.background,
    this.size = 48,
    this.iconSize = 23,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        gradient: background == null
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.2),
                  color.withValues(alpha: 0.055),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: Icon(icon, color: color, size: iconSize),
    );
  }
}

class HubMetricCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final EdgeInsetsGeometry? padding;

  const HubMetricCard({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return HubFrostedPanel(
      padding: padding ?? const EdgeInsets.all(18),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (iconColor ?? HubColors.primary).withValues(alpha: 0.13),
                shape: BoxShape.circle,
              ),
              child:
                  Icon(icon, color: iconColor ?? HubColors.primary, size: 20),
            ),
            const SizedBox(height: 18),
          ],
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 29,
                  height: 1.05,
                  letterSpacing: -0.3,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: HubColors.textSecondary,
              fontSize: 12.6,
              height: 1.3,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class HubProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color? color;
  final Color? trackColor;

  const HubProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color,
    this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    final progress = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Container(
                height: height,
                width: double.infinity,
                color: trackColor ?? const Color(0xFFE7EBE5),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 520),
                curve: Curves.easeOutCubic,
                height: height,
                width: constraints.maxWidth * progress,
                decoration: BoxDecoration(
                  gradient: color == null ? HubColors.goldGradient : null,
                  color: color,
                  borderRadius: BorderRadius.circular(height),
                  boxShadow: progress > 0
                      ? [
                          BoxShadow(
                            color: (color ?? HubColors.primary)
                                .withValues(alpha: 0.25),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class HubRoleBadge extends StatelessWidget {
  final HubRole role;
  const HubRoleBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return HubPill(
      label: role.label,
      color: HubColors.primary,
      background: HubColors.primarySoft,
    );
  }
}

class HubDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;

  const HubDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 122,
            child: Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: HubColors.textMuted,
                fontSize: 10.5,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: strong ? HubColors.textPrimary : HubColors.textSecondary,
                fontSize: 13,
                height: 1.4,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HubFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final IconData? icon;
  final VoidCallback onTap;

  const HubFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? HubColors.primarySoft : HubColors.cardSoft,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: selected ? HubColors.goldAlpha(0.35) : HubColors.border,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: HubColors.primary.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon,
                    size: 15,
                    color:
                        selected ? HubColors.primary : HubColors.textSecondary),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: TextStyle(
                  color: selected ? HubColors.primary : HubColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HubInfoBanner extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color color;

  const HubInfoBanner({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.info_outline_rounded,
    this.color = HubColors.mint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.1),
            color.withValues(alpha: 0.025),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HubIconBox(
            icon: icon,
            color: color,
            size: 36,
            iconSize: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: HubColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: const TextStyle(
                    color: HubColors.textSecondary,
                    height: 1.45,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HubPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showMenu;
  final List<Widget> actions;
  final VoidCallback? onBack;

  const HubPageAppBar({
    super.key,
    required this.title,
    this.showMenu = true,
    this.actions = const [],
    this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: SizedBox(
          height: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: HubColors.goldLine),
          ),
        ),
      ),
      titleSpacing: showMenu ? 0 : 8,
      leading: showMenu
          ? Builder(
              builder: (context) => IconButton(
                tooltip: 'Open navigation menu',
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu_rounded, size: 27),
              ),
            )
          : IconButton(
              tooltip: 'Back',
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded, size: 25),
            ),
      actions: actions,
    );
  }
}
