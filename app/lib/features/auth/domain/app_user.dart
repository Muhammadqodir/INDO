import 'package:flutter/foundation.dart';

enum UserRole {
  admin,
  foreman;

  static UserRole fromJson(String value) =>
      values.firstWhere((r) => r.name == value, orElse: () => foreman);

  String toJson() => name;
}

@immutable
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.login,
    required this.role,
    required this.isActive,
    this.phone,
    this.lastLoginAt,
    this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as int,
    name: json['name'] as String,
    login: json['login'] as String,
    phone: json['phone'] as String?,
    role: UserRole.fromJson(json['role'] as String),
    isActive: json['is_active'] as bool,
    lastLoginAt: DateTime.tryParse(json['last_login_at'] as String? ?? ''),
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
  );

  final int id;
  final String name;
  final String login;
  final String? phone;
  final UserRole role;
  final bool isActive;
  final DateTime? lastLoginAt;
  final DateTime? createdAt;

  bool get isAdmin => role == UserRole.admin;

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.id == id &&
      other.name == name &&
      other.login == login &&
      other.phone == phone &&
      other.role == role &&
      other.isActive == isActive;

  @override
  int get hashCode => Object.hash(id, name, login, phone, role, isActive);
}
