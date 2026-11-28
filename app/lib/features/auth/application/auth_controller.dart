import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';
import '../domain/app_user.dart';

final authControllerProvider = AsyncNotifierProvider<AuthController, AppUser?>(
  AuthController.new,
);

/// Current signed-in user, or null when signed out.
///
/// Loading = restoring the session on app start; error = the server could
/// not be reached while restoring (the splash screen offers a retry).
class AuthController extends AsyncNotifier<AppUser?> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<AppUser?> build() async {
    ref.listen(sessionExpiredProvider, (_, _) => _expire());

    if (!await _repo.hasToken()) return null;

    try {
      return await _repo.me();
    } on UnauthorizedException {
      await _repo.clearLocalSession();
      return null;
    }
  }

  /// Throws [ApiException] on failure so the form can show field errors.
  /// State is only touched on success, so the router never flashes a splash.
  Future<void> login({required String login, required String password}) async {
    final user = await _repo.login(login: login, password: password);
    state = AsyncData(user);
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AsyncData(null);
  }

  void retry() => ref.invalidateSelf();

  /// Refresh the profile (e.g. after the admin edits their own account).
  void updateUser(AppUser user) {
    if (state.value?.id == user.id) state = AsyncData(user);
  }

  void _expire() {
    if (state.value == null) return;
    unawaited(_repo.clearLocalSession());
    state = const AsyncData(null);
  }
}
