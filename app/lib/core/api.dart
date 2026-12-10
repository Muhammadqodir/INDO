import 'package:dio/dio.dart';

import 'config.dart';

/// An API error with the server's (already localized) message.
class ApiException implements Exception {
  ApiException(this.message, {this.status, this.fields = const {}, this.code});

  final String message;
  final int? status;
  final Map<String, String> fields;

  /// EZVIZ error code passed through by the API (e.g. 20007 offline).
  final String? code;

  bool get isNetwork => status == null;

  @override
  String toString() => message;
}

/// Thin wrapper over Dio for `/api/v1`. Adds the bearer token and the app
/// language; maps errors to [ApiException]; reports 401 to [onUnauthorized].
class Api {
  Api({required this.token, required this.language, required this.onUnauthorized})
    : dio = Dio(
        BaseOptions(
          baseUrl: '${AppConfig.apiBaseUrl}/api/v1',
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 60),
          headers: {'Accept': 'application/json'},
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final t = token();
          if (t != null) options.headers['Authorization'] = 'Bearer $t';
          options.headers['Accept-Language'] = language();
          handler.next(options);
        },
      ),
    );
  }

  final Dio dio;
  final String? Function() token;
  final String Function() language;
  final void Function() onUnauthorized;

  Future<dynamic> get(String path, [Map<String, dynamic>? query]) => _send(() => dio.get(path, queryParameters: query));

  Future<dynamic> post(String path, [Object? data, void Function(int, int)? onSendProgress]) =>
      _send(() => dio.post(path, data: data, onSendProgress: onSendProgress));

  Future<dynamic> put(String path, [Object? data]) => _send(() => dio.put(path, data: data));

  Future<dynamic> delete(String path) => _send(() => dio.delete(path));

  Future<dynamic> _send(Future<Response<dynamic>> Function() call) async {
    try {
      return (await call()).data;
    } on DioException catch (e) {
      final res = e.response;
      if (res == null) throw ApiException('network');
      if (res.statusCode == 401) onUnauthorized();
      final body = res.data;
      var message = 'HTTP ${res.statusCode}';
      final fields = <String, String>{};
      String? code;
      if (body is Map) {
        message = (body['message'] ?? message).toString();
        code = body['ezviz_code']?.toString();
        final errors = body['errors'];
        if (errors is Map) {
          errors.forEach((k, v) {
            if (v is List && v.isNotEmpty) fields[k.toString()] = v.first.toString();
          });
          if (fields.isNotEmpty) message = fields.values.first;
        }
      }
      throw ApiException(message, status: res.statusCode, fields: fields, code: code);
    }
  }
}
