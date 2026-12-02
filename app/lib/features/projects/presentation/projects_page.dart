import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/breakpoints.dart';
import '../../../core/ui/motion.dart';
import '../../../core/ui/widgets/app_avatar.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_card.dart';
import '../../../core/ui/widgets/app_page.dart';
import '../../../core/ui/widgets/app_text_field.dart';
import '../../../core/ui/widgets/empty_state.dart';
import '../../../core/ui/widgets/feedback.dart';
import '../../../core/ui/widgets/skeleton.dart';
import '../../auth/application/auth_controller.dart';
import '../application/projects_controller.dart';
import '../domain/project.dart';
import 'project_form_sheet.dart';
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

  /// Projects whose card already played its entrance animation.
  final _appeared = <int>{};

  /// Staggered fade-in for the first screenful after a load; cards that
  /// arrive later (pagination) fade in without delay, and only once.
  Widget _entrance(int index, int id, Widget child) => FadeSlideIn(
    enabled: _appeared.add(id),
    delay: Duration(milliseconds: index < 8 ? 45 * index : 0),
    child: child,
  );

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
    final counts = projects.value?.stageCounts;
    // Everything this user can see (across stages), for the overview.
    final all = counts?.values.fold(0, (a, b) => a + b);
    final showOverview = isAdmin || (all ?? 0) > 1 || filter.status != null;
    final showSearch = (all ?? 0) > 5 || filter.search.isNotEmpty;
    final wide = context.isWide;
    const loadingMore = LoadingBlock(padding: 16);
    if (!projects.hasValue) _appeared.clear();
    const gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 420,
      mainAxisExtent: 318,
      mainAxisSpacing: 20,
      crossAxisSpacing: 20,
    );

    final search = AppTextField(
      hint: l10n.projectSearchHint,
      prefixIcon: LucideIcons.search,
      onChanged: _onSearch,
      textInputAction: TextInputAction.search,
    );
    final overview = StageOverview(
      counts: counts,
      selected: filter.status,
      onSelect: ref.read(projectsFilterProvider.notifier).setStatus,
    );

    return AppPage(
      controller: _scroll,
      maxWidth: wide ? AppPage.maxGridWidth : AppPage.maxContentWidth,
      onRefresh: ref.read(projectsControllerProvider.notifier).refresh,
      title: l10n.projectsTitle,
      subtitle: total == null ? ' ' : l10n.projectsCount(total),
      headerTrailing: wide && isAdmin
          ? AppButton(
              label: l10n.newProject,
              icon: LucideIcons.plus,
              onPressed: _create,
            )
          : null,
      slivers: [
        if (wide && (showOverview || showSearch)) ...[
          SliverToBoxAdapter(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showOverview)
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: overview,
                    ),
                  ),
                if (showOverview && showSearch) const SizedBox(width: 24),
                if (showSearch) SizedBox(width: 300, child: search),
                if (!showOverview) const Spacer(),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ] else ...[
          if (showOverview) ...[
            SliverToBoxAdapter(child: overview),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
          ],
          if (showSearch) ...[
            SliverToBoxAdapter(child: search),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
          ],
          if (showOverview || showSearch)
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
        ],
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
          AsyncValue(value: final page?) when wide => SliverMainAxisGroup(
            slivers: [
              SliverGrid.builder(
                gridDelegate: gridDelegate,
                itemCount: page.items.length,
                itemBuilder: (context, i) => _entrance(
                  i,
                  page.items[i].id,
                  ProjectCard(
                    project: page.items[i],
                    fill: true,
                    onTap: () => context.push('/projects/${page.items[i].id}'),
                  ),
                ),
              ),
              if (page.loadingMore)
                const SliverToBoxAdapter(child: loadingMore),
            ],
          ),
          AsyncValue(value: final page?) => SliverList.separated(
            itemCount: page.items.length + (page.loadingMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 20),
            itemBuilder: (context, i) => i == page.items.length
                ? loadingMore
                : _entrance(
                    i,
                    page.items[i].id,
                    ProjectCard(
                      project: page.items[i],
                      onTap: () =>
                          context.push('/projects/${page.items[i].id}'),
                    ),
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
          _ when wide => SliverGrid.builder(
            gridDelegate: gridDelegate,
            itemCount: 6,
            itemBuilder: (_, _) => const ProjectCardSkeleton(fill: true),
          ),
          _ => SliverList.separated(
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(height: 20),
            itemBuilder: (_, _) => const ProjectCardSkeleton(),
          ),
        },
      ],
      bottomAction: isAdmin && !wide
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

/// A project: cover (or blueprint grid) with its stage, then name, address,
/// files and foremen. Projects still on paper (design, approval) get a
/// dashed outline; once construction starts the outline turns solid.
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.onTap,
    this.fill = false,
  });

  final Project project;
  final VoidCallback onTap;

  /// Grid cell of fixed height: the cover takes whatever space is left.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    final cover = Stack(
      children: [
        if (fill)
          Positioned.fill(
            child: ProjectCover(
              url: project.coverUrl,
              fill: true,
              heroTag: projectCoverHeroTag(project.id),
            ),
          )
        else
          ProjectCover(
            url: project.coverUrl,
            aspectRatio: 1.9,
            maxHeight: 210,
            heroTag: projectCoverHeroTag(project.id),
          ),
        Positioned(
          left: 10,
          top: 10,
          child: StageChip(status: project.status, onPhoto: true),
        ),
      ],
    );

    return AppCard(
      padding: EdgeInsets.zero,
      dashed: project.status.onPaper,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (fill) Expanded(child: cover) else cover,
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.headlineSmall,
                ),
                if (project.address case final address?
                    when address.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(LucideIcons.files, size: 15, color: c.mutedForeground),
                    const SizedBox(width: 5),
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

/// Loading placeholder shaped like a [ProjectCard].
class ProjectCardSkeleton extends StatelessWidget {
  const ProjectCardSkeleton({super.key, this.fill = false});

  final bool fill;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cover = LayoutBuilder(
      builder: (context, constraints) => SkeletonBox(
        height: fill
            ? constraints.maxHeight
            : (constraints.maxWidth / 1.9).clamp(0, 210),
        radius: 0,
      ),
    );

    return SkeletonPulse(
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: c.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (fill) Expanded(child: cover) else cover,
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SkeletonBox(width: 150, height: 16),
                      Spacer(),
                      SkeletonBox(width: 64, height: 20, radius: 999),
                    ],
                  ),
                  SizedBox(height: 10),
                  SkeletonBox(width: 200, height: 12),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      SkeletonBox(width: 70, height: 12),
                      Spacer(),
                      SkeletonBox(height: 26, circle: true),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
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
