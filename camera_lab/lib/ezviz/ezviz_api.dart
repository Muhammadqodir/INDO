// Minimal client for the EZVIZ Open Platform HTTP API (international).
//
// Flow: POST {regionHost}/api/lapp/token/get with appKey + appSecret →
// accessToken (7 days) + areaDomain. Every other call is a form POST to
// {areaDomain}/api/lapp/... with `accessToken`; success is `code == "200"`.
//
// This is a test tool: the app talks to EZVIZ directly with the AppSecret.
// In INDO proper the secret stays on the Laravel API, which hands the app
// short-lived stream URLs only.
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class EzvizRegion {
  const EzvizRegion(this.id, this.label, this.host);
  final String id;
  final String label;
  final String host;
}

const ezvizRegions = [
  EzvizRegion('global', 'Global (auto-detect)', 'https://open.ezvizlife.com'),
  EzvizRegion('eu', 'Europe', 'https://ieuopen.ezvizlife.com'),
  EzvizRegion('sg', 'Asia (Singapore)', 'https://isgpopen.ezvizlife.com'),
  EzvizRegion('in', 'India', 'https://iindiaopen.ezvizlife.com'),
  EzvizRegion('us', 'North America', 'https://iusopen.ezvizlife.com'),
  EzvizRegion('sa', 'South America', 'https://isaopen.ezvizlife.com'),
];

EzvizRegion regionById(String? id) => ezvizRegions.firstWhere((r) => r.id == id, orElse: () => ezvizRegions.first);

class EzvizException implements Exception {
  EzvizException(this.code, this.message);
  final String code;
  final String message;

  /// Human hint for the codes we are likely to hit while testing.
  String? get hint => _hints[code];

  static const _hints = {
    '10001': 'A parameter is missing or malformed.',
    '10002': 'Access token expired — reconnecting should fix it.',
    '10005': 'This AppKey is frozen.',
    '10017': 'AppKey not found — check the region and the AppKey.',
    '10030': 'AppKey and AppSecret do not match.',
    '10028': 'Daily snapshot limit reached for this AppKey.',
    '20002': 'Device not found — check the serial, and that the camera is online and registered.',
    '20007': 'The camera is offline.',
    '20008': 'The camera did not answer in time.',
    '20010': 'Wrong verification code (6 capital letters on the camera label).',
    '20013': 'The camera is bound to another EZVIZ account (a factory reset does not unbind it). Delete it in the EZVIZ app on that account, or connect Camera Lab with that account.',
    '20014': 'Wrong serial number.',
    '20017': 'The camera is already in this account.',
    '20018': 'This account does not own the camera.',
    '20032': 'This channel does not exist.',
    '60000': 'The camera does not support pan/tilt.',
    '60002': 'Pan/tilt reached its limit in that direction.',
    '60003': 'Pan/tilt reached its limit in that direction.',
    '60004': 'Pan/tilt reached its limit in that direction.',
    '60005': 'Pan/tilt reached its limit in that direction.',
    '60016': 'Video encryption is already in that state.',
    '60019': 'Video is encrypted — turn encryption off or pass the verification code.',
    '60020': 'The camera does not support this command.',
  };

  @override
  String toString() => hint == null ? '$message ($code)' : '$message ($code). $hint';
}

class EzvizToken {
  const EzvizToken({required this.accessToken, required this.expiresAt, required this.areaDomain});
  final String accessToken;
  final DateTime expiresAt;
  final String areaDomain;

  bool get isFresh => DateTime.now().isBefore(expiresAt.subtract(const Duration(hours: 1)));

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'expiresAt': expiresAt.millisecondsSinceEpoch,
    'areaDomain': areaDomain,
  };

  static EzvizToken? fromJson(Map<String, dynamic>? j) {
    if (j == null || j['accessToken'] == null) return null;
    return EzvizToken(
      accessToken: j['accessToken'] as String,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(j['expiresAt'] as int),
      areaDomain: j['areaDomain'] as String,
    );
  }
}

class EzvizDevice {
  EzvizDevice(this.raw);
  final Map<String, dynamic> raw;

  String get serial => '${raw['deviceSerial'] ?? ''}';
  String get name => '${raw['deviceName'] ?? serial}';
  String get model => '${raw['deviceType'] ?? raw['model'] ?? ''}';
  bool get online => '${raw['status']}' == '1';
  String get firmware => '${raw['deviceVersion'] ?? ''}';

  /// `null` when the list did not say.
  bool? get encrypted => raw['isEncrypt'] == null ? null : '${raw['isEncrypt']}' == '1';
}

class EzvizChannel {
  EzvizChannel(this.raw);
  final Map<String, dynamic> raw;

  int get no => int.tryParse('${raw['channelNo']}') ?? 1;
  String get name => '${raw['channelName'] ?? 'Channel $no'}';
  bool get online => raw['status'] == null || '${raw['status']}' == '1';
  bool? get encrypted => raw['isEncrypt'] == null ? null : '${raw['isEncrypt']}' == '1';
}

enum StreamProtocol {
  ezopen(1, 'ezopen'),
  hls(2, 'HLS'),
  rtmp(3, 'RTMP'),
  flv(4, 'FLV');

  const StreamProtocol(this.code, this.label);
  final int code;
  final String label;
}

/// 1 = HD, 2 = smooth (sub-stream). Smooth is cheaper on mobile data.
enum StreamQuality {
  hd(1, 'HD'),
  smooth(2, 'Smooth');

  const StreamQuality(this.code, this.label);
  final int code;
  final String label;
}

enum PtzDirection {
  up(0),
  down(1),
  left(2),
  right(3),
  upLeft(4),
  downLeft(5),
  upRight(6),
  downRight(7),
  zoomIn(8),
  zoomOut(9);

  const PtzDirection(this.code);
  final int code;
}

class ApiLogEntry {
  ApiLogEntry({
    required this.at,
    required this.path,
    required this.params,
    this.code,
    this.message,
    this.ms,
    this.body,
  });
  final DateTime at;
  final String path;
  final Map<String, dynamic> params;
  final String? code;
  final String? message;
  final int? ms;
  final String? body;

  bool get ok => code == '200';
}

/// Raw API access. Token handling and persistence live in `LabController`.
class EzvizApi {
  EzvizApi()
    : _dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
          contentType: Headers.formUrlEncodedContentType,
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
        ),
      );

  final Dio _dio;

  /// Newest last; the log screen reverses it.
  final log = ValueNotifier<List<ApiLogEntry>>([]);

  static const _secretKeys = {'appSecret', 'accessToken', 'validateCode', 'code'};

  Future<Map<String, dynamic>> post(String host, String path, Map<String, dynamic> params) async {
    final started = DateTime.now();
    final redacted = {
      for (final e in params.entries)
        if (e.value != null) e.key: _secretKeys.contains(e.key) ? _mask('${e.value}') : e.value,
    };
    try {
      final res = await _dio.post<String>(
        '$host$path',
        data: {
          for (final e in params.entries)
            if (e.value != null) e.key: '${e.value}',
        },
      );
      final ms = DateTime.now().difference(started).inMilliseconds;
      Map<String, dynamic> json;
      try {
        json = jsonDecode(res.data ?? '') as Map<String, dynamic>;
      } catch (_) {
        _add(
          ApiLogEntry(
            at: started,
            path: path,
            params: redacted,
            code: 'HTTP ${res.statusCode}',
            ms: ms,
            body: res.data,
          ),
        );
        throw EzvizException('HTTP ${res.statusCode}', 'Unexpected response from EZVIZ');
      }
      final code = '${json['code'] ?? json['meta']?['code'] ?? ''}';
      final msg = '${json['msg'] ?? json['meta']?['message'] ?? ''}';
      _add(
        ApiLogEntry(
          at: started,
          path: path,
          params: redacted,
          code: code,
          message: msg,
          ms: ms,
          body: _redactBody(res.data ?? ''),
        ),
      );
      if (code != '200') throw EzvizException(code, msg.isEmpty ? 'EZVIZ error' : msg);
      return json;
    } on DioException catch (e) {
      _add(ApiLogEntry(at: started, path: path, params: redacted, code: 'NET', message: e.message));
      throw EzvizException('NET', 'Network error: ${e.message ?? e.type.name}');
    }
  }

  Future<EzvizToken> fetchToken(EzvizRegion region, String appKey, String appSecret) async {
    final json = await post(region.host, '/api/lapp/token/get', {'appKey': appKey, 'appSecret': appSecret});
    final data = json['data'] as Map<String, dynamic>;
    final expire = data['expireTime'];
    return EzvizToken(
      accessToken: data['accessToken'] as String,
      // expireTime is an epoch in ms; fall back to the documented 7 days.
      expiresAt: expire is int
          ? DateTime.fromMillisecondsSinceEpoch(expire)
          : DateTime.now().add(const Duration(days: 7)),
      areaDomain: (data['areaDomain'] as String?)?.replaceAll(RegExp(r'/$'), '') ?? region.host,
    );
  }

  void _add(ApiLogEntry e) {
    final next = [...log.value, e];
    log.value = next.length > 200 ? next.sublist(next.length - 200) : next;
  }

  static String _mask(String v) => v.length <= 4 ? '••••' : '${v.substring(0, 4)}••••';

  static String _redactBody(String body) =>
      body.replaceAllMapped(RegExp(r'"accessToken"\s*:\s*"([^"]{4})[^"]*"'), (m) => '"accessToken":"${m[1]}••••"');
}
