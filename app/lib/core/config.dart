/// Build-time settings: `--dart-define=API_BASE_URL=https://api.example.com`.
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://api.indo.uz');
  static const version = '1.0.0';

  /// Help link on the profile (e.g. a Telegram chat): `--dart-define=SUPPORT_URL=…`.
  static const supportUrl = String.fromEnvironment('SUPPORT_URL');
}
