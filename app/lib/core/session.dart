import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'models.dart';

/// Device-local settings: the sign-in token (secure storage), language and
/// the client's chosen project (shared preferences).
class LocalStore {
  LocalStore(this.prefs);
  final SharedPreferences prefs;
  static const _secure = FlutterSecureStorage();

  static Future<LocalStore> open() async => LocalStore(await SharedPreferences.getInstance());

  Future<String?> readToken() async {
    try {
      return await _secure.read(key: 'token');
    } catch (_) {
      return prefs.getString('token');
    }
  }

  Future<void> writeToken(String? token) async {
    try {
      token == null ? await _secure.delete(key: 'token') : await _secure.write(key: 'token', value: token);
    } catch (_) {
      // Secure storage is unavailable (e.g. some desktop/web setups).
      token == null ? await prefs.remove('token') : await prefs.setString('token', token);
    }
  }

  String? get language => prefs.getString('language');
  Future<void> setLanguage(String code) => prefs.setString('language', code);

  int? get projectId => prefs.getInt('project_id');
  Future<void> setProjectId(int id) => prefs.setInt('project_id', id);
}

final localStoreProvider = Provider<LocalStore>((ref) => throw UnimplementedError());

/// App language: uz (default), ru, en.
class LanguageController extends Notifier<String> {
  @override
  String build() => ref.read(localStoreProvider).language ?? 'uz';

  void set(String code) {
    state = code;
    ref.read(localStoreProvider).setLanguage(code);
  }
}

final languageProvider = NotifierProvider<LanguageController, String>(LanguageController.new);

enum AuthStatus { unknown, signedOut, signedIn }

@immutable
class AuthState {
  const AuthState(this.status, {this.user, this.token, this.offline = false});
  final AuthStatus status;
  final User? user;
  final String? token;

  /// Signed in before, but the server could not be reached at start.
  final bool offline;
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(_restore);
    return const AuthState(AuthStatus.unknown);
  }

  LocalStore get _store => ref.read(localStoreProvider);

  Future<void> _restore() async {
    final token = await _store.readToken();
    if (token == null) {
      state = const AuthState(AuthStatus.signedOut);
      return;
    }
    state = AuthState(AuthStatus.unknown, token: token);
    try {
      final me = await ref.read(apiProvider).get('/auth/me');
      state = AuthState(AuthStatus.signedIn, user: User(asMap(me)), token: token);
    } on ApiException catch (e) {
      if (e.isNetwork) {
        // Keep the session; the splash offers a retry.
        state = AuthState(AuthStatus.unknown, token: token, offline: true);
        return;
      }
      await signOut(remote: false);
    }
  }

  Future<void> retry() => _restore();

  Future<void> signIn(String login, String password) async {
    final res = asMap(await ref.read(apiProvider).post('/auth/login', {'login': login, 'password': password, 'device_name': defaultTargetPlatform.name}));
    final token = res['token'] as String;
    await _store.writeToken(token);
    state = AuthState(AuthStatus.signedIn, user: User(asMap(res['user'])), token: token);
  }

  void updateUser(User user) => state = AuthState(state.status, user: user, token: state.token);

  Future<void> signOut({bool remote = true}) async {
    if (remote && state.token != null) {
      try {
        await ref.read(apiProvider).post('/auth/logout');
      } catch (_) {}
    }
    await _store.writeToken(null);
    state = const AuthState(AuthStatus.signedOut);
  }

  /// Called by the API on 401.
  void expired() {
    if (state.status == AuthStatus.signedIn) signOut(remote: false);
  }
}

final authProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

final apiProvider = Provider<Api>(
  (ref) => Api(
    token: () => ref.read(authProvider).token,
    language: () => ref.read(languageProvider),
    onUnauthorized: () => ref.read(authProvider.notifier).expired(),
  ),
);
