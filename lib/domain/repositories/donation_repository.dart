import '../../models/donation.dart';

abstract class DonationRepository {
  Stream<List<Donation>> watchDonationsForUser(String userId);
  Stream<List<Donation>> watchAllDonations();
  Future<void> createDonation(Donation donation);
}
