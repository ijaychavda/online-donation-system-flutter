import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/providers.dart';
import '../../models/app_user.dart';

final usersProvider = StreamProvider<List<AppUser>>((ref) {
  return ref.watch(userRepositoryProvider).watchUsers();
});
