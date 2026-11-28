import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/paginated.dart';
import '../../auth/domain/app_user.dart';

final usersRepositoryProvider = Provider<UsersRepository>(
  (ref) => UsersRepository(ref.watch(dioProvider)),
);

/// Fields sent when creating or editing a user. Null = leave unchanged.
class UserDraft {
  const UserDraft({
    this.name,
    this.login,
    this.phone,
    this.role,
    this.isActive,
    this.password,
  });

  final String? name;
  final String? login;
  final String? phone;
  final UserRole? role;
  final bool? isActive;
  final String? password;

  Map<String, dynamic> toJson() => {
    'name': ?name,
    'login': ?login,
    // Empty string clears the phone.
    if (phone != null) 'phone': phone!.isEmpty ? null : phone,
    if (role != null) 'role': role!.toJson(),
    'is_active': ?isActive,
    if (password != null && password!.isNotEmpty) 'password': password,
  };
}

class UsersRepository {
  UsersRepository(this._dio);

  final Dio _dio;

  Future<Paginated<AppUser>> list({
    String? search,
    UserRole? role,
    int page = 1,
    int perPage = 30,
  }) => _guard(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/users',
      queryParameters: {
        'page': page,
        'per_page': perPage,
        if (search != null && search.isNotEmpty) 'search': search,
        if (role != null) 'role': role.toJson(),
      },
    );
    return Paginated.fromJson(res.data!, AppUser.fromJson);
  });

  Future<AppUser> create(UserDraft draft) => _guard(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/users',
      data: draft.toJson(),
    );
    return AppUser.fromJson(res.data!);
  });

  Future<AppUser> update(int id, UserDraft draft) => _guard(() async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '/users/$id',
      data: draft.toJson(),
    );
    return AppUser.fromJson(res.data!);
  });

  Future<void> delete(int id) => _guard(() => _dio.delete<void>('/users/$id'));

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
