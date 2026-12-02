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
import '../../../core/ui/widgets/app_card.dart';
import '../../../core/ui/widgets/app_page.dart';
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
        title: Text(loaded?.name ?? '', style: context.text.titleMedium),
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
              slivers: [
                if (twoColumns)
                  SliverCrossAxisGroup(
                    slivers: [
                      SliverCrossAxisExpanded(
                        flex: 1,
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            if (f.latest case final latest?) ...[
                              SliverToBoxAdapter(
                                child: _Preview(version: latest),
                              ),
                              const SliverToBoxAdapter(
                                child: SizedBox(height: 12),
                              ),
                              SliverToBoxAdapter(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: AppButton(
                                        label: l10n.open,
                                        icon: LucideIcons.externalLink,
                                        variant: AppButtonVariant.outline,
                                        onPressed: () =>
                                            openLink(context, latest.url),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: AppButton(
                                        label: l10n.download,
                                        icon: LucideIcons.download,
                                        variant: AppButtonVariant.outline,
                                        onPressed: () => openLink(
                                          context,
                                          latest.downloadUrl,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SliverConstrainedCrossAxis(
                        maxExtent: 412,
                        sliver: SliverPadding(
                          padding: const EdgeInsets.only(left: 32),
                          sliver: SliverMainAxisGroup(
                            slivers: [
                              SliverToBoxAdapter(
                                child: Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        l10n.versionHistory,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.text.titleMedium,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.versionsCount(f.versions.length),
                                      style: context.text.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SliverToBoxAdapter(
                                child: SizedBox(height: 10),
                              ),
                              SliverToBoxAdapter(
                                child: FadeSlideIn(
                                  child: _History(versions: f.versions),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                else ...[
                  if (f.latest case final latest?) ...[
                    SliverToBoxAdapter(child: _Preview(version: latest)),
                    const SliverToBoxAdapter(child: SizedBox(height: 12)),
                    SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: l10n.open,
                              icon: LucideIcons.externalLink,
                              variant: AppButtonVariant.outline,
                              onPressed: () => openLink(context, latest.url),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppButton(
                              label: l10n.download,
                              icon: LucideIcons.download,
                              variant: AppButtonVariant.outline,
                              onPressed: () =>
                                  openLink(context, latest.downloadUrl),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.versionHistory,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.versionsCount(f.versions.length),
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 10)),
                  SliverToBoxAdapter(
                    child: FadeSlideIn(child: _History(versions: f.versions)),
                  ),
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

class _Preview extends StatelessWidget {
  const _Preview({required this.version});

  final FileVersion version;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ext = version.extension.toUpperCase();

    if (version.isImage) {
      return AppCard(
        padding: EdgeInsets.zero,
        onTap: () => _showImage(context, version),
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
      );
    }

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: c.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(
              fileIconFor(version.extension),
              color: c.primary,
              size: 30,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            version.originalName,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            [if (ext.isNotEmpty) ext, formatBytes(version.size)].join(' · '),
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.versions});

  final List<FileVersion> versions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, v) in versions.indexed) ...[
            if (i > 0) const Divider(indent: 64),
            InkWell(
              onTap: () =>
                  v.isImage ? _showImage(context, v) : openLink(context, v.url),
              highlightColor: c.muted,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == 0 ? c.primary : c.muted,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        l10n.versionShort(v.version),
                        style: context.text.labelLarge?.copyWith(
                          color: i == 0 ? c.primaryForeground : c.foreground,
                        ),
                      ),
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
                                  v.note?.isNotEmpty ?? false
                                      ? v.note!
                                      : v.originalName,
                                  style: context.text.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (i == 0) ...[
                                const SizedBox(width: 6),
                                AppBadge(
                                  l10n.currentVersion,
                                  variant: AppBadgeVariant.primary,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              ?v.uploadedBy,
                              formatDateTime(context, v.createdAt),
                            ].join(' · '),
                            style: context.text.bodySmall,
                          ),
                          Text(
                            '${v.originalName} · ${formatBytes(v.size)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AppIconButton(
                      icon: LucideIcons.download,
                      tooltip: l10n.download,
                      onPressed: () => openLink(context, v.downloadUrl),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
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
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppPage.maxContentWidth),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonPulse(
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: SkeletonBox(radius: AppRadius.lg, onBackground: true),
                ),
              ),
              SizedBox(height: 24),
              SkeletonPulse(
                child: SkeletonBox(width: 140, height: 16, onBackground: true),
              ),
              SizedBox(height: 12),
              SkeletonList(rows: 2, leadingSize: 36, circleLeading: true),
            ],
          ),
        ),
      ),
    );
  }
}
