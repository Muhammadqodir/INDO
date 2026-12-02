import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/breakpoints.dart';
import '../../../core/ui/motion.dart';
import '../../../core/ui/widgets/app_avatar.dart';
import '../../../core/ui/widgets/app_badge.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_card.dart';
import '../../../core/ui/widgets/app_page.dart';
import '../../../core/ui/widgets/empty_state.dart';
import '../../../core/ui/widgets/feedback.dart';
import '../../../core/ui/widgets/segmented.dart';
import '../../../core/ui/widgets/skeleton.dart';
import '../../auth/application/auth_controller.dart';
import '../application/projects_controller.dart';
import '../domain/project.dart';
import '../domain/project_file.dart';
import 'foremen_sheet.dart';
import 'project_form_sheet.dart';
import 'project_labels.dart';
import 'project_widgets.dart';
import 'upload_sheet.dart';

class ProjectDetailPage extends ConsumerStatefulWidget {
  const ProjectDetailPage({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends ConsumerState<ProjectDetailPage> {
  FileCategory? _category;

  /// The large project name has scrolled away: show it in the app bar.
  final _scrolled = ValueNotifier(false);

  @override
  void dispose() {
    _scrolled.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0) _scrolled.value = n.metrics.pixels > 150;
    return false;
  }

  Future<void> _refresh() async {
    ref
      ..invalidate(projectProvider(widget.projectId))
      ..invalidate(projectFilesProvider(widget.projectId));
    await Future.wait([
      ref.read(projectProvider(widget.projectId).future),
      ref.read(projectFilesProvider(widget.projectId).future),
    ]).catchError((_) => <Object>[]);
  }

  Future<void> _edit(Project project) async {
    final saved = await showProjectForm(context, project: project);
    if (saved != null && mounted) showToast(context, context.l10n.saved);
  }

  Future<void> _delete(Project project) async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteProjectTitle,
      body: l10n.deleteProjectBody(project.name),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(projectActionsProvider).delete(project.id);
      if (!mounted) return;
      showToast(context, l10n.projectDeleted);
      context.go('/projects');
    } on ApiException catch (e) {
      if (mounted) showToast(context, l10n.errorText(e), type: ToastType.error);
    }
  }

  Future<void> _assign(Project project) async {
    final saved = await showForemenSheet(context, project);
    if (saved && mounted) showToast(context, context.l10n.foremenSaved);
  }

  Future<void> _upload() async {
    final file = await showUploadSheet(
      context,
      projectId: widget.projectId,
      category: _category,
    );
    if (file != null && mounted) {
      showToast(context, context.l10n.fileUploaded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final project = ref.watch(projectProvider(widget.projectId));
    final files = ref.watch(projectFilesProvider(widget.projectId));
    final isAdmin = ref.watch(
      authControllerProvider.select((s) => s.value?.isAdmin ?? false),
    );
    final loaded = project.value;
    final wide = context.isWide;
    // Desktop / iPad landscape: overview on the left, files on the right.
    final twoColumns = context.windowSize == WindowSize.expanded;

    AppBar appBar() => AppBar(
      shape: _scrolled.value
          ? Border(bottom: BorderSide(color: context.colors.border, width: 0.5))
          : null,
      title: AnimatedOpacity(
        // On two columns the name stays visible on the left.
        opacity: _scrolled.value || twoColumns ? 1 : 0,
        duration: Motion.fast,
        child: Text(loaded?.name ?? '', style: context.text.titleMedium),
      ),
      actions: [
        if (isAdmin && loaded != null) ...[
          if (wide) ...[
            AppButton(
              label: l10n.uploadFile,
              icon: LucideIcons.upload,
              size: AppButtonSize.sm,
              onPressed: _upload,
            ),
            const SizedBox(width: 8),
          ],
          AppIconButton(
            icon: LucideIcons.pencil,
            tooltip: l10n.editProject,
            onPressed: () => _edit(loaded),
          ),
          PopupMenuButton<void>(
            tooltip: l10n.moreActions,
            icon: const Icon(LucideIcons.ellipsisVertical, size: 20),
            itemBuilder: (_) => [
              PopupMenuItem(
                onTap: () => _delete(loaded),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.trash2,
                      size: 18,
                      color: context.colors.destructive,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      l10n.deleteProject,
                      style: TextStyle(color: context.colors.destructive),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ],
    );

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ValueListenableBuilder(
          valueListenable: _scrolled,
          builder: (_, _, _) => appBar(),
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: SafeArea(
          top: false,
          bottom: false,
          child: AnimatedSwitcher(
            duration: Motion.medium,
            child: switch (project) {
              AsyncValue(value: final p?) => AppPage(
                key: const ValueKey('data'),
                onRefresh: _refresh,
                maxWidth: twoColumns
                    ? AppPage.maxGridWidth
                    : AppPage.maxContentWidth,
                slivers: [
                  if (twoColumns)
                    SliverCrossAxisGroup(
                      slivers: [
                        SliverConstrainedCrossAxis(
                          maxExtent: 380,
                          sliver: SliverToBoxAdapter(
                            child: _Overview(
                              project: p,
                              isAdmin: isAdmin,
                              onAssign: () => _assign(p),
                            ),
                          ),
                        ),
                        SliverCrossAxisExpanded(
                          flex: 1,
                          sliver: SliverPadding(
                            padding: const EdgeInsets.only(left: 32),
                            sliver: SliverMainAxisGroup(
                              slivers: _filesSection(files, isAdmin),
                            ),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    SliverToBoxAdapter(
                      child: _Overview(
                        project: p,
                        isAdmin: isAdmin,
                        onAssign: () => _assign(p),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ..._filesSection(files, isAdmin),
                  ],
                ],
                bottomAction: isAdmin && !wide
                    ? AppButton(
                        label: l10n.uploadFile,
                        icon: LucideIcons.upload,
                        size: AppButtonSize.lg,
                        expand: true,
                        onPressed: _upload,
                      )
                    : null,
              ),
              AsyncValue(:final error?) => Padding(
                key: const ValueKey('error'),
                padding: const EdgeInsets.all(16),
                child: EmptyState(
                  icon: error is ForbiddenException
                      ? LucideIcons.lock
                      : LucideIcons.circleAlert,
                  title: l10n.errorText(error),
                  action: AppButton(
                    label: l10n.retry,
                    variant: AppButtonVariant.outline,
                    onPressed: _refresh,
                  ),
                ),
              ),
              _ => const _DetailSkeleton(key: ValueKey('loading')),
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _filesSection(
    AsyncValue<List<ProjectFile>> files,
    bool isAdmin,
  ) {
    final l10n = context.l10n;
    final all = files.value ?? const <ProjectFile>[];
    final shown = _category == null
        ? all
        : all.where((f) => f.category == _category).toList();
    int count(FileCategory cat) => all.where((f) => f.category == cat).length;

    return [
      SliverToBoxAdapter(
        child: _SectionTitle(
          title: l10n.filesTitle,
          trailing: files.hasValue ? l10n.filesCount(all.length) : null,
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 10)),
      if (all.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: FilterChips<FileCategory?>(
            value: _category,
            onChanged: (v) => setState(() => _category = v),
            options: [
              SegmentOption(null, l10n.filterAll),
              for (final cat in FileCategory.values)
                if (count(cat) > 0)
                  SegmentOption(cat, '${cat.label(l10n)} ${count(cat)}'),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
      ],
      switch (files) {
        AsyncValue(hasValue: true) when shown.isEmpty => SliverToBoxAdapter(
          child: EmptyState(
            icon: LucideIcons.folderOpen,
            title: l10n.noFilesTitle,
            body: isAdmin ? l10n.noFilesAdminBody : l10n.noFilesForemanBody,
          ),
        ),
        AsyncValue(hasValue: true) => SliverToBoxAdapter(
          child: FadeSlideIn(
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, file) in shown.indexed) ...[
                    if (i > 0) const Divider(indent: 68),
                    FileTile(
                      file: file,
                      onTap: () => context.push(
                        '/projects/${widget.projectId}/files/${file.id}',
                      ),
                    ),
                  ],
                ],
              ),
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
              onPressed: () =>
                  ref.invalidate(projectFilesProvider(widget.projectId)),
            ),
          ),
        ),
        _ => const SliverToBoxAdapter(child: SkeletonList(rows: 3)),
      },
    ];
  }
}

/// Loading placeholder shaped like the project page.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppPage.maxContentWidth),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: SkeletonPulse(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(
                  height: 190,
                  radius: AppRadius.lg,
                  onBackground: true,
                ),
                SizedBox(height: 18),
                SkeletonBox(width: 220, height: 24, onBackground: true),
                SizedBox(height: 10),
                SkeletonBox(width: 260, height: 12, onBackground: true),
                SizedBox(height: 22),
                SkeletonBox(
                  height: 60,
                  radius: AppRadius.lg,
                  onBackground: true,
                ),
                SizedBox(height: 26),
                SkeletonBox(width: 120, height: 16, onBackground: true),
                SizedBox(height: 12),
                SkeletonBox(
                  height: 56,
                  radius: AppRadius.lg,
                  onBackground: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({
    required this.project,
    required this.isAdmin,
    required this.onAssign,
  });

  final Project project;
  final bool isAdmin;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (project.coverUrl != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: ProjectCover(
              url: project.coverUrl,
              heroTag: projectCoverHeroTag(project.id),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(project.name, style: context.text.headlineMedium),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: AppBadge(
                project.status.label(l10n),
                variant: project.status.badge,
              ),
            ),
          ],
        ),
        if (project.address case final address? when address.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(LucideIcons.mapPin, size: 15, color: c.mutedForeground),
              const SizedBox(width: 6),
              Expanded(child: Text(address, style: context.text.bodySmall)),
            ],
          ),
        ],
        if (project.description case final text? when text.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(text, style: context.text.bodyMedium),
        ],
        const SizedBox(height: 20),
        AppCard(child: StageProgress(status: project.status)),
        const SizedBox(height: 24),
        _SectionTitle(
          title: l10n.foremenTitle,
          action: isAdmin
              ? AppButton(
                  label: l10n.manage,
                  icon: LucideIcons.userCog,
                  size: AppButtonSize.sm,
                  variant: AppButtonVariant.outline,
                  onPressed: onAssign,
                )
              : null,
        ),
        const SizedBox(height: 10),
        AppCard(
          padding: EdgeInsets.zero,
          child: project.foremen.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.hardHat,
                        size: 18,
                        color: c.mutedForeground,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n.noForemenAssigned,
                        style: context.text.bodyMedium?.copyWith(
                          color: c.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (final (i, f) in project.foremen.indexed) ...[
                      if (i > 0) const Divider(indent: 60),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                        child: Row(
                          children: [
                            AppAvatar(name: f.name, size: 32),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    f.name,
                                    style: context.text.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (f.phone != null)
                                    Text(
                                      f.phone!,
                                      style: context.text.bodySmall,
                                    ),
                                ],
                              ),
                            ),
                            if (!f.isActive)
                              AppBadge(
                                l10n.inactiveBadge,
                                variant: AppBadgeVariant.destructive,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing, this.action});

  final String title;
  final String? trailing;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                Text(trailing!, style: context.text.bodySmall),
              ],
            ],
          ),
        ),
        if (action != null) ...[const SizedBox(width: 8), action!],
      ],
    );
  }
}

/// Row in a file list: thumbnail or type icon, name, latest version info.
class FileTile extends StatelessWidget {
  const FileTile({super.key, required this.file, required this.onTap});

  final ProjectFile file;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final latest = file.latest;
    final meta = [
      if (latest != null) l10n.versionShort(latest.version),
      file.category.label(l10n),
      if (latest != null) formatBytes(latest.size),
      formatDate(context, latest?.createdAt ?? file.updatedAt),
    ].where((s) => s.isNotEmpty).join(' · ');

    return InkWell(
      onTap: onTap,
      highlightColor: c.muted,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            FileThumb(version: latest, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 18, color: c.mutedForeground),
          ],
        ),
      ),
    );
  }
}

/// Square thumbnail for images, extension icon for everything else.
class FileThumb extends StatelessWidget {
  const FileThumb({super.key, required this.version, this.size = 44});

  final FileVersion? version;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final v = version;
    final icon = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(
        fileIconFor(v?.extension ?? ''),
        color: c.primary,
        size: size * 0.45,
      ),
    );
    if (v == null || !v.isImage) return icon;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Image.network(
        v.url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * 3).round(),
        errorBuilder: (_, _, _) => icon,
      ),
    );
  }
}
