// Camera Lab talks to the INDO API (api.indo.uz), which holds the EZVIZ
// AppKey/AppSecret and calls the EZVIZ Open Platform for us. Camera payloads
// are EZVIZ's own fields (deviceSerial, deviceName, status, isEncrypt, …).
// Access: INDO admin accounts (login + password → Sanctum bearer token).
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class EzvizException implements Exception {
  EzvizException(this.code, this.message);
  final String code;
  final String message;

  /// Human hint for the codes we are likely to hit while testing.
  String? get hint => _hints[code];

  static const _hints = {
    '10001': 'A parameter is missing or malformed.',
    '10005': 'This AppKey is frozen.',
    '10017': 'AppKey not found — check the AppKey, or pick the region the EZVIZ account was registered in.',
    '10030': 'AppKey and AppSecret do not match.',
    '10028': 'Daily snapshot limit reached for this AppKey.',
    '20002': 'Device not found — check the serial, and that the camera is online and registered.',
    '20007': 'The camera is offline.',
    '20008': 'The camera did not answer in time.',
    '20010': 'Wrong verification code (6 capital letters on the camera label).',
    '20013': 'The camera is bound to another EZVIZ account (a factory reset does not unbind it). Delete it in the EZVIZ app on that account first.',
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
    '60019': 'Video is encrypted — turn encryption off (menu ⋯).',
    'not_configured': 'Open ⋯ → EZVIZ keys on the camera list to add them.',
    '60020': 'The camera does not support this command.',
  };

  @override
  String toString() => hint == null ? '$message ($code)' : '$message ($code). $hint';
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

  bool get ok => code == '200' || code == '201';
}

/// HTTP client for the INDO API with an in-app request log.
class ServerApi {
  ServerApi(this.baseUrl)
    : _dio = Dio(
        BaseOptions(
          baseUrl: '$baseUrl/api/v1',
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 40),
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
          headers: {'Accept': 'application/json', 'Accept-Language': 'en'},
        ),
      );

  final String baseUrl;
  final Dio _dio;
  String? token;

  /// Called on 401 so the app can drop the session.
  VoidCallback? onUnauthorized;

  /// Newest last; the log screen reverses it.
  final log = ValueNotifier<List<ApiLogEntry>>([]);

  static const _secretKeys = {'password', 'app_secret', 'validate_code', 'access_token'};

  Future<Map<String, dynamic>> get(String path, [Map<String, dynamic>? query]) => send('GET', path, query: query);
  Future<Map<String, dynamic>> post(String path, [Map<String, dynamic>? body]) => send('POST', path, body: body);
  Future<Map<String, dynamic>> put(String path, [Map<String, dynamic>? body]) => send('PUT', path, body: body);
  Future<Map<String, dynamic>> delete(String path) => send('DELETE', path);

  Future<Map<String, dynamic>> send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
  }) async {
    final started = DateTime.now();
    final params = {...?query, ...?body}..removeWhere((_, v) => v == null);
    final redacted = {for (final e in params.entries) e.key: _secretKeys.contains(e.key) ? '••••' : e.value};
    void add(String code, {String? message, String? responseBody}) => _add(
      ApiLogEntry(
        at: started,
        path: '$method $path',
        params: redacted,
        code: code,
        message: message,
        ms: DateTime.now().difference(started).inMilliseconds,
        body: responseBody == null ? null : _redact(responseBody),
      ),
    );

    Response<String> res;
    try {
      res = await _dio.request<String>(
        path,
        queryParameters: query?..removeWhere((_, v) => v == null),
        data: body?..removeWhere((_, v) => v == null),
        options: Options(method: method, headers: {if (token != null) 'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      add('NET', message: e.message);
      throw EzvizException('NET', 'Cannot reach the INDO server: ${e.message ?? e.type.name}');
    }

    final status = res.statusCode ?? 0;
    Map<String, dynamic> json;
    try {
      json = (jsonDecode(res.data ?? '{}') as Map).cast<String, dynamic>();
    } catch (_) {
      add('HTTP $status', responseBody: res.data);
      throw EzvizException('HTTP $status', 'Unexpected response from the server');
    }

    final ezvizCode = json['ezviz_code'] as String?;
    final message = json['message'] as String?;
    add(ezvizCode ?? '$status', message: message, responseBody: res.data);
    if (status >= 200 && status < 300) return json;

    if (status == 401) {
      onUnauthorized?.call();
      throw EzvizException('401', 'Session expired — sign in again.');
    }
    if (status == 403) throw EzvizException('403', 'Only administrators can manage cameras.');
    if (ezvizCode != null) throw EzvizException(ezvizCode, message ?? 'EZVIZ error');
    final errors = json['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      throw EzvizException('$status', first is List && first.isNotEmpty ? '${first.first}' : '$first');
    }
    throw EzvizException('$status', message ?? 'Server error');
  }

  void _add(ApiLogEntry e) {
    final next = [...log.value, e];
    log.value = next.length > 200 ? next.sublist(next.length - 200) : next;
  }

  static String _redact(String body) =>
      body.replaceAllMapped(RegExp(r'"(access_token|token)"\s*:\s*"([^"]{4})[^"]*"'), (m) => '"${m[1]}":"${m[2]}••••"');
}
