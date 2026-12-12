import '../../models/campaign.dart';
import '../../models/campaign_update.dart';

abstract class CampaignRepository {
  Stream<List<Campaign>> watchCampaigns();
  Stream<List<Campaign>> watchFeaturedCampaigns();
  Future<Campaign?> getCampaign(String id);
  Future<void> createCampaign(Campaign campaign);
  Future<void> updateCampaign(Campaign campaign);
  Future<void> deleteCampaign(String id);
  Future<void> applyDonation({required String campaignId, required double amount});
  Stream<List<CampaignUpdate>> watchUpdates(String campaignId);
}
