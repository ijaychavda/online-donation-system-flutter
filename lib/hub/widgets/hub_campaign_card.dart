import 'package:flutter/material.dart';

import '../hub_theme.dart';
import '../hub_utils.dart';
import '../models.dart';
import 'hub_common.dart';

class HubCampaignCard extends StatelessWidget {
  final HubCampaign campaign;
  final VoidCallback? onTap;

  const HubCampaignCard({
    super.key,
    required this.campaign,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: HubColors.cardGradient,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: HubColors.goldAlpha(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 250,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    HubNetworkImage(
                      url: campaign.imageUrl,
                      label: campaign.category,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x44000000),
                            Color(0x08000000),
                            Color(0xF207080A),
                          ],
                          stops: [0, 0.4, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 15,
                      right: 15,
                      top: 15,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _ImageChip(
                            label: campaign.category.toUpperCase(),
                            background: const Color(0xB30B0D0F),
                            foreground: Colors.white,
                            border: Colors.white.withValues(alpha: 0.22),
                          ),
                          if (campaign.featured)
                            _ImageChip(
                              label: 'FEATURED',
                              icon: Icons.star_rounded,
                              iconColor: HubColors.ink,
                              background: HubColors.primary,
                              foreground: HubColors.ink,
                              border: Colors.white.withValues(alpha: 0.32),
                            ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 18,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            campaign.title,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                              fontSize: 27,
                              color: Colors.white,
                              height: 1.12,
                              shadows: const [
                                Shadow(
                                  color: Color(0xAA000000),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            campaign.shortDescription,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.74),
                              fontSize: 13,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 17, 18, 18),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: _StatColumn(
                            label: 'RAISED',
                            value: HubFormat.inr(campaign.raisedAmount),
                            accent: HubColors.primary,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: HubColors.border,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _StatColumn(
                            label: 'DONORS',
                            value: '${campaign.donorCount}',
                            accent: HubColors.textPrimary,
                          ),
                        ),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: HubColors.primarySoft,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: HubColors.goldAlpha(0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_outward_rounded,
                            color: HubColors.primary,
                            size: 17,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 17),
                    HubProgressBar(value: campaign.progress, height: 6.5),
                    const SizedBox(height: 11),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${campaign.progressPercent}% funded',
                          style: const TextStyle(
                            color: HubColors.primary,
                            fontSize: 12.2,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                          ),
                        ),
                        Text(
                          'Goal ${HubFormat.inr(campaign.targetAmount)}',
                          style: const TextStyle(
                            color: HubColors.textMuted,
                            fontSize: 11.8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: HubColors.textMuted,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: accent,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class _ImageChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color iconColor;
  final Color background;
  final Color foreground;
  final Color? border;

  const _ImageChip({
    required this.label,
    this.icon,
    this.iconColor = Colors.white,
    required this.background,
    required this.foreground,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
        border: border == null ? null : Border.all(color: border!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: iconColor),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 10.2,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}
