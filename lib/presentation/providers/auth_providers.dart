import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/providers.dart';

class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  Future<void> signIn(String email, String password) async {
    if (state.isLoading) return;
    state = const AsyncValue.loading();
    try {
      await _ref.read(authServiceProvider).signIn(
            email: email,
            password: password,
          );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signUp(String name, String email, String password, String phone) async {
    if (state.isLoading) return;
    state = const AsyncValue.loading();
    try {
      await _ref.read(authServiceProvider).signUp(
            email: email,
            password: password,
            fullName: name,
            phone: phone.isEmpty ? null : phone,
          );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    if (state.isLoading) return;
    state = const AsyncValue.loading();
    try {
      await _ref.read(authServiceProvider).sendPasswordReset(email);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signOut() async {
    await _ref.read(authServiceProvider).signOut();
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref);
});
