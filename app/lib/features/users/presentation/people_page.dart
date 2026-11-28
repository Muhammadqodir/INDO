import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/widgets/app_avatar.dart';
import '../../../core/ui/widgets/app_badge.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_card.dart';
import '../../../core/ui/widgets/app_page.dart';
import '../../../core/ui/widgets/app_text_field.dart';
import '../../../core/ui/widgets/empty_state.dart';
import '../../../core/ui/widgets/feedback.dart';
import '../../../core/ui/widgets/page_header.dart';
import '../../../core/ui/widgets/segmented.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/presentation/role_label.dart';
import '../application/users_controller.dart';
import 'user_form_sheet.dart';

/// Admin: everyone who can sign in — search, filter by role, create, edit.
class PeoplePage extends ConsumerStatefulWidget {
  const PeoplePage({super.key});

  @override
  ConsumerState<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends ConsumerState<PeoplePage> {
  final _scroll = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 400) {
        ref.read(usersControllerProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => ref.read(usersFilterProvider.notifier).setSearch(value),
    );
  }

  Future<void> _openForm([AppUser? user]) async {
    final result = await showUserForm(context, user: user);
    if (result != null && mounted) showToast(context, result.message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final users = ref.watch(usersControllerProvider);
    final filter = ref.watch(usersFilterProvider);
    final me = ref.watch(authControllerProvider).value;

    return AppPage(
      controller: _scroll,
      onRefresh: ref.read(usersControllerProvider.notifier).refresh,
      slivers: [
        SliverToBoxAdapter(
          child: PageHeader(
            title: l10n.peopleTitle,
            subtitle: users.hasValue
                ? l10n.peopleCount(users.value!.total)
                : ' ',
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        SliverToBoxAdapter(
          child: AppTextField(
            hint: l10n.searchHint,
            prefixIcon: LucideIcons.search,
            onChanged: _onSearch,
            textInputAction: TextInputAction.search,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverToBoxAdapter(
          child: FilterChips<UserRole?>(
            value: filter.role,
            onChanged: ref.read(usersFilterProvider.notifier).setRole,
            options: [
              SegmentOption(null, l10n.filterAll),
              for (final role in UserRole.values)
                SegmentOption(role, role.label(l10n)),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        switch (users) {
          AsyncValue(value: final page?, isLoading: false)
              when page.items.isEmpty =>
            SliverToBoxAdapter(
              child: EmptyState(
                icon: LucideIcons.users,
                title: l10n.noUsersFound,
                body: l10n.noUsersFoundBody,
              ),
            ),
          AsyncValue(value: final page?) => SliverToBoxAdapter(
            child: _UserList(
              users: page.items,
              currentUserId: me?.id,
              onTap: _openForm,
              loadingMore: page.loadingMore,
            ),
          ),
          AsyncValue(:final error?) => SliverToBoxAdapter(
            child: EmptyState(
              icon: LucideIcons.circleAlert,
              title: l10n.errorText(error),
              action: AppButton(
                label: l10n.retry,
                variant: AppButtonVariant.outline,
                onPressed: () => ref.invalidate(usersControllerProvider),
              ),
            ),
          ),
          _ => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          ),
        },
      ],
      bottomAction: AppButton(
        label: l10n.newUser,
        icon: LucideIcons.userPlus,
        size: AppButtonSize.lg,
        expand: true,
        onPressed: _openForm,
      ),
    );
  }
}

class _UserList extends StatelessWidget {
  const _UserList({
    required this.users,
    required this.currentUserId,
    required this.onTap,
    required this.loadingMore,
  });

  final List<AppUser> users;
  final int? currentUserId;
  final ValueChanged<AppUser> onTap;
  final bool loadingMore;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, user) in users.indexed) ...[
                if (i > 0) const Divider(indent: 68),
                _UserTile(
                  user: user,
                  isMe: user.id == currentUserId,
                  onTap: () => onTap(user),
                ),
              ],
            ],
          ),
        ),
        if (loadingMore)
          const Padding(
            padding: EdgeInsets.all(16),
            child: SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
      ],
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({
    required this.user,
    required this.isMe,
    required this.onTap,
  });

  final AppUser user;
  final bool isMe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final subtitle = [user.login, ?user.phone].join(' · ');

    return InkWell(
      onTap: onTap,
      highlightColor: c.muted,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Opacity(
              opacity: user.isActive ? 1 : 0.5,
              child: AppAvatar(name: user.name),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: user.isActive
                                ? c.foreground
                                : c.mutedForeground,
                          ),
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 6),
                        AppBadge(
                          l10n.youBadge,
                          variant: AppBadgeVariant.outline,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (!user.isActive)
              AppBadge(l10n.inactiveBadge, variant: AppBadgeVariant.destructive)
            else
              AppBadge(
                user.role.label(l10n),
                variant: user.role == UserRole.admin
                    ? AppBadgeVariant.primary
                    : AppBadgeVariant.neutral,
              ),
            const SizedBox(width: 4),
            Icon(LucideIcons.chevronRight, size: 18, color: c.mutedForeground),
          ],
        ),
      ),
    );
  }
}
