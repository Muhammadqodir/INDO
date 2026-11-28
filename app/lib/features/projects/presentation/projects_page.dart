import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import '../application/projects_controller.dart';
import '../domain/project.dart';
import 'project_form_sheet.dart';
import 'project_labels.dart';
import 'project_widgets.dart';

/// Projects (obyektlar). Admins see and create all; foremen see their own.
class ProjectsPage extends ConsumerStatefulWidget {
  const ProjectsPage({super.key});

  @override
  ConsumerState<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends ConsumerState<ProjectsPage> {
  final _scroll = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 400) {
        ref.read(projectsControllerProvider.notifier).loadMore();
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
      () => ref.read(projectsFilterProvider.notifier).setSearch(value),
    );
  }

  Future<void> _create() async {
    final project = await showProjectForm(context);
    if (project == null || !mounted) return;
    showToast(context, context.l10n.projectCreated);
    unawaited(context.push('/projects/${project.id}'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final projects = ref.watch(projectsControllerProvider);
    final filter = ref.watch(projectsFilterProvider);
    final isAdmin = ref.watch(
      authControllerProvider.select((s) => s.value?.isAdmin ?? false),
    );
    final total = projects.value?.total;
    final showFilters = isAdmin || (total ?? 0) > 3 || !filter.isEmpty;

    return AppPage(
      controller: _scroll,
      onRefresh: ref.read(projectsControllerProvider.notifier).refresh,
      slivers: [
        SliverToBoxAdapter(
          child: PageHeader(
            title: l10n.projectsTitle,
            subtitle: total == null ? ' ' : l10n.projectsCount(total),
          ),
        ),
        if (showFilters) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverToBoxAdapter(
            child: AppTextField(
              hint: l10n.projectSearchHint,
              prefixIcon: LucideIcons.search,
              onChanged: _onSearch,
              textInputAction: TextInputAction.search,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverToBoxAdapter(
            child: FilterChips<ProjectStatus?>(
              value: filter.status,
              onChanged: ref.read(projectsFilterProvider.notifier).setStatus,
              options: [
                SegmentOption(null, l10n.filterAll),
                for (final s in ProjectStatus.values)
                  SegmentOption(s, s.label(l10n)),
              ],
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        switch (projects) {
          AsyncValue(value: final page?, isLoading: false)
              when page.items.isEmpty =>
            SliverToBoxAdapter(
              child: !filter.isEmpty
                  ? EmptyState(
                      icon: LucideIcons.searchX,
                      title: l10n.noProjectsFound,
                      body: l10n.noProjectsFoundBody,
                    )
                  : EmptyState(
                      icon: LucideIcons.layers,
                      title: isAdmin
                          ? l10n.projectsEmptyTitle
                          : l10n.foremanProjectsEmptyTitle,
                      body: isAdmin
                          ? l10n.projectsEmptyBody
                          : l10n.foremanProjectsEmptyBody,
                    ),
            ),
          AsyncValue(value: final page?) => SliverList.separated(
            itemCount: page.items.length + (page.loadingMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => i == page.items.length
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : ProjectCard(
                    project: page.items[i],
                    onTap: () => context.push('/projects/${page.items[i].id}'),
                  ),
          ),
          AsyncValue(:final error?) => SliverToBoxAdapter(
            child: EmptyState(
              icon: LucideIcons.circleAlert,
              title: l10n.errorText(error),
              action: AppButton(
                label: l10n.retry,
                variant: AppButtonVariant.outline,
                onPressed: () => ref.invalidate(projectsControllerProvider),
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
      bottomAction: isAdmin
          ? AppButton(
              label: l10n.newProject,
              icon: LucideIcons.plus,
              size: AppButtonSize.lg,
              expand: true,
              onPressed: _create,
            )
          : null,
    );
  }
}

class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project, required this.onTap});

  final Project project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProjectCover(url: project.coverUrl, aspectRatio: 2.4, maxHeight: 180),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        project.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppBadge(
                      project.status.label(l10n),
                      variant: project.status.badge,
                    ),
                  ],
                ),
                if (project.address case final address?
                    when address.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        LucideIcons.mapPin,
                        size: 14,
                        color: c.mutedForeground,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(LucideIcons.files, size: 15, color: c.mutedForeground),
                    const SizedBox(width: 4),
                    Text(
                      l10n.filesCount(project.filesCount),
                      style: context.text.bodySmall,
                    ),
                    const Spacer(),
                    if (project.foremen.isEmpty)
                      Text(
                        l10n.noForemenAssigned,
                        style: context.text.bodySmall,
                      )
                    else
                      AvatarStack(
                        names: [for (final f in project.foremen) f.name],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Overlapping initials avatars, "+N" after three.
class AvatarStack extends StatelessWidget {
  const AvatarStack({super.key, required this.names, this.size = 26});

  final List<String> names;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shown = names.take(3).toList();
    final extra = names.length - shown.length;
    final count = shown.length + (extra > 0 ? 1 : 0);

    Widget ring(Widget child) => Container(
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
      child: child,
    );

    return Tooltip(
      message: names.join(', '),
      child: SizedBox(
        height: size + 3,
        width: (size * 0.7) * (count - 1) + size + 3,
        child: Stack(
          children: [
            for (final (i, name) in shown.indexed)
              Positioned(
                left: i * size * 0.7,
                child: ring(AppAvatar(name: name, size: size)),
              ),
            if (extra > 0)
              Positioned(
                left: shown.length * size * 0.7,
                child: ring(
                  Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.foreground,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '+$extra',
                      style: TextStyle(
                        fontSize: size * 0.36,
                        fontWeight: FontWeight.w600,
                        color: c.card,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
