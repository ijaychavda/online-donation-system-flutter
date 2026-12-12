import 'package:flutter/material.dart';

import '../hub_theme.dart';
import '../hub_utils.dart';
import '../models.dart';
import 'hub_common.dart';

class HubDonationCard extends StatelessWidget {
  final HubDonation donation;
  final bool showDonor;

  const HubDonationCard({
    super.key,
    required this.donation,
    this.showDonor = false,
  });

  @override
  Widget build(BuildContext context) {
    final method = hubMethodLabel(donation.method);
    final channel = donation.channel ?? method;
    return HubFrostedPanel(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HubIconBox(
                icon: _methodIcon(donation.method),
                color: HubColors.primary,
                background: HubColors.primary.withValues(alpha: 0.11),
                size: 43,
                iconSize: 21,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      donation.campaignTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: HubColors.textPrimary,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      HubFormat.dateTime(donation.createdAt),
                      style: const TextStyle(
                        color: HubColors.textMuted,
                        fontSize: 11.7,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    HubFormat.inr(donation.amount),
                    style: const TextStyle(
                      color: HubColors.primary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 5),
                  HubPill(
                    label: 'Success',
                    color: HubColors.mint,
                    background: HubColors.mint.withValues(alpha: 0.09),
                    icon: Icons.check_circle_rounded,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            '${HubFormat.inr(donation.amount)} paid via $method',
            style: const TextStyle(
              color: HubColors.textSecondary,
              fontSize: 12.6,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (donation.message != null &&
              donation.message!.trim().isNotEmpty) ...[
            const SizedBox(height: 11),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: HubColors.cardSoft,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: HubColors.goldAlpha(0.08)),
              ),
              child: Text(
                '“${donation.message!.trim()}”',
                style: const TextStyle(
                  color: HubColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.4,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 9),
          if (showDonor) ...[
            HubDetailRow(
              label: 'Display',
              value: donation.displayDonor,
              strong: true,
            ),
            HubDetailRow(label: 'Donor email', value: donation.donorEmail),
          ],
          HubDetailRow(label: 'Method', value: method, strong: true),
          HubDetailRow(
              label: 'Account holder', value: donation.accountHolder ?? '—'),
          if (donation.upiId != null)
            HubDetailRow(
                label: 'UPI ID', value: HubFormat.maskUpi(donation.upiId)),
          if (donation.merchantUpi != null)
            HubDetailRow(
              label: 'Merchant UPI',
              value: HubFormat.maskUpi(donation.merchantUpi),
            ),
          if (donation.bankName != null)
            HubDetailRow(label: 'Bank', value: donation.bankName!),
          if (donation.walletProvider != null)
            HubDetailRow(label: 'Wallet', value: donation.walletProvider!),
          HubDetailRow(label: 'Channel', value: channel),
          HubDetailRow(
            label: 'Transaction',
            value: donation.reference,
            strong: true,
          ),
          if (donation.qrToken != null)
            HubDetailRow(label: 'QR token', value: donation.qrToken!),
        ],
      ),
    );
  }

  static IconData _methodIcon(String method) {
    switch (method) {
      case 'upi':
        return Icons.account_balance_wallet_outlined;
      case 'scan':
        return Icons.qr_code_scanner_rounded;
      case 'card':
        return Icons.credit_card_rounded;
      case 'netbanking':
        return Icons.account_balance_rounded;
      case 'wallet':
        return Icons.wallet_rounded;
      default:
        return Icons.payments_outlined;
    }
  }
}
