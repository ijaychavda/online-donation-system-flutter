import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_collections.dart';
import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  AuthService({required this.auth, required this.firestore});

  Stream<User?> authStateChanges() => auth.authStateChanges();

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    final credential = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user?.updateDisplayName(fullName);
    final user = credential.user;
    if (user != null) {
      final profile = AppUser(
        userId: user.uid,
        fullName: fullName,
        email: email,
        phone: phone,
        role: UserRole.donor,
        createdAt: DateTime.now(),
      );
      await firestore
          .collection(AppCollections.users)
          .doc(user.uid)
          .set(profile.toJson(), SetOptions(merge: true));
    }
    return credential;
  }

  Future<void> sendPasswordReset(String email) async {
    await auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await auth.signOut();
  }

  Future<void> updateProfile({
    required String userId,
    required String fullName,
    String? phone,
    String? photoUrl,
  }) async {
    await firestore.collection(AppCollections.users).doc(userId).set({
      'fullName': fullName,
      'phone': phone,
      'profileImage': photoUrl,
    }, SetOptions(merge: true));
  }
}
