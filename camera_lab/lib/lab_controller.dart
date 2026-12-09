import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ezviz/ezviz_api.dart';

/// App state: EZVIZ credentials, the cached token and per-camera
/// verification codes. Everything is kept in SharedPreferences on this
/// device only (it is a test tool — nothing goes into the repo).
class LabController extends ChangeNotifier {
  LabController(this._prefs);

  static Future<LabController> load() async {
    final c = LabController(await SharedPreferences.getInstance());
    c._restore();
    return c;
  }

  final SharedPreferences _prefs;
  final api = EzvizApi();

  String appKey = '';
  String _appSecret = '';
  EzvizRegion region = ezvizRegions.first;
  EzvizToken? token;
  Map<String, String> _codes = {};

  bool get connected => token != null;

  void _restore() {
    appKey = _prefs.getString('appKey') ?? '';
    _appSecret = _prefs.getString('appSecret') ?? '';
    region = regionById(_prefs.getString('region'));
    final t = _prefs.getString('token');
    token = t == null ? null : EzvizToken.fromJson(jsonDecode(t) as Map<String, dynamic>);
    final codes = _prefs.getString('codes');
    _codes = codes == null ? {} : Map<String, String>.from(jsonDecode(codes) as Map);
  }

  Future<void> connect({required String appKey, required String appSecret, required EzvizRegion region}) async {
    final t = await api.fetchToken(region, appKey, appSecret);
    this.appKey = appKey;
    _appSecret = appSecret;
    this.region = region;
    token = t;
    await _prefs.setString('appKey', appKey);
    await _prefs.setString('appSecret', appSecret);
    await _prefs.setString('region', region.id);
    await _prefs.setString('token', jsonEncode(t.toJson()));
    notifyListeners();
  }

  Future<void> disconnect() async {
    token = null;
    _appSecret = '';
    await _prefs.remove('appSecret');
    await _prefs.remove('token');
    notifyListeners();
  }

  Future<EzvizToken> freshToken({bool force = false}) async {
    final t = token;
    if (t != null && t.isFresh && !force) return t;
    if (appKey.isEmpty || _appSecret.isEmpty) {
      throw EzvizException('AUTH', 'Not connected to EZVIZ');
    }
    final next = await api.fetchToken(region, appKey, _appSecret);
    token = next;
    await _prefs.setString('token', jsonEncode(next.toJson()));
    return next;
  }

  /// Authenticated call; re-fetches the token once on 10002 (expired).
  Future<Map<String, dynamic>> call(String path, [Map<String, dynamic> params = const {}]) async {
    var t = await freshToken();
    try {
      return await api.post(t.areaDomain, path, {'accessToken': t.accessToken, ...params});
    } on EzvizException catch (e) {
      if (e.code != '10002') rethrow;
      t = await freshToken(force: true);
      return api.post(t.areaDomain, path, {'accessToken': t.accessToken, ...params});
    }
  }

  // ---- Verification codes (needed for encrypted video & encryption toggle).

  String? codeFor(String serial) => _codes[serial];

  Future<void> saveCode(String serial, String code) async {
    _codes[serial] = code;
    await _prefs.setString('codes', jsonEncode(_codes));
  }

  // ---- Devices.

  Future<List<EzvizDevice>> devices() async {
    final out = <EzvizDevice>[];
    for (var page = 0; page < 20; page++) {
      final json = await call('/api/lapp/device/list', {'pageStart': page, 'pageSize': 50});
      final list = (json['data'] as List? ?? []).cast<Map<String, dynamic>>();
      out.addAll(list.map(EzvizDevice.new));
      final total = (json['page'] as Map?)?['total'];
      if (list.length < 50 || (total is int && out.length >= total)) break;
    }
    return out;
  }

  Future<EzvizDevice> deviceInfo(String serial) async {
    final json = await call('/api/lapp/device/info', {'deviceSerial': serial});
    return EzvizDevice(json['data'] as Map<String, dynamic>);
  }

  Future<List<EzvizChannel>> channels(String serial) async {
    final json = await call('/api/lapp/device/camera/list', {'deviceSerial': serial});
    final list = (json['data'] as List? ?? []).cast<Map<String, dynamic>>();
    final channels = list.map(EzvizChannel.new).toList()..sort((a, b) => a.no.compareTo(b.no));
    return channels.isEmpty
        ? [
            EzvizChannel({'channelNo': 1}),
          ]
        : channels;
  }

  Future<void> addDevice(String serial, String code, {String? name}) async {
    try {
      await call('/api/lapp/device/add', {'deviceSerial': serial, 'validateCode': code});
    } on EzvizException catch (e) {
      // Already in this account — fine, keep going (rename, save code).
      if (e.code != '20017') rethrow;
    }
    await saveCode(serial, code);
    if (name != null && name.trim().isNotEmpty) await rename(serial, name.trim());
    notifyListeners();
  }

  Future<void> deleteDevice(String serial) async {
    await call('/api/lapp/device/delete', {'deviceSerial': serial});
    _codes.remove(serial);
    await _prefs.setString('codes', jsonEncode(_codes));
    notifyListeners();
  }

  Future<void> rename(String serial, String name) =>
      call('/api/lapp/device/name/update', {'deviceSerial': serial, 'deviceName': name});

  Future<void> setEncryption(String serial, {required bool on}) => call(
    on ? '/api/lapp/device/encrypt/on' : '/api/lapp/device/encrypt/off',
    {'deviceSerial': serial, 'validateCode': codeFor(serial)},
  );

  /// Live stream URL (v2 API). `code` lets EZVIZ decrypt an encrypted stream.
  Future<({String url, DateTime? expiresAt})> liveUrl(
    String serial,
    int channelNo, {
    StreamProtocol protocol = StreamProtocol.hls,
    StreamQuality quality = StreamQuality.smooth,
  }) async {
    final json = await call('/api/lapp/v2/live/address/get', {
      'deviceSerial': serial,
      'channelNo': channelNo,
      'protocol': protocol.code,
      'quality': quality.code,
      'expireTime': 3600, // seconds
      'code': codeFor(serial),
      // H7c (and most new EZVIZ models) encode H.265. Without this flag the
      // cloud serves a 512×288 H.264 placeholder saying "codec is not H264".
      'supportH265': 1,
    });
    final data = json['data'] as Map<String, dynamic>;
    final exp = data['expireTime'];
    return (
      url: data['url'] as String,
      expiresAt: exp is int ? DateTime.fromMillisecondsSinceEpoch(exp) : DateTime.tryParse('$exp'),
    );
  }

  Future<String> capture(String serial, int channelNo) async {
    final json = await call('/api/lapp/device/capture', {'deviceSerial': serial, 'channelNo': channelNo});
    return (json['data'] as Map)['picUrl'] as String;
  }

  Future<void> ptzStart(String serial, int channelNo, PtzDirection d, {int speed = 1}) => call(
    '/api/lapp/device/ptz/start',
    {'deviceSerial': serial, 'channelNo': channelNo, 'direction': d.code, 'speed': speed},
  );

  Future<void> ptzStop(String serial, int channelNo, [PtzDirection? d]) =>
      call('/api/lapp/device/ptz/stop', {'deviceSerial': serial, 'channelNo': channelNo, 'direction': d?.code});
}
