import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/firebase_campaign_repository.dart';
import '../data/repositories/firebase_donation_repository.dart';
import '../data/repositories/firebase_notification_repository.dart';
import '../data/repositories/firebase_user_repository.dart';
import '../domain/repositories/campaign_repository.dart';
import '../domain/repositories/donation_repository.dart';
import '../domain/repositories/notification_repository.dart';
import '../domain/repositories/user_repository.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../services/payment/razorpay_service.dart';
import '../routes/app_router.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);
final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
final firebaseStorageProvider = Provider<FirebaseStorage>((ref) => FirebaseStorage.instance);
final firebaseMessagingProvider = Provider<FirebaseMessaging>((ref) => FirebaseMessaging.instance);

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    auth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firestoreProvider),
  );
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(firebaseStorageProvider));
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(
    messaging: ref.watch(firebaseMessagingProvider),
    firestore: ref.watch(firestoreProvider),
  );
});

final paymentServiceProvider = Provider<RazorpayService>((ref) => RazorpayService());

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return FirebaseUserRepository(ref.watch(firestoreProvider));
});

final campaignRepositoryProvider = Provider<CampaignRepository>((ref) {
  return FirebaseCampaignRepository(ref.watch(firestoreProvider));
});

final donationRepositoryProvider = Provider<DonationRepository>((ref) {
  return FirebaseDonationRepository(ref.watch(firestoreProvider));
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return FirebaseNotificationRepository(ref.watch(firestoreProvider));
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});

final userProfileProvider = StreamProvider<AppUser?>((ref) {
  final auth = ref.watch(authStateProvider).value;
  if (auth == null) return const Stream.empty();
  return ref.watch(userRepositoryProvider).watchUser(auth.uid);
});

final onboardingSeenProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('onboarding_seen') ?? false;
});

class OnboardingActions {
  OnboardingActions(this._ref);

  final Ref _ref;

  Future<void> markSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    _ref.invalidate(onboardingSeenProvider);
  }
}

final onboardingActionsProvider = Provider<OnboardingActions>((ref) {
  return OnboardingActions(ref);
});

final routerProvider = Provider((ref) => createRouter(ref));
