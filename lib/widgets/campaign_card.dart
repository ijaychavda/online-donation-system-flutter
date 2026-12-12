import 'package:flutter/material.dart';
import '../models/campaign.dart';
import '../utils/formatters.dart';

class CampaignCard extends StatelessWidget {
  final Campaign campaign;
  final VoidCallback onTap;

  const CampaignCard({super.key, required this.campaign, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final progress = campaign.progress.clamp(0, 1).toDouble();
    return InkWell(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(campaign.title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(campaign.shortDescription, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 8),
              Text(
                '${Formatters.currency(campaign.raisedAmount)} raised of ${Formatters.currency(campaign.targetAmount)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
