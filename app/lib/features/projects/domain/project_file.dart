import 'package:flutter/foundation.dart';

enum FileCategory {
  render,
  structure,
  schema,
  other;

  static FileCategory fromJson(String value) =>
      values.firstWhere((c) => c.name == value, orElse: () => other);

  String toJson() => name;
}

/// One upload of a project file. Versions are numbered from 1.
@immutable
class FileVersion {
  const FileVersion({
    required this.id,
    required this.version,
    required this.originalName,
    required this.extension,
    required this.size,
    required this.isImage,
    required this.url,
    required this.downloadUrl,
    this.mime,
    this.note,
    this.uploadedBy,
    this.createdAt,
  });

  factory FileVersion.fromJson(Map<String, dynamic> json) {
    final uploader = json['uploaded_by'] as Map<String, dynamic>?;
    return FileVersion(
      id: json['id'] as int,
      version: json['version'] as int,
      originalName: json['original_name'] as String,
      extension: json['extension'] as String? ?? '',
      mime: json['mime'] as String?,
      size: json['size'] as int,
      note: json['note'] as String?,
      isImage: json['is_image'] as bool? ?? false,
      uploadedBy: uploader?['name'] as String?,
      url: json['url'] as String,
      downloadUrl: json['download_url'] as String,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }

  final int id;
  final int version;
  final String originalName;
  final String extension;
  final String? mime;
  final int size;
  final String? note;
  final bool isImage;
  final String? uploadedBy;

  /// Signed link that opens in the browser (images and PDFs inline).
  final String url;

  /// Signed link that always downloads.
  final String downloadUrl;
  final DateTime? createdAt;
}

/// A project document (render, drawing, schema) and its versions.
@immutable
class ProjectFile {
  const ProjectFile({
    required this.id,
    required this.projectId,
    required this.category,
    required this.name,
    required this.versionsCount,
    this.latest,
    this.versions = const [],
    this.updatedAt,
  });

  factory ProjectFile.fromJson(Map<String, dynamic> json) {
    final latest = json['latest'] as Map<String, dynamic>?;
    return ProjectFile(
      id: json['id'] as int,
      projectId: json['project_id'] as int,
      category: FileCategory.fromJson(json['category'] as String),
      name: json['name'] as String,
      versionsCount: json['versions_count'] as int? ?? 0,
      latest: latest == null ? null : FileVersion.fromJson(latest),
      versions: (json['versions'] as List<dynamic>? ?? const [])
          .map((e) => FileVersion.fromJson(e as Map<String, dynamic>))
          .toList(),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
    );
  }

  final int id;
  final int projectId;
  final FileCategory category;
  final String name;
  final int versionsCount;
  final FileVersion? latest;

  /// Full history, newest first. Only filled on the file detail endpoint.
  final List<FileVersion> versions;
  final DateTime? updatedAt;
}
