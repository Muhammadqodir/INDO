import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ezviz/ezviz_api.dart';

/// INDO API host: `--dart-define=API_BASE_URL=http://127.0.0.1:8000` for local.
const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://api.indo.uz');

class LabUser {
  LabUser(this.raw);
  final Map<String, dynamic> raw;

  String get name => '${raw['name'] ?? ''}';
  String get login => '${raw['login'] ?? ''}';
  bool get isManager => raw['role'] == 'manager';
}

class EzvizSettings {
  EzvizSettings(this.raw);
  final Map<String, dynamic> raw;

  bool get configured => raw['configured'] == true;
  String? get appKey => raw['app_key'] as String?;

  /// `settings` (saved in the app) or `env` (server environment).
  String? get source => raw['source'] as String?;

  /// EZVIZ region id (global, us, eu, sg, in, sa); see [ezvizRegions].
  String? get region => raw['region'] as String?;
}

/// EZVIZ Open Platform regions. An AppKey only exists in its account's region.
const ezvizRegions = {
  'global': 'Global',
  'us': 'North America',
  'eu': 'Europe',
  'sg': 'Asia (Singapore)',
  'in': 'India',
  'sa': 'South America',
};

/// App state: the INDO session (Sanctum token) and every camera action.
/// The EZVIZ AppKey/AppSecret live on the INDO server, never on this device.
class LabController extends ChangeNotifier {
  LabController(this._prefs) {
    api.onUnauthorized = _dropSession;
  }

  static Future<LabController> load() async {
    final c = LabController(await SharedPreferences.getInstance());
    await c._restore();
    return c;
  }

  final SharedPreferences _prefs;
  final api = ServerApi(apiBaseUrl);

  LabUser? user;

  bool get signedIn => user != null;

  Future<void> _restore() async {
    // Camera Lab used to keep EZVIZ keys on the device; they now live on the server.
    for (final k in ['appKey', 'appSecret', 'region', 'token', 'codes']) {
      await _prefs.remove(k);
    }
    final token = _prefs.getString('session_token');
    final u = _prefs.getString('session_user');
    if (token != null && u != null) {
      api.token = token;
      user = LabUser(jsonDecode(u) as Map<String, dynamic>);
    }
  }

  Future<void> signIn(String login, String password) async {
    final json = await api.post('/auth/login', {
      'login': login,
      'password': password,
      'device_name': 'camera-lab${kIsWeb ? '-web' : ''}',
    });
    final u = LabUser((json['user'] as Map).cast<String, dynamic>());
    api.token = json['token'] as String;
    if (!u.isManager) {
      await api.post('/auth/logout').catchError((_) => <String, dynamic>{});
      api.token = null;
      throw EzvizException('403', 'Camera Lab is for INDO managers only.');
    }
    user = u;
    await _prefs.setString('session_token', api.token!);
    await _prefs.setString('session_user', jsonEncode(u.raw));
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await api.post('/auth/logout');
    } catch (_) {
      // Signing out locally is enough if the server can't be reached.
    }
    _dropSession();
  }

  void _dropSession() {
    if (user == null && api.token == null) return;
    api.token = null;
    user = null;
    _prefs.remove('session_token');
    _prefs.remove('session_user');
    notifyListeners();
  }

  // ---- EZVIZ keys (stored encrypted on the server; the secret is write-only).

  Future<EzvizSettings> ezvizSettings() async => EzvizSettings(await api.get('/ezviz/settings'));

  /// [region] null = let the server try every region.
  Future<EzvizSettings> saveEzvizKeys(String appKey, String appSecret, {String? region}) async =>
      EzvizSettings(await api.put('/ezviz/settings', {'app_key': appKey, 'app_secret': appSecret, 'region': region}));

  /// Token for EZVIZ's web player (EZUIKit streams straight from EZVIZ).
  Future<({String accessToken, String areaDomain})> playerToken() async {
    final json = await api.get('/cameras/player-token');
    return (accessToken: json['access_token'] as String, areaDomain: json['area_domain'] as String);
  }

  // ---- Cameras.

  Future<List<EzvizDevice>> devices() async {
    final json = await api.get('/cameras');
    return (json['data'] as List).cast<Map<String, dynamic>>().map(EzvizDevice.new).toList();
  }

  Future<({EzvizDevice device, List<EzvizChannel> channels, bool hasCode})> camera(String serial) async {
    final json = await api.get('/cameras/$serial');
    final channels = (json['channels'] as List? ?? []).cast<Map<String, dynamic>>().map(EzvizChannel.new).toList()
      ..sort((a, b) => a.no.compareTo(b.no));
    return (
      device: EzvizDevice((json['data'] as Map).cast<String, dynamic>()),
      channels: channels.isEmpty
          ? [
              EzvizChannel({'channelNo': 1}),
            ]
          : channels,
      hasCode: json['has_validate_code'] == true,
    );
  }

  Future<void> addDevice(String serial, String code, {String? name}) async {
    await api.post('/cameras', {
      'serial': serial,
      'validate_code': code,
      'name': name == null || name.trim().isEmpty ? null : name.trim(),
    });
    notifyListeners();
  }

  Future<void> deleteDevice(String serial) async {
    await api.delete('/cameras/$serial');
    notifyListeners();
  }

  Future<void> rename(String serial, String name) => api.put('/cameras/$serial', {'name': name});

  /// [code] is needed only if the server has no verification code for it yet.
  Future<void> setEncryption(String serial, {required bool on, String? code}) =>
      api.put('/cameras/$serial/encryption', {'enabled': on, 'validate_code': code});

  /// Short-lived live URL (the server asks EZVIZ for H.265).
  Future<String> liveUrl(
    String serial,
    int channelNo, {
    StreamProtocol protocol = StreamProtocol.hls,
    StreamQuality quality = StreamQuality.smooth,
  }) async {
    final json = await api.get('/cameras/$serial/live', {
      'channel': channelNo,
      'protocol': protocol.code,
      'quality': quality.code,
    });
    return json['url'] as String;
  }

  Future<String> capture(String serial, int channelNo) async {
    final json = await api.post('/cameras/$serial/capture', {'channel': channelNo});
    return json['url'] as String;
  }

  Future<void> ptzStart(String serial, int channelNo, PtzDirection d, {int speed = 1}) =>
      api.post('/cameras/$serial/ptz', {'action': 'start', 'channel': channelNo, 'direction': d.code, 'speed': speed});

  Future<void> ptzStop(String serial, int channelNo, [PtzDirection? d]) =>
      api.post('/cameras/$serial/ptz', {'action': 'stop', 'channel': channelNo, 'direction': d?.code});
}
