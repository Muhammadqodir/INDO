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
import '../../../core/ui/widgets/app_page.dart';
import '../../../core/ui/widgets/drafting.dart';
import '../../../core/ui/widgets/list_section.dart';
import '../../../core/ui/widgets/empty_state.dart';
import '../../../core/ui/widgets/feedback.dart';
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
    final file = await showUploadSheet(context, projectId: widget.projectId);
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
                // Phones / iPad portrait: the render runs edge to edge.
                leading: twoColumns
                    ? const []
                    : [
                        SliverToBoxAdapter(
                          child: ProjectCover(
                            url: p.coverUrl,
                            aspectRatio: p.coverUrl == null ? 2.6 : 4 / 3,
                            maxHeight: p.coverUrl == null ? 200 : 420,
                            heroTag: projectCoverHeroTag(p.id),
                          ),
                        ),
                      ],
                slivers: [
                  if (twoColumns)
                    SliverCrossAxisGroup(
                      slivers: [
                        SliverConstrainedCrossAxis(
                          maxExtent: 400,
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.lg,
                                  ),
                                  child: ProjectCover(
                                    url: p.coverUrl,
                                    aspectRatio: 4 / 3,
                                    heroTag: projectCoverHeroTag(p.id),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                _Header(project: p),
                                const SizedBox(height: 36),
                                _Foremen(
                                  project: p,
                                  isAdmin: isAdmin,
                                  onAssign: () => _assign(p),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SliverCrossAxisExpanded(
                          flex: 1,
                          sliver: SliverPadding(
                            padding: const EdgeInsets.only(left: 48),
                            sliver: SliverToBoxAdapter(
                              child: _Files(
                                projectId: widget.projectId,
                                files: files,
                                isAdmin: isAdmin,
                                onRetry: () => ref.invalidate(
                                  projectFilesProvider(widget.projectId),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    SliverToBoxAdapter(child: _Header(project: p)),
                    const SliverToBoxAdapter(child: SizedBox(height: 36)),
                    SliverToBoxAdapter(
                      child: _Files(
                        projectId: widget.projectId,
                        files: files,
                        isAdmin: isAdmin,
                        onRetry: () => ref.invalidate(
                          projectFilesProvider(widget.projectId),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 36)),
                    SliverToBoxAdapter(
                      child: _Foremen(
                        project: p,
                        isAdmin: isAdmin,
                        onAssign: () => _assign(p),
                      ),
                    ),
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
}

/// Loading placeholder shaped like the project page.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final twoColumns = context.windowSize == WindowSize.expanded;
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: SkeletonPulse(
        child: Column(
          children: [
            if (!twoColumns)
              const AspectRatio(
                aspectRatio: 4 / 3,
                child: SkeletonBox(radius: 0, onBackground: true),
              ),
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.all(twoColumns ? 32 : 16),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 8),
                    SkeletonBox(width: 240, height: 30, onBackground: true),
                    SizedBox(height: 12),
                    SkeletonBox(width: 180, height: 14, onBackground: true),
                    SizedBox(height: 32),
                    SkeletonBox(width: 320, height: 48, onBackground: true),
                    SizedBox(height: 36),
                    SkeletonBox(width: 120, height: 22, onBackground: true),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Name, address, description and where the project is in the pipeline.
class _Header extends StatelessWidget {
  const _Header({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(project.name, style: context.text.headlineMedium),
        if (project.address case final address? when address.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  LucideIcons.mapPin,
                  size: 15,
                  color: c.mutedForeground,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  address,
                  style: context.text.bodyMedium?.copyWith(
                    color: c.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (project.description case final text? when text.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(text, style: context.text.bodyLarge),
        ],
        const SizedBox(height: 28),
        StagePipeline(status: project.status),
      ],
    );
  }
}

/// Files grouped by kind: renders as a photo strip, drawings and schemas
/// as lists — each group scannable on its own instead of one long mix.
class _Files extends StatelessWidget {
  const _Files({
    required this.projectId,
    required this.files,
    required this.isAdmin,
    required this.onRetry,
  });

  final int projectId;
  final AsyncValue<List<ProjectFile>> files;
  final bool isAdmin;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final all = files.value ?? const <ProjectFile>[];
    void open(ProjectFile f) =>
        context.push('/projects/$projectId/files/${f.id}');

    final Widget body = switch (files) {
      AsyncValue(hasValue: true) when all.isEmpty => EmptyState(
        icon: LucideIcons.folderOpen,
        title: l10n.noFilesTitle,
        body: isAdmin ? l10n.noFilesAdminBody : l10n.noFilesForemanBody,
      ),
      AsyncValue(hasValue: true) => FadeSlideIn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final cat in FileCategory.values)
              if (all.where((f) => f.category == cat).toList() case final group
                  when group.isNotEmpty) ...[
                SubHeading(cat.label(l10n), count: group.length),
                if (cat == FileCategory.render)
                  _RenderStrip(files: group, onOpen: open)
                else
                  ListSection(
                    dividerIndent: 58,
                    children: [
                      for (final f in group)
                        FileTile(file: f, onTap: () => open(f)),
                    ],
                  ),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
      AsyncValue(:final error?) => EmptyState(
        icon: LucideIcons.circleAlert,
        title: l10n.errorText(error),
        action: AppButton(
          label: l10n.retry,
          variant: AppButtonVariant.outline,
          onPressed: onRetry,
        ),
      ),
      _ => const SkeletonList(rows: 3),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          title: l10n.filesTitle,
          count: files.hasValue && all.isNotEmpty ? '${all.length}' : null,
        ),
        body,
      ],
    );
  }
}

/// Horizontal strip of render tiles.
class _RenderStrip extends StatelessWidget {
  const _RenderStrip({required this.files, required this.onOpen});

  final List<ProjectFile> files;
  final ValueChanged<ProjectFile> onOpen;

  static const _tileWidth = 200.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return SizedBox(
      height: _tileWidth * 3 / 4 + 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.only(top: 6),
        itemCount: files.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final f = files[i];
          final v = f.latest;
          return SizedBox(
            width: _tileWidth,
            child: PressableRow(
              onTap: () => onOpen(f),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: v != null && v.isImage
                          ? Stack(
                              fit: StackFit.expand,
                              children: [
                                ColoredBox(color: c.muted),
                                Image.network(
                                  v.url,
                                  fit: BoxFit.cover,
                                  cacheWidth: 600,
                                  errorBuilder: (_, _, _) => Icon(
                                    LucideIcons.imageOff,
                                    color: c.mutedForeground,
                                  ),
                                ),
                              ],
                            )
                          : BlueprintGrid(
                              child: Center(
                                child: Icon(
                                  fileIconFor(v?.extension ?? ''),
                                  color: c.foreground,
                                  size: 26,
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    f.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    [
                      if (v != null) l10n.versionShort(v.version),
                      formatDate(context, v?.createdAt ?? f.updatedAt),
                    ].where((s) => s.isNotEmpty).join('  '),
                    maxLines: 1,
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Foremen on site, with a manage action for admins.
class _Foremen extends StatelessWidget {
  const _Foremen({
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

    return ListSection(
      title: l10n.foremenTitle,
      count: project.foremen.isEmpty ? null : '${project.foremen.length}',
      action: isAdmin
          ? AppButton(
              label: l10n.manage,
              icon: LucideIcons.userCog,
              size: AppButtonSize.sm,
              variant: AppButtonVariant.secondary,
              onPressed: onAssign,
            )
          : null,
      dividerIndent: 52,
      children: project.foremen.isEmpty
          ? [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Icon(LucideIcons.hardHat, size: 18, color: c.input),
                    const SizedBox(width: 10),
                    Text(
                      l10n.noForemenAssigned,
                      style: context.text.bodyMedium?.copyWith(
                        color: c.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ]
          : [
              for (final f in project.foremen)
                ListRow(
                  leading: AppAvatar(name: f.name, size: 38),
                  title: f.name,
                  subtitle: f.phone,
                  titleColor: f.isActive ? null : c.mutedForeground,
                  trailing: f.isActive
                      ? null
                      : AppBadge(
                          l10n.inactiveBadge,
                          variant: AppBadgeVariant.destructive,
                        ),
                ),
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
    final l10n = context.l10n;
    final latest = file.latest;
    final meta = [
      if (latest != null) l10n.versionShort(latest.version),
      if (latest != null) formatBytes(latest.size),
      formatDate(context, latest?.createdAt ?? file.updatedAt),
    ].where((s) => s.isNotEmpty).join('  ·  ');

    return ListRow(
      leading: FileThumb(version: latest, size: 44),
      title: file.name,
      subtitle: meta,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 10),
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
        color: c.muted,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(
        fileIconFor(v?.extension ?? ''),
        color: c.foreground,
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
