import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';
import 'session.dart';

export 'models.dart';

/// Read side of the API as Riverpod providers. Screens watch these; after a
/// change, call [refreshProject] (or invalidate the specific provider).

final projectsProvider = FutureProvider.autoDispose<List<Project>>((ref) async {
  final json = await ref.watch(apiProvider).get('/projects');
  return asList(asMap(json)['data']).map(Project.new).toList();
});

final projectProvider = FutureProvider.autoDispose.family<ProjectDetail, int>((ref, id) async {
  return ProjectDetail(asMap(await ref.watch(apiProvider).get('/projects/$id')));
});

final stagesProvider = FutureProvider.autoDispose.family<List<Stage>, int>((ref, id) async {
  return asList(asMap(await ref.watch(apiProvider).get('/projects/$id/stages'))['data']).map(Stage.new).toList();
});

final updatesProvider = FutureProvider.autoDispose.family<List<ProjectUpdate>, int>((ref, id) async {
  return asList(asMap(await ref.watch(apiProvider).get('/projects/$id/updates'))['data']).map(ProjectUpdate.new).toList();
});

final filesProvider = FutureProvider.autoDispose.family<List<FileItem>, int>((ref, id) async {
  return asList(asMap(await ref.watch(apiProvider).get('/projects/$id/files'))['data']).map(FileItem.new).toList();
});

final fileProvider = FutureProvider.autoDispose.family<FileItem, int>((ref, id) async {
  return FileItem(asMap(await ref.watch(apiProvider).get('/files/$id')));
});

final financeProvider = FutureProvider.autoDispose.family<Finance, int>((ref, id) async {
  return Finance(asMap(await ref.watch(apiProvider).get('/projects/$id/finance')));
});

final estimateProvider = FutureProvider.autoDispose.family<Estimate, int>((ref, id) async {
  return Estimate(asMap(await ref.watch(apiProvider).get('/projects/$id/estimate')));
});

final estimateVersionsProvider = FutureProvider.autoDispose.family<List<Json>, int>((ref, id) async {
  return asList(asMap(await ref.watch(apiProvider).get('/projects/$id/estimate/versions'))['data']);
});

final paymentsProvider = FutureProvider.autoDispose.family<List<Payment>, int>((ref, id) async {
  return asList(asMap(await ref.watch(apiProvider).get('/projects/$id/payments'))['data']).map(Payment.new).toList();
});

/// Expenses, newest first, loaded page by page.
class ExpensePage {
  const ExpensePage(this.items, this.total, this.page, this.lastPage);
  final List<Expense> items;
  final int total;
  final int page;
  final int lastPage;
  bool get hasMore => page < lastPage;
}

class ExpensesNotifier extends AsyncNotifier<ExpensePage> {
  ExpensesNotifier(this.projectId);
  final int projectId;

  Future<ExpensePage> _load(int page) async {
    final json = asMap(await ref.read(apiProvider).get('/projects/$projectId/expenses', {'page': page, 'per_page': 30}));
    final meta = asMap(json['meta']);
    return ExpensePage(asList(json['data']).map(Expense.new).toList(), asInt(meta['total']), asInt(meta['current_page']), asInt(meta['last_page']));
  }

  @override
  Future<ExpensePage> build() {
    ref.watch(apiProvider);
    return _load(1);
  }

  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || !cur.hasMore || state.isLoading) return;
    final next = await _load(cur.page + 1);
    state = AsyncData(ExpensePage([...cur.items, ...next.items], next.total, next.page, next.lastPage));
  }
}

final expensesProvider = AsyncNotifierProvider.autoDispose.family<ExpensesNotifier, ExpensePage, int>(ExpensesNotifier.new);

final projectCamerasProvider = FutureProvider.autoDispose.family<List<ProjectCamera>, int>((ref, id) async {
  return asList(asMap(await ref.watch(apiProvider).get('/projects/$id/cameras'))['data']).map(ProjectCamera.new).toList();
});

final snapshotsProvider = FutureProvider.autoDispose.family<List<Json>, String>((ref, serial) async {
  return asList(asMap(await ref.watch(apiProvider).get('/cameras/$serial/snapshots'))['data']);
});

final notificationsProvider = FutureProvider.autoDispose<({List<AppNotification> items, int unread})>((ref) async {
  final json = asMap(await ref.watch(apiProvider).get('/notifications'));
  return (items: asList(json['data']).map(AppNotification.new).toList(), unread: asInt(json['unread']));
});

// ---- Manager.

final dashboardProvider = FutureProvider.autoDispose<Dashboard>((ref) async {
  return Dashboard(asMap(await ref.watch(apiProvider).get('/dashboard')));
});

final usersProvider = FutureProvider.autoDispose<List<User>>((ref) async {
  return asList(asMap(await ref.watch(apiProvider).get('/users'))['data']).map(User.new).toList();
});

final ezvizSettingsProvider = FutureProvider.autoDispose<Json>((ref) async {
  return asMap(await ref.watch(apiProvider).get('/ezviz/settings'));
});

final ezvizCamerasProvider = FutureProvider.autoDispose<List<EzvizCamera>>((ref) async {
  return asList(asMap(await ref.watch(apiProvider).get('/cameras'))['data']).map(EzvizCamera.new).toList();
});

/// Re-fetch everything shown for one project (after a change).
void refreshProject(WidgetRef ref, int projectId) {
  ref
    ..invalidate(projectProvider(projectId))
    ..invalidate(projectsProvider)
    ..invalidate(stagesProvider(projectId))
    ..invalidate(updatesProvider(projectId))
    ..invalidate(filesProvider(projectId))
    ..invalidate(financeProvider(projectId))
    ..invalidate(estimateProvider(projectId))
    ..invalidate(paymentsProvider(projectId))
    ..invalidate(expensesProvider(projectId))
    ..invalidate(dashboardProvider);
}

/// Builds a multipart upload from bytes (works on every platform).
MultipartFile multipart(List<int> bytes, String filename) => MultipartFile.fromBytes(bytes, filename: filename);
