import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_collections.dart';
import '../../domain/repositories/user_repository.dart';
import '../../models/app_user.dart';

class FirebaseUserRepository implements UserRepository {
  final FirebaseFirestore firestore;

  FirebaseUserRepository(this.firestore);

  @override
  Stream<AppUser?> watchUser(String userId) {
    return firestore
        .collection(AppCollections.users)
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? AppUser.fromJson(doc.data()!) : null);
  }

  @override
  Future<AppUser?> getUser(String userId) async {
    final doc = await firestore.collection(AppCollections.users).doc(userId).get();
    if (!doc.exists) return null;
    return AppUser.fromJson(doc.data()!);
  }

  @override
  Future<void> createUser(AppUser user) async {
    await firestore
        .collection(AppCollections.users)
        .doc(user.userId)
        .set(user.toJson(), SetOptions(merge: true));
  }

  @override
  Future<void> updateUser(AppUser user) async {
    await firestore
        .collection(AppCollections.users)
        .doc(user.userId)
        .set(user.toJson(), SetOptions(merge: true));
  }

  @override
  Stream<List<AppUser>> watchUsers() {
    return firestore
        .collection(AppCollections.users)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => AppUser.fromJson(doc.data())).toList());
  }
}
