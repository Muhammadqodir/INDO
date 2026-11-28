import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/paginated.dart';
import '../domain/project.dart';
import '../domain/project_file.dart';

final projectsRepositoryProvider = Provider<ProjectsRepository>(
  (ref) => ProjectsRepository(ref.watch(dioProvider)),
);

/// Fields sent when creating or editing a project. Null = leave unchanged.
class ProjectDraft {
  const ProjectDraft({this.name, this.address, this.description, this.status});

  final String? name;
  final String? address;
  final String? description;
  final ProjectStatus? status;

  Map<String, dynamic> toJson() => {
    'name': ?name,
    // Empty string clears the field.
    if (address != null) 'address': address!.isEmpty ? null : address,
    if (description != null)
      'description': description!.isEmpty ? null : description,
    if (status != null) 'status': status!.toJson(),
  };
}

/// Upload progress, 0..1.
typedef ProgressCallback = void Function(double progress);

class ProjectsRepository {
  ProjectsRepository(this._dio);

  final Dio _dio;

  // Uploads of big drawings can take a while on site connections.
  static const _uploadTimeout = Duration(minutes: 30);

  Future<Paginated<Project>> list({
    String? search,
    ProjectStatus? status,
    int page = 1,
    int perPage = 20,
  }) => _guard(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/projects',
      queryParameters: {
        'page': page,
        'per_page': perPage,
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null) 'status': status.toJson(),
      },
    );
    return Paginated.fromJson(res.data!, Project.fromJson);
  });

  Future<Project> get(int id) => _guard(() async {
    final res = await _dio.get<Map<String, dynamic>>('/projects/$id');
    return Project.fromJson(res.data!);
  });

  Future<Project> create(ProjectDraft draft) => _guard(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/projects',
      data: draft.toJson(),
    );
    return Project.fromJson(res.data!);
  });

  Future<Project> update(int id, ProjectDraft draft) => _guard(() async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '/projects/$id',
      data: draft.toJson(),
    );
    return Project.fromJson(res.data!);
  });

  Future<void> delete(int id) =>
      _guard(() => _dio.delete<void>('/projects/$id'));

  Future<Project> setForemen(int projectId, List<int> foremanIds) =>
      _guard(() async {
        final res = await _dio.put<Map<String, dynamic>>(
          '/projects/$projectId/foremen',
          data: {'foreman_ids': foremanIds},
        );
        return Project.fromJson(res.data!);
      });

  Future<List<ProjectFile>> files(int projectId) => _guard(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/projects/$projectId/files',
    );
    return (res.data!['data'] as List<dynamic>)
        .map((e) => ProjectFile.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  Future<ProjectFile> file(int projectId, int fileId) => _guard(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/projects/$projectId/files/$fileId',
    );
    return ProjectFile.fromJson(res.data!);
  });

  Future<ProjectFile> uploadFile(
    int projectId, {
    required PlatformFile file,
    required FileCategory category,
    String? name,
    String? note,
    ProgressCallback? onProgress,
  }) => _upload(
    '/projects/$projectId/files',
    file: file,
    fields: {
      'category': category.toJson(),
      if (name != null && name.isNotEmpty) 'name': name,
      if (note != null && note.isNotEmpty) 'note': note,
    },
    onProgress: onProgress,
  );

  Future<ProjectFile> uploadVersion(
    int projectId,
    int fileId, {
    required PlatformFile file,
    String? note,
    ProgressCallback? onProgress,
  }) => _upload(
    '/projects/$projectId/files/$fileId/versions',
    file: file,
    fields: {if (note != null && note.isNotEmpty) 'note': note},
    onProgress: onProgress,
  );

  Future<ProjectFile> updateFile(
    int projectId,
    int fileId, {
    String? name,
    FileCategory? category,
  }) => _guard(() async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '/projects/$projectId/files/$fileId',
      data: {
        'name': ?name,
        if (category != null) 'category': category.toJson(),
      },
    );
    return ProjectFile.fromJson(res.data!);
  });

  Future<void> deleteFile(int projectId, int fileId) =>
      _guard(() => _dio.delete<void>('/projects/$projectId/files/$fileId'));

  Future<ProjectFile> _upload(
    String path, {
    required PlatformFile file,
    required Map<String, String> fields,
    ProgressCallback? onProgress,
  }) => _guard(() async {
    final length = await file.length() ?? (await file.readAsBytes()).length;
    final form = FormData.fromMap({
      ...fields,
      'file': MultipartFile.fromStream(
        file.readAsByteStream,
        length,
        filename: file.name,
      ),
    });
    final res = await _dio.post<Map<String, dynamic>>(
      path,
      data: form,
      options: Options(
        sendTimeout: _uploadTimeout,
        receiveTimeout: _uploadTimeout,
      ),
      onSendProgress: onProgress == null
          ? null
          : (sent, total) {
              if (total > 0) onProgress(sent / total);
            },
    );
    return ProjectFile.fromJson(res.data!);
  });

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
