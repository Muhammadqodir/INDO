import 'package:flutter/foundation.dart';

/// Build-time configuration.
///
/// Override the API host with:
/// `flutter run --dart-define=API_BASE_URL=https://api.indo.uz`
abstract final class AppConfig {
  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Base URL of the versioned REST API, e.g. `http://localhost:8000/api/v1`.
  static String get apiBaseUrl {
    final host = _apiBaseUrl.isNotEmpty ? _apiBaseUrl : _localHost;
    return '$host/api/v1';
  }

  // The Android emulator reaches the host machine through 10.0.2.2.
  static String get _localHost =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8000'
      : 'http://localhost:8000';
}
