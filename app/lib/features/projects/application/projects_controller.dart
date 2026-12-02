import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/app_user.dart';
import '../../users/data/users_repository.dart';
import '../data/projects_repository.dart';
import '../domain/project.dart';
import '../domain/project_file.dart';

@immutable
class ProjectsFilter {
  const ProjectsFilter({this.search = '', this.status});

  final String search;
  final ProjectStatus? status;

  bool get isEmpty => search.isEmpty && status == null;

  @override
  bool operator ==(Object other) =>
      other is ProjectsFilter &&
      other.search == search &&
      other.status == status;

  @override
  int get hashCode => Object.hash(search, status);
}

final projectsFilterProvider =
    NotifierProvider<ProjectsFilterController, ProjectsFilter>(
      ProjectsFilterController.new,
    );

class ProjectsFilterController extends Notifier<ProjectsFilter> {
  @override
  ProjectsFilter build() => const ProjectsFilter();

  void setSearch(String value) =>
      state = ProjectsFilter(search: value.trim(), status: state.status);

  void setStatus(ProjectStatus? status) =>
      state = ProjectsFilter(search: state.search, status: status);
}

@immutable
class ProjectsListState {
  const ProjectsListState({
    required this.items,
    required this.total,
    required this.page,
    required this.hasMore,
    this.stageCounts,
    this.loadingMore = false,
  });

  final List<Project> items;

  /// Projects per stage across the search, ignoring the stage filter.
  final Map<ProjectStatus, int>? stageCounts;
  final int total;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  ProjectsListState copyWith({
    List<Project>? items,
    int? total,
    int? page,
    bool? hasMore,
    bool? loadingMore,
  }) => ProjectsListState(
    items: items ?? this.items,
    total: total ?? this.total,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    stageCounts: stageCounts,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

final projectsControllerProvider =
    AsyncNotifierProvider<ProjectsController, ProjectsListState>(
      ProjectsController.new,
    );

/// Paginated project list (all for admins, assigned ones for foremen).
class ProjectsController extends AsyncNotifier<ProjectsListState> {
  ProjectsRepository get _repo => ref.read(projectsRepositoryProvider);

  @override
  Future<ProjectsListState> build() async {
    final filter = ref.watch(projectsFilterProvider);
    final page = await _repo.list(search: filter.search, status: filter.status);
    return ProjectsListState(
      items: page.items,
      total: page.total,
      page: page.currentPage,
      hasMore: page.hasMore,
      stageCounts: _stageCounts(page.meta),
    );
  }

  static Map<ProjectStatus, int>? _stageCounts(Map<String, dynamic> meta) {
    final raw = meta['stage_counts'];
    if (raw is! Map) return null;
    return {
      for (final s in ProjectStatus.values)
        s: (raw[s.name] as num?)?.toInt() ?? 0,
    };
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;

    state = AsyncData(current.copyWith(loadingMore: true));
    final filter = ref.read(projectsFilterProvider);
    try {
      final next = await _repo.list(
        search: filter.search,
        status: filter.status,
        page: current.page + 1,
      );
      if (!ref.mounted) return;
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...next.items],
          total: next.total,
          page: next.currentPage,
          hasMore: next.hasMore,
          loadingMore: false,
        ),
      );
    } catch (_) {
      if (ref.mounted) state = AsyncData(current.copyWith(loadingMore: false));
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

/// One project with its foremen.
final projectProvider = FutureProvider.autoDispose.family<Project, int>(
  (ref, id) => ref.watch(projectsRepositoryProvider).get(id),
);

/// Files of a project, newest activity first, each with its latest version.
final projectFilesProvider = FutureProvider.autoDispose
    .family<List<ProjectFile>, int>(
      (ref, projectId) =>
          ref.watch(projectsRepositoryProvider).files(projectId),
    );

/// A file with its full version history.
final projectFileProvider = FutureProvider.autoDispose
    .family<ProjectFile, ({int projectId, int fileId})>(
      (ref, key) =>
          ref.watch(projectsRepositoryProvider).file(key.projectId, key.fileId),
    );

/// Every foreman account, for the assignment picker (admins only).
final foremenProvider = FutureProvider.autoDispose<List<AppUser>>((ref) async {
  final page = await ref
      .watch(usersRepositoryProvider)
      .list(role: UserRole.foreman, perPage: 100);
  return page.items;
});

final projectActionsProvider = Provider<ProjectActions>(ProjectActions.new);

/// Admin mutations. Each one refreshes the screens that show the result.
class ProjectActions {
  ProjectActions(this._ref);

  final Ref _ref;

  ProjectsRepository get _repo => _ref.read(projectsRepositoryProvider);

  void _projectChanged(int projectId) {
    _ref.invalidate(projectsControllerProvider);
    _ref.invalidate(projectProvider(projectId));
  }

  Future<Project> create(ProjectDraft draft) async {
    final project = await _repo.create(draft);
    _ref.invalidate(projectsControllerProvider);
    return project;
  }

  Future<Project> update(int id, ProjectDraft draft) async {
    final project = await _repo.update(id, draft);
    _projectChanged(id);
    return project;
  }

  Future<void> delete(int id) async {
    await _repo.delete(id);
    _ref.invalidate(projectsControllerProvider);
  }

  Future<Project> setForemen(int projectId, List<int> foremanIds) async {
    final project = await _repo.setForemen(projectId, foremanIds);
    _projectChanged(projectId);
    return project;
  }

  Future<ProjectFile> uploadFile(
    int projectId, {
    required PlatformFile file,
    required FileCategory category,
    String? name,
    String? note,
    ProgressCallback? onProgress,
  }) async {
    final result = await _repo.uploadFile(
      projectId,
      file: file,
      category: category,
      name: name,
      note: note,
      onProgress: onProgress,
    );
    _filesChanged(projectId);
    return result;
  }

  Future<ProjectFile> uploadVersion(
    int projectId,
    int fileId, {
    required PlatformFile file,
    String? note,
    ProgressCallback? onProgress,
  }) async {
    final result = await _repo.uploadVersion(
      projectId,
      fileId,
      file: file,
      note: note,
      onProgress: onProgress,
    );
    _filesChanged(projectId, fileId);
    return result;
  }

  Future<ProjectFile> updateFile(
    int projectId,
    int fileId, {
    String? name,
    FileCategory? category,
  }) async {
    final result = await _repo.updateFile(
      projectId,
      fileId,
      name: name,
      category: category,
    );
    _filesChanged(projectId, fileId);
    return result;
  }

  Future<void> deleteFile(int projectId, int fileId) async {
    await _repo.deleteFile(projectId, fileId);
    _filesChanged(projectId);
  }

  void _filesChanged(int projectId, [int? fileId]) {
    _projectChanged(projectId);
    _ref.invalidate(projectFilesProvider(projectId));
    if (fileId != null) {
      _ref.invalidate(
        projectFileProvider((projectId: projectId, fileId: fileId)),
      );
    }
  }
}
