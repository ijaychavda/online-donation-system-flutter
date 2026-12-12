import '../../models/app_user.dart';

abstract class UserRepository {
  Stream<AppUser?> watchUser(String userId);
  Future<AppUser?> getUser(String userId);
  Future<void> createUser(AppUser user);
  Future<void> updateUser(AppUser user);
  Stream<List<AppUser>> watchUsers();
}
