import 'package:flutter/foundation.dart';

/// Pipeline stage of a property development project.
enum ProjectStatus {
  design,
  approval,
  construction,
  finishing,
  ready;

  static ProjectStatus fromJson(String value) =>
      values.firstWhere((s) => s.name == value, orElse: () => design);

  String toJson() => name;
}

/// Foreman (prorab) as embedded in a project.
@immutable
class ProjectMember {
  const ProjectMember({
    required this.id,
    required this.name,
    required this.login,
    required this.isActive,
    this.phone,
  });

  factory ProjectMember.fromJson(Map<String, dynamic> json) => ProjectMember(
    id: json['id'] as int,
    name: json['name'] as String,
    login: json['login'] as String,
    phone: json['phone'] as String?,
    isActive: json['is_active'] as bool? ?? true,
  );

  final int id;
  final String name;
  final String login;
  final String? phone;
  final bool isActive;
}

@immutable
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.status,
    this.address,
    this.description,
    this.foremen = const [],
    this.filesCount = 0,
    this.coverUrl,
    this.updatedAt,
  });

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    id: json['id'] as int,
    name: json['name'] as String,
    address: json['address'] as String?,
    description: json['description'] as String?,
    status: ProjectStatus.fromJson(json['status'] as String),
    foremen: (json['foremen'] as List<dynamic>? ?? const [])
        .map((e) => ProjectMember.fromJson(e as Map<String, dynamic>))
        .toList(),
    filesCount: json['files_count'] as int? ?? 0,
    coverUrl: json['cover_url'] as String?,
    updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
  );

  final int id;
  final String name;
  final String? address;
  final String? description;
  final ProjectStatus status;
  final List<ProjectMember> foremen;
  final int filesCount;
  final String? coverUrl;
  final DateTime? updatedAt;
}
