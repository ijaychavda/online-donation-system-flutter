import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_collections.dart';
import '../../domain/repositories/campaign_repository.dart';
import '../../models/campaign.dart';
import '../../models/campaign_update.dart';

class FirebaseCampaignRepository implements CampaignRepository {
  final FirebaseFirestore firestore;

  FirebaseCampaignRepository(this.firestore);

  CollectionReference<Map<String, dynamic>> get _campaigns =>
      firestore.collection(AppCollections.campaigns);

  @override
  Stream<List<Campaign>> watchCampaigns() {
    return _campaigns.orderBy('createdAt', descending: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Campaign.fromJson(doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<Campaign>> watchFeaturedCampaigns() {
    return _campaigns
        .where('featured', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Campaign.fromJson(doc.data()))
              .toList(),
        );
  }

  @override
  Future<Campaign?> getCampaign(String id) async {
    final doc = await _campaigns.doc(id).get();
    if (!doc.exists) return null;
    return Campaign.fromJson(doc.data()!);
  }

  @override
  Future<void> createCampaign(Campaign campaign) async {
    await _campaigns.doc(campaign.id).set(campaign.toJson());
  }

  @override
  Future<void> updateCampaign(Campaign campaign) async {
    await _campaigns.doc(campaign.id).set(campaign.toJson(), SetOptions(merge: true));
  }

  @override
  Future<void> deleteCampaign(String id) async {
    await _campaigns.doc(id).delete();
  }

  @override
  Future<void> applyDonation({required String campaignId, required double amount}) async {
    await firestore.runTransaction((transaction) async {
      final docRef = _campaigns.doc(campaignId);
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) return;
      final data = snapshot.data()!;
      final currentRaised = (data['raisedAmount'] as num?)?.toDouble() ?? 0;
      final currentDonors = (data['donorCount'] as num?)?.toInt() ?? 0;
      transaction.update(docRef, {
        'raisedAmount': currentRaised + amount,
        'donorCount': currentDonors + 1,
        'updatedAt': Timestamp.now(),
      });
    });
  }

  @override
  Stream<List<CampaignUpdate>> watchUpdates(String campaignId) {
    return firestore
        .collection(AppCollections.campaignUpdates)
        .where('campaignId', isEqualTo: campaignId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => CampaignUpdate.fromJson(doc.data()))
              .toList(),
        );
  }
}
