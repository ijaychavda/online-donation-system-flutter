import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/providers.dart';
import '../../models/campaign.dart';
import '../../models/campaign_update.dart';

final campaignsProvider = StreamProvider<List<Campaign>>((ref) {
  return ref.watch(campaignRepositoryProvider).watchCampaigns();
});

final featuredCampaignsProvider = StreamProvider<List<Campaign>>((ref) {
  return ref.watch(campaignRepositoryProvider).watchFeaturedCampaigns();
});

final campaignByIdProvider = FutureProvider.family<Campaign?, String>((ref, id) {
  return ref.watch(campaignRepositoryProvider).getCampaign(id);
});

final campaignUpdatesProvider =
    StreamProvider.family<List<CampaignUpdate>, String>((ref, id) {
  return ref.watch(campaignRepositoryProvider).watchUpdates(id);
});

class CampaignFilter {
  final String query;
  final CampaignCategory? category;
  final bool? urgent;
  final CampaignStatus? status;

  const CampaignFilter({
    this.query = '',
    this.category,
    this.urgent,
    this.status,
  });

  CampaignFilter copyWith({
    String? query,
    CampaignCategory? category,
    bool? urgent,
    CampaignStatus? status,
  }) {
    return CampaignFilter(
      query: query ?? this.query,
      category: category ?? this.category,
      urgent: urgent ?? this.urgent,
      status: status ?? this.status,
    );
  }
}

final campaignFilterProvider = StateProvider<CampaignFilter>((ref) {
  return const CampaignFilter();
});
