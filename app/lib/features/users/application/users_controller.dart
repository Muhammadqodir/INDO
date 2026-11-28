import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/app_user.dart';
import '../data/users_repository.dart';

@immutable
class UsersFilter {
  const UsersFilter({this.search = '', this.role});

  final String search;
  final UserRole? role;

  UsersFilter copyWith({String? search, UserRole? Function()? role}) =>
      UsersFilter(
        search: search ?? this.search,
        role: role != null ? role() : this.role,
      );

  @override
  bool operator ==(Object other) =>
      other is UsersFilter && other.search == search && other.role == role;

  @override
  int get hashCode => Object.hash(search, role);
}

@immutable
class UsersPage {
  const UsersPage({
    required this.items,
    required this.total,
    required this.page,
    required this.hasMore,
    this.loadingMore = false,
  });

  final List<AppUser> items;
  final int total;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  UsersPage copyWith({
    List<AppUser>? items,
    int? total,
    int? page,
    bool? hasMore,
    bool? loadingMore,
  }) => UsersPage(
    items: items ?? this.items,
    total: total ?? this.total,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

final usersFilterProvider =
    NotifierProvider<UsersFilterController, UsersFilter>(
      UsersFilterController.new,
    );

class UsersFilterController extends Notifier<UsersFilter> {
  @override
  UsersFilter build() => const UsersFilter();

  void setSearch(String value) => state = state.copyWith(search: value.trim());

  void setRole(UserRole? role) => state = state.copyWith(role: () => role);
}

final usersControllerProvider =
    AsyncNotifierProvider<UsersController, UsersPage>(UsersController.new);

/// Paginated people list; reloads whenever the filter changes.
class UsersController extends AsyncNotifier<UsersPage> {
  UsersRepository get _repo => ref.read(usersRepositoryProvider);

  @override
  Future<UsersPage> build() async {
    final filter = ref.watch(usersFilterProvider);
    final page = await _repo.list(search: filter.search, role: filter.role);
    return UsersPage(
      items: page.items,
      total: page.total,
      page: page.currentPage,
      hasMore: page.hasMore,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;

    state = AsyncData(current.copyWith(loadingMore: true));
    final filter = ref.read(usersFilterProvider);
    try {
      final next = await _repo.list(
        search: filter.search,
        role: filter.role,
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

  Future<AppUser> create(UserDraft draft) async {
    final user = await _repo.create(draft);
    ref.invalidateSelf();
    return user;
  }

  Future<AppUser> save(int id, UserDraft draft) async {
    final user = await _repo.update(id, draft);
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current.copyWith(
          items: [for (final u in current.items) u.id == id ? user : u],
        ),
      );
    }
    return user;
  }

  Future<void> delete(int id) async {
    await _repo.delete(id);
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current.copyWith(
          items: current.items.where((u) => u.id != id).toList(),
          total: current.total - 1,
        ),
      );
    }
  }
}
