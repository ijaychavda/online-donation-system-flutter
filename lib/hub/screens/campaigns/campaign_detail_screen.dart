import 'package:flutter/material.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../models.dart';
import '../../services/hub_store.dart';
import '../donations/donation_history_screen.dart';
import '../../widgets/hub_common.dart';
import 'campaign_form_screen.dart';
import 'hub_donate_sheet.dart';

class CampaignDetailScreen extends StatelessWidget {
  final String campaignId;

  const CampaignDetailScreen({super.key, required this.campaignId});

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    final campaign = store.campaignById(campaignId);

    return Scaffold(
      appBar: HubPageAppBar(
        title: 'Campaign details',
        showMenu: false,
        actions: [
          if (campaign != null && store.currentUser?.isAdmin == true)
            PopupMenuButton<String>(
              tooltip: 'Campaign actions',
              color: HubColors.cardRaised,
              onSelected: (value) {
                if (value == 'edit') {
                  Navigator.of(context).push(
                    hubRoute(CampaignFormScreen(existing: campaign)),
                  );
                } else if (value == 'delete') {
                  _deleteCampaign(context, store, campaign);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit campaign'),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete campaign'),
                ),
              ],
            ),
        ],
      ),
      body: campaign == null
          ? Padding(
              padding: const EdgeInsets.all(20),
              child: HubEmptyPanel(
                icon: Icons.search_off_rounded,
                title: 'Campaign not found',
                message:
                    'This campaign may have been removed by an admin. Return to campaigns to explore other causes.',
                action: TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('Go back'),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
              children: [
                HubNetworkImage(
                  url: campaign.imageUrl,
                  label: campaign.category,
                  height: 310,
                  borderRadius: BorderRadius.circular(28),
                ),
                const SizedBox(height: 17),
                Row(
                  children: [
                    HubPill(
                      label: campaign.category.toUpperCase(),
                      color: HubColors.textSecondary,
                      background: HubColors.cardSoft,
                    ),
                    const SizedBox(width: 9),
                    HubPill(
                      label: campaign.status.toUpperCase(),
                      color: campaign.isActive
                          ? HubColors.mint
                          : HubColors.primary,
                      background: campaign.isActive
                          ? HubColors.mint.withValues(alpha: 0.09)
                          : HubColors.primary.withValues(alpha: 0.1),
                    ),
                    const Spacer(),
                    if (campaign.featured)
                      const HubPill(
                        label: 'Featured',
                        color: HubColors.primary,
                        icon: Icons.star_rounded,
                      ),
                  ],
                ),
                const SizedBox(height: 17),
                Text(
                  campaign.title,
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(fontSize: 31),
                ),
                const SizedBox(height: 12),
                Text(
                  campaign.fullDescription.isEmpty
                      ? campaign.shortDescription
                      : campaign.fullDescription,
                  style: const TextStyle(
                    color: HubColors.textSecondary,
                    fontSize: 14.5,
                    height: 1.6,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                HubFrostedPanel(
                  padding: const EdgeInsets.all(19),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'FUNDING PROGRESS',
                            style: TextStyle(
                              color: HubColors.primary,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${campaign.progressPercent}%',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontSize: 21,
                                  color: HubColors.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      HubProgressBar(value: campaign.progress, height: 8),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Raised ${HubFormat.inr(campaign.raisedAmount)}',
                              style: const TextStyle(
                                color: HubColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            'Goal ${HubFormat.inr(campaign.targetAmount)}',
                            style: const TextStyle(
                              color: HubColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        '${campaign.donorCount} donors supported this cause.',
                        style: const TextStyle(
                          color: HubColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (store.currentUser?.isAdmin == true) ...[
                  const HubInfoBanner(
                    title: 'Admin view',
                    message:
                        'Admin accounts can review campaigns, users, and payments, but they cannot donate from the app.',
                    icon: Icons.admin_panel_settings_rounded,
                    color: HubColors.primary,
                  ),
                  const SizedBox(height: 18),
                  HubPrimaryButton(
                    label: 'Edit campaign',
                    icon: Icons.edit_rounded,
                    onPressed: () => Navigator.of(context).push(
                      hubRoute(CampaignFormScreen(existing: campaign)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  HubOutlineButton(
                    label: 'Delete campaign',
                    icon: Icons.delete_outline_rounded,
                    foreground: HubColors.coral,
                    borderColor: HubColors.coral.withValues(alpha: 0.3),
                    onPressed: () => _deleteCampaign(context, store, campaign),
                  ),
                ] else ...[
                  if (store.activePaymentMethods.isEmpty)
                    const HubInfoBanner(
                      title: 'Donations are temporarily unavailable.',
                      message:
                          'The admin has disabled all payment methods. Please check back soon.',
                      icon: Icons.payments_outlined,
                      color: HubColors.coral,
                    )
                  else
                    HubPrimaryButton(
                      label: campaign.isActive
                          ? 'Donate now'
                          : 'Campaign completed',
                      icon: Icons.favorite_rounded,
                      onPressed: campaign.isActive
                          ? () => _donate(context, campaign)
                          : null,
                    ),
                ],
                const SizedBox(height: 14),
                Center(
                  child: Text(
                    '${campaign.progressPercent}% funded • ${campaign.donorCount} donors',
                    style: const TextStyle(
                      color: HubColors.textMuted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _donate(BuildContext context, HubCampaign campaign) async {
    final donation = await showModalBottomSheet<HubDonation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.62),
      builder: (context) => HubDonateSheet(campaign: campaign),
    );
    if (donation == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HubIconBox(
                icon: Icons.favorite_rounded,
                color: HubColors.mint,
                background: HubMintBackground.value,
                size: 62,
                iconSize: 30,
              ),
              const SizedBox(height: 16),
              Text(
                'Donation Hub thanks you!',
                textAlign: TextAlign.center,
                style: Theme.of(dialogContext).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Your ${HubFormat.inr(donation.amount)} contribution to ${donation.campaignTitle} has been recorded securely.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: HubColors.textSecondary,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: HubColors.cardSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: HubColors.goldAlpha(0.08)),
                ),
                child: Column(
                  children: [
                    HubDetailRow(
                      label: 'Reference',
                      value: donation.reference,
                      strong: true,
                    ),
                    HubDetailRow(
                      label: 'Payment',
                      value: hubMethodLabel(donation.method),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              HubPrimaryButton(
                label: 'View donation history',
                icon: Icons.history_rounded,
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  Navigator.of(context).push(
                    hubRoute(const DonationHistoryScreen()),
                  );
                },
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteCampaign(
    BuildContext context,
    HubStore store,
    HubCampaign campaign,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete campaign?'),
        content: Text(
          'Remove “${campaign.title}” from the workspace? Existing donation history will remain available.',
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
    final error = await store.deleteCampaign(campaign);
    if (!context.mounted) return;
    if (error != null) {
      showHubSnack(context, error, error: true);
      return;
    }
    showHubSnack(context, 'Campaign removed');
    Navigator.of(context).maybePop();
  }
}

class HubMintBackground {
  static const value = Color(0xFFE2F3EB);
}
