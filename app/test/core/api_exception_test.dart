import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo/core/network/api_exception.dart';

DioException _error(int? status, [Object? data]) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    response: status == null
        ? null
        : Response<Object?>(
            requestOptions: options,
            statusCode: status,
            data: data,
          ),
  );
}

void main() {
  test('no response is a network error', () {
    expect(ApiException.fromDio(_error(null)), isA<NetworkException>());
  });

  test('422 exposes Laravel field errors', () {
    final e = ApiException.fromDio(
      _error(422, {
        'message': 'Login yoki parol noto‘g‘ri.',
        'errors': {
          'login': ['Login yoki parol noto‘g‘ri.'],
        },
      }),
    );

    expect(e, isA<ValidationException>());
    expect(
      (e as ValidationException).first('login'),
      'Login yoki parol noto‘g‘ri.',
    );
    expect(e.first('password'), isNull);
  });

  test('status codes map to typed errors', () {
    expect(ApiException.fromDio(_error(401)), isA<UnauthorizedException>());
    expect(ApiException.fromDio(_error(403, {'message': 'No'})).message, 'No');
    expect(ApiException.fromDio(_error(500, '<html>')), isA<ServerException>());
  });
}
