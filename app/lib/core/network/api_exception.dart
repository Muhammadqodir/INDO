import 'package:dio/dio.dart';

/// Errors the UI knows how to show. Repositories throw only these.
sealed class ApiException implements Exception {
  const ApiException([this.message]);

  /// Server-provided, already localized message (may be null).
  final String? message;

  factory ApiException.fromDio(DioException e) {
    final response = e.response;
    if (response == null) return const NetworkException();

    final data = response.data;
    final body = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};
    final message = body['message'] as String?;

    return switch (response.statusCode) {
      401 => UnauthorizedException(message),
      403 => ForbiddenException(message),
      422 => ValidationException(message, _parseErrors(body['errors'])),
      _ => ServerException(message),
    };
  }

  static Map<String, List<String>> _parseErrors(Object? raw) {
    if (raw is! Map<String, dynamic>) return const {};
    return raw.map(
      (field, messages) => MapEntry(
        field,
        messages is List ? messages.map((m) => '$m').toList() : ['$messages'],
      ),
    );
  }
}

final class NetworkException extends ApiException {
  const NetworkException();
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message]);
}

final class ForbiddenException extends ApiException {
  const ForbiddenException([super.message]);
}

final class ServerException extends ApiException {
  const ServerException([super.message]);
}

final class ValidationException extends ApiException {
  const ValidationException(super.message, this.errors);

  /// Field name → messages, as returned by Laravel.
  final Map<String, List<String>> errors;

  String? first(String field) => errors[field]?.firstOrNull;
}
