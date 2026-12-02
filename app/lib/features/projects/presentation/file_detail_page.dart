import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/breakpoints.dart';
import '../../../core/ui/motion.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/widgets/app_alert.dart';
import '../../../core/ui/widgets/app_badge.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_page.dart';
import '../../../core/ui/widgets/drafting.dart';
import '../../../core/ui/widgets/list_section.dart';
import '../../../core/ui/widgets/app_text_field.dart';
import '../../../core/ui/widgets/empty_state.dart';
import '../../../core/ui/widgets/feedback.dart';
import '../../../core/ui/widgets/segmented.dart';
import '../../../core/ui/widgets/skeleton.dart';
import '../../auth/application/auth_controller.dart';
import '../application/projects_controller.dart';
import '../domain/project_file.dart';
import 'project_labels.dart';
import 'upload_sheet.dart';

/// A project file: preview of the current version and its full history.
class FileDetailPage extends ConsumerWidget {
  const FileDetailPage({
    super.key,
    required this.projectId,
    required this.fileId,
  });

  final int projectId;
  final int fileId;

  ({int projectId, int fileId}) get _key =>
      (projectId: projectId, fileId: fileId);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final file = ref.watch(projectFileProvider(_key));
    final isAdmin = ref.watch(
      authControllerProvider.select((s) => s.value?.isAdmin ?? false),
    );
    final loaded = file.value;
    final wide = context.isWide;
    // Desktop / iPad landscape: preview on the left, history on the right.
    final twoColumns = context.windowSize == WindowSize.expanded;

    Future<void> uploadVersion(ProjectFile f) async {
      final result = await showUploadSheet(
        context,
        projectId: projectId,
        file: f,
      );
      if (result != null && context.mounted) {
        showToast(
          context,
          l10n.versionUploaded(result.latest?.version ?? f.versionsCount + 1),
        );
      }
    }

    Future<void> edit(ProjectFile f) async {
      final saved = await showAppSheet<bool>(
        context,

        builder: (_) => _EditFileSheet(file: f),
      );
      if ((saved ?? false) && context.mounted) showToast(context, l10n.saved);
    }

    Future<void> delete(ProjectFile f) async {
      final ok = await showConfirmDialog(
        context,
        title: l10n.deleteFileTitle,
        body: l10n.deleteFileBody(f.name),
        confirmLabel: l10n.delete,
        cancelLabel: l10n.cancel,
        destructive: true,
      );
      if (!ok || !context.mounted) return;
      try {
        await ref.read(projectActionsProvider).deleteFile(projectId, f.id);
        if (!context.mounted) return;
        showToast(context, l10n.fileDeleted);
        context.go('/projects/$projectId');
      } on ApiException catch (e) {
        if (context.mounted) {
          showToast(context, l10n.errorText(e), type: ToastType.error);
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (isAdmin && loaded != null) ...[
            if (wide) ...[
              AppButton(
                label: l10n.uploadNewVersion,
                icon: LucideIcons.upload,
                size: AppButtonSize.sm,
                onPressed: () => uploadVersion(loaded),
              ),
              const SizedBox(width: 8),
            ],
            AppIconButton(
              icon: LucideIcons.pencil,
              tooltip: l10n.editFile,
              onPressed: () => edit(loaded),
            ),
            AppIconButton(
              icon: LucideIcons.trash2,
              tooltip: l10n.deleteFile,
              onPressed: () => delete(loaded),
            ),
            const SizedBox(width: 4),
          ],
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: AnimatedSwitcher(
          duration: Motion.medium,
          child: switch (file) {
            AsyncValue(value: final f?) => AppPage(
              key: const ValueKey('data'),
              onRefresh: () async {
                ref.invalidate(projectFileProvider(_key));
                await ref
                    .read(projectFileProvider(_key).future)
                    .catchError((_) => f);
              },
              maxWidth: twoColumns
                  ? AppPage.maxGridWidth
                  : AppPage.maxContentWidth,
              leading: [
                if (!twoColumns && f.latest != null)
                  SliverToBoxAdapter(child: _Preview(version: f.latest!)),
              ],
              slivers: [
                if (twoColumns)
                  SliverCrossAxisGroup(
                    slivers: [
                      SliverCrossAxisExpanded(
                        flex: 1,
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (f.latest case final latest?) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.lg,
                                  ),
                                  child: _Preview(version: latest),
                                ),
                                const SizedBox(height: 20),
                              ],
                              _FileHeader(file: f),
                            ],
                          ),
                        ),
                      ),
                      SliverConstrainedCrossAxis(
                        maxExtent: 420,
                        sliver: SliverPadding(
                          padding: const EdgeInsets.only(left: 48),
                          sliver: SliverToBoxAdapter(
                            child: _History(versions: f.versions),
                          ),
                        ),
                      ),
                    ],
                  )
                else ...[
                  SliverToBoxAdapter(child: _FileHeader(file: f)),
                  const SliverToBoxAdapter(child: SizedBox(height: 36)),
                  SliverToBoxAdapter(child: _History(versions: f.versions)),
                ],
              ],
              bottomAction: isAdmin && !wide
                  ? AppButton(
                      label: l10n.uploadNewVersion,
                      icon: LucideIcons.upload,
                      size: AppButtonSize.lg,
                      expand: true,
                      onPressed: () => uploadVersion(f),
                    )
                  : null,
            ),
            AsyncValue(:final error?) => Padding(
              key: const ValueKey('error'),
              padding: const EdgeInsets.all(16),
              child: EmptyState(
                icon: LucideIcons.circleAlert,
                title: l10n.errorText(error),
                action: AppButton(
                  label: l10n.retry,
                  variant: AppButtonVariant.outline,
                  onPressed: () => ref.invalidate(projectFileProvider(_key)),
                ),
              ),
            ),
            _ => const _FileSkeleton(key: ValueKey('loading')),
          },
        ),
      ),
    );
  }
}

/// Opens a signed file link in the browser / system viewer.
Future<void> openLink(BuildContext context, String url) async {
  final message = context.l10n.cantOpenFile;
  final ok = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: '_blank',
  ).catchError((_) => false);
  if (!ok && context.mounted) {
    showToast(context, message, type: ToastType.error);
  }
}

void _showImage(BuildContext context, FileVersion version) {
  showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.92),
    builder: (context) => Stack(
      children: [
        Positioned.fill(
          child: InteractiveViewer(
            maxScale: 6,
            child: Center(child: Image.network(version.url)),
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + 8,
          right: 8,
          child: IconButton(
            tooltip: context.l10n.close,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(LucideIcons.x, color: Colors.white),
          ),
        ),
      ],
    ),
  );
}

/// Current version, large: the image itself (tap to zoom), or a blueprint
/// sheet with the file type for drawings and documents.
class _Preview extends StatelessWidget {
  const _Preview({required this.version});

  final FileVersion version;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ext = version.extension.toUpperCase();

    if (version.isImage) {
      return GestureDetector(
        onTap: () => _showImage(context, version),
        child: MouseRegion(
          cursor: SystemMouseCursors.zoomIn,
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: ColoredBox(
              color: c.muted,
              child: Image.network(
                version.url,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    Icon(LucideIcons.imageOff, color: c.mutedForeground),
                frameBuilder: (_, child, frame, sync) => sync
                    ? child
                    : AnimatedOpacity(
                        opacity: frame == null ? 0 : 1,
                        duration: Motion.medium,
                        curve: Motion.curve,
                        child: child,
                      ),
              ),
            ),
          ),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 2.2,
      child: BlueprintGrid(
        cell: 16,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                fileIconFor(version.extension),
                color: c.foreground,
                size: 36,
              ),
              if (ext.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(ext, style: context.text.headlineSmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// File name, what it is, and open / download for the current version.
class _FileHeader extends StatelessWidget {
  const _FileHeader({required this.file});

  final ProjectFile file;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final latest = file.latest;
    final meta = [
      file.category.label(l10n),
      if (latest != null) l10n.versionShort(latest.version),
      if (latest != null) formatBytes(latest.size),
    ].join('  ·  ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(file.name, style: context.text.headlineMedium),
        const SizedBox(height: 6),
        Text(
          meta,
          style: context.text.bodyMedium?.copyWith(color: c.mutedForeground),
        ),
        if (latest != null) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.open,
                  icon: LucideIcons.externalLink,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => latest.isImage
                      ? _showImage(context, latest)
                      : openLink(context, latest.url),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: l10n.download,
                  icon: LucideIcons.download,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => openLink(context, latest.downloadUrl),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Version history as a timeline: newest on top in hi-vis, older versions
/// as rings down a single line — nothing is ever overwritten.
class _History extends StatelessWidget {
  const _History({required this.versions});

  final List<FileVersion> versions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(title: l10n.versionHistory, count: '${versions.length}'),
        FadeSlideIn(
          child: Column(
            children: [
              for (final (i, v) in versions.indexed)
                _TimelineEntry(
                  version: v,
                  current: i == 0,
                  last: i == versions.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.version,
    required this.current,
    required this.last,
  });

  final FileVersion version;
  final bool current;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final v = version;
    final hasNote = v.note?.isNotEmpty ?? false;

    return PressableRow(
      onTap: () =>
          v.isImage ? _showImage(context, v) : openLink(context, v.url),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 28,
              child: Column(
                children: [
                  const SizedBox(height: 18),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: current ? c.signal : c.card,
                      border: Border.all(
                        color: current ? c.signal : c.foreground,
                        width: 2,
                      ),
                    ),
                  ),
                  if (!last)
                    Expanded(
                      child: Container(
                        width: 1.5,
                        margin: const EdgeInsets.only(top: 4),
                        color: c.border,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.versionShort(v.version),
                          style: context.text.headlineSmall,
                        ),
                        if (current) ...[
                          const SizedBox(width: 8),
                          AppBadge(
                            l10n.currentVersion,
                            variant: AppBadgeVariant.primary,
                          ),
                        ],
                      ],
                    ),
                    if (hasNote) ...[
                      const SizedBox(height: 4),
                      Text(
                        v.note!,
                        style: context.text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      [
                        ?v.uploadedBy,
                        formatDateTime(context, v.createdAt),
                      ].join('  ·  '),
                      style: context.text.bodySmall,
                    ),
                    Text(
                      '${v.originalName}  ·  ${formatBytes(v.size)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: Alignment.topCenter,
                child: AppIconButton(
                  icon: LucideIcons.download,
                  tooltip: l10n.download,
                  onPressed: () => openLink(context, v.downloadUrl),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditFileSheet extends ConsumerStatefulWidget {
  const _EditFileSheet({required this.file});

  final ProjectFile file;

  @override
  ConsumerState<_EditFileSheet> createState() => _EditFileSheetState();
}

class _EditFileSheetState extends ConsumerState<_EditFileSheet> {
  late final _name = TextEditingController(text: widget.file.name);
  late FileCategory _category = widget.file.category;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (_name.text.trim().isEmpty) {
      setState(() => _error = l10n.fieldRequired);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(projectActionsProvider)
          .updateFile(
            widget.file.projectId,
            widget.file.id,
            name: _name.text.trim(),
            category: _category,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on ValidationException catch (e) {
      setState(() => _error = e.first('name') ?? e.message);
    } on ApiException catch (e) {
      setState(() => _error = l10n.errorText(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.editFile, style: context.text.titleLarge),
            const SizedBox(height: 20),
            if (_error != null) ...[
              AppAlert(_error!),
              const SizedBox(height: 16),
            ],
            AppTextField(
              label: l10n.fileNameLabel,
              controller: _name,
              autofocus: true,
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            Text(l10n.categoryLabel, style: context.text.labelLarge),
            const SizedBox(height: 6),
            AppSegmented<FileCategory>(
              value: _category,
              onChanged: (v) => setState(() => _category = v),
              options: [
                for (final cat in FileCategory.values)
                  SegmentOption(cat, cat.label(l10n)),
              ],
            ),
            const SizedBox(height: 24),
            AppButton(
              label: l10n.save,
              onPressed: _save,
              loading: _saving,
              size: AppButtonSize.lg,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading placeholder shaped like the file page.
class _FileSkeleton extends StatelessWidget {
  const _FileSkeleton({super.key});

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
                    SkeletonBox(width: 220, height: 30, onBackground: true),
                    SizedBox(height: 12),
                    SkeletonBox(width: 160, height: 14, onBackground: true),
                    SizedBox(height: 40),
                    SkeletonBox(width: 180, height: 22, onBackground: true),
                    SizedBox(height: 16),
                    SkeletonBox(width: 260, height: 14, onBackground: true),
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
