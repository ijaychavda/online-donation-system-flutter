import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../config/providers.dart';
import '../../models/donation.dart';
import '../../models/campaign.dart';
import '../../services/payment/razorpay_service.dart';

final donationsForUserProvider = StreamProvider.family<List<Donation>, String>((ref, userId) {
  return ref.watch(donationRepositoryProvider).watchDonationsForUser(userId);
});

final allDonationsProvider = StreamProvider<List<Donation>>((ref) {
  return ref.watch(donationRepositoryProvider).watchAllDonations();
});

class DonationInput {
  final String donorName;
  final String donorEmail;
  final String? donorPhone;
  final double amount;
  final bool isAnonymous;
  final String? donorMessage;

  const DonationInput({
    required this.donorName,
    required this.donorEmail,
    this.donorPhone,
    required this.amount,
    required this.isAnonymous,
    this.donorMessage,
  });
}

class DonateController extends StateNotifier<AsyncValue<PaymentResult?>> {
  DonateController(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  Future<PaymentResult> donate({
    required Campaign campaign,
    required DonationInput input,
    required String userId,
  }) async {
    if (state.isLoading) {
      return const PaymentResult(success: false, message: 'Payment in progress');
    }
    state = const AsyncValue.loading();
    try {
      final payment = await _ref.read(paymentServiceProvider).startPayment(
            amountInPaise: (input.amount * 100).round(),
            name: input.isAnonymous ? 'Anonymous Donor' : input.donorName,
            description: campaign.title,
            email: input.donorEmail,
            contact: input.donorPhone ?? '',
          );

      if (!payment.success || payment.transactionId == null) {
        state = AsyncValue.data(payment);
        return payment;
      }

      final donation = Donation(
        donationId: const Uuid().v4(),
        userId: userId,
        campaignId: campaign.id,
        donorName: input.isAnonymous ? 'Anonymous' : input.donorName,
        donorEmail: input.donorEmail,
        donorPhone: input.donorPhone,
        amount: input.amount,
        currency: 'INR',
        paymentMethod: PaymentMethod.razorpay,
        paymentStatus: PaymentStatus.success,
        transactionId: payment.transactionId!,
        isAnonymous: input.isAnonymous,
        donorMessage: input.donorMessage,
        receiptNumber: 'RCPT-${DateTime.now().millisecondsSinceEpoch}',
        donatedAt: DateTime.now(),
      );

      await _ref.read(donationRepositoryProvider).createDonation(donation);
      await _ref
          .read(campaignRepositoryProvider)
          .applyDonation(campaignId: campaign.id, amount: input.amount);

      state = AsyncValue.data(payment);
      return payment;
    } catch (e, st) {
      final failure = PaymentResult(success: false, message: e.toString());
      state = AsyncValue.error(e, st);
      return failure;
    }
  }
}

final donateControllerProvider =
    StateNotifierProvider.autoDispose<DonateController, AsyncValue<PaymentResult?>>((ref) {
  return DonateController(ref);
});
