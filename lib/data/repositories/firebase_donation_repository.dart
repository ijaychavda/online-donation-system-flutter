import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_collections.dart';
import '../../domain/repositories/donation_repository.dart';
import '../../models/donation.dart';

class FirebaseDonationRepository implements DonationRepository {
  final FirebaseFirestore firestore;

  FirebaseDonationRepository(this.firestore);

  CollectionReference<Map<String, dynamic>> get _donations =>
      firestore.collection(AppCollections.donations);

  @override
  Stream<List<Donation>> watchDonationsForUser(String userId) {
    return _donations
        .where('userId', isEqualTo: userId)
        .orderBy('donatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Donation.fromJson(doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<Donation>> watchAllDonations() {
    return _donations
        .orderBy('donatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Donation.fromJson(doc.data()))
              .toList(),
        );
  }

  @override
  Future<void> createDonation(Donation donation) async {
    await _donations.doc(donation.donationId).set(donation.toJson());
  }
}
