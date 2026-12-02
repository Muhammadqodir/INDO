import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/breakpoints.dart';
import '../../../core/ui/motion.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/widgets/app_alert.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_text_field.dart';
import '../../../core/ui/widgets/segmented.dart';
import '../application/projects_controller.dart';
import '../domain/project_file.dart';
import 'project_labels.dart';

/// Must match `UPLOAD_MAX_KB` on the API.
const _maxUploadBytes = 200 * 1024 * 1024;

/// Upload a new file to a project, or — with [file] — its next version.
Future<ProjectFile?> showUploadSheet(
  BuildContext context, {
  required int projectId,
  ProjectFile? file,
  FileCategory? category,
}) {
  return showAppSheet<ProjectFile>(
    context,
    dismissible: false,
    builder: (_) =>
        UploadSheet(projectId: projectId, file: file, category: category),
  );
}

class UploadSheet extends ConsumerStatefulWidget {
  const UploadSheet({
    super.key,
    required this.projectId,
    this.file,
    this.category,
  });

  final int projectId;
  final ProjectFile? file;
  final FileCategory? category;

  @override
  ConsumerState<UploadSheet> createState() => _UploadSheetState();
}

class _UploadSheetState extends ConsumerState<UploadSheet> {
  final _name = TextEditingController();
  final _note = TextEditingController();
  late FileCategory _category = widget.category ?? FileCategory.render;
  PlatformFile? _picked;
  int? _pickedSize;
  double? _progress;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};

  bool get _isVersion => widget.file != null;
  bool get _uploading => _progress != null;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await FilePicker.pickFile();
    if (picked == null || !mounted) return;
    final size = await picked.length();
    if (!mounted) return;

    setState(() {
      _picked = picked;
      _pickedSize = size;
      _fieldErrors = const {};
      _error = size != null && size > _maxUploadBytes
          ? context.l10n.fileTooLarge
          : null;
      if (!_isVersion && _name.text.trim().isEmpty) {
        final dot = picked.name.lastIndexOf('.');
        _name.text = dot > 0 ? picked.name.substring(0, dot) : picked.name;
      }
    });
  }

  Future<void> _upload() async {
    final picked = _picked;
    if (picked == null || _uploading) return;
    if ((_pickedSize ?? 0) > _maxUploadBytes) return;

    final l10n = context.l10n;
    final actions = ref.read(projectActionsProvider);
    setState(() {
      _progress = 0;
      _error = null;
      _fieldErrors = const {};
    });

    void onProgress(double p) {
      if (mounted) setState(() => _progress = p);
    }

    try {
      final result = _isVersion
          ? await actions.uploadVersion(
              widget.projectId,
              widget.file!.id,
              file: picked,
              note: _note.text.trim(),
              onProgress: onProgress,
            )
          : await actions.uploadFile(
              widget.projectId,
              file: picked,
              category: _category,
              name: _name.text.trim(),
              note: _note.text.trim(),
              onProgress: onProgress,
            );
      if (mounted) Navigator.of(context).pop(result);
    } on ValidationException catch (e) {
      setState(() {
        _fieldErrors = e.errors;
        _error = e.first('file') ?? (e.errors.isEmpty ? e.message : null);
      });
    } on ApiException catch (e) {
      setState(() => _error = l10n.errorText(e));
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final picked = _picked;

    return PopScope(
      canPop: !_uploading,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isVersion ? l10n.uploadNewVersion : l10n.uploadFile,
                style: context.text.titleLarge,
              ),
              if (_isVersion) ...[
                const SizedBox(height: 4),
                Text(
                  '${widget.file!.name} · '
                  '${l10n.versionShort((widget.file!.latest?.version ?? 0) + 1)}',
                  style: context.text.bodySmall,
                ),
              ],
              const SizedBox(height: 20),
              if (_error != null) ...[
                AppAlert(_error!),
                const SizedBox(height: 16),
              ],
              _PickBox(
                file: picked,
                size: _pickedSize,
                enabled: !_uploading,
                onTap: _pick,
              ),
              if (!_isVersion) ...[
                const SizedBox(height: 16),
                Text(l10n.categoryLabel, style: context.text.labelLarge),
                const SizedBox(height: 6),
                AppSegmented<FileCategory>(
                  value: _category,
                  onChanged: (v) {
                    if (!_uploading) setState(() => _category = v);
                  },
                  options: [
                    for (final cat in FileCategory.values)
                      SegmentOption(cat, cat.label(l10n)),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: l10n.fileNameLabel,
                  controller: _name,
                  enabled: !_uploading,
                  errorText: _fieldErrors['name']?.firstOrNull,
                  textInputAction: TextInputAction.next,
                ),
              ],
              const SizedBox(height: 16),
              AppTextField(
                label: l10n.noteLabel,
                hint: _isVersion ? l10n.noteHint : l10n.optional,
                controller: _note,
                enabled: !_uploading,
                errorText: _fieldErrors['note']?.firstOrNull,
                minLines: 1,
                maxLines: 3,
                maxLength: 500,
              ),
              const SizedBox(height: 16),
              AnimatedSize(
                duration: Motion.medium,
                curve: Motion.curve,
                alignment: Alignment.topCenter,
                child: _progress == null
                    ? const SizedBox(width: double.infinity)
                    // Progress arrives in chunks; tween between them so the
                    // bar glides instead of jumping.
                    : TweenAnimationBuilder<double>(
                        tween: Tween(end: _progress),
                        duration: Motion.medium,
                        curve: Curves.easeOut,
                        builder: (context, progress, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                backgroundColor: c.muted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.uploading((progress * 100).round()),
                              style: context.text.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
              ),
              AppButton(
                label: l10n.upload,
                icon: LucideIcons.upload,
                onPressed:
                    picked == null || (_pickedSize ?? 0) > _maxUploadBytes
                    ? null
                    : _upload,
                loading: _uploading,
                size: AppButtonSize.lg,
                expand: true,
              ),
              if (!_uploading) ...[
                const SizedBox(height: 8),
                AppButton(
                  label: l10n.cancel,
                  variant: AppButtonVariant.ghost,
                  expand: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PickBox extends StatelessWidget {
  const _PickBox({
    required this.file,
    required this.size,
    required this.enabled,
    required this.onTap,
  });

  final PlatformFile? file;
  final int? size;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final picked = file;

    return Material(
      color: picked == null ? c.muted : c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: picked == null ? c.input : c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: picked == null
              ? Column(
                  children: [
                    Icon(LucideIcons.cloudUpload, color: c.mutedForeground),
                    const SizedBox(height: 8),
                    Text(l10n.chooseFile, style: context.text.labelLarge),
                    const SizedBox(height: 2),
                    Text(l10n.uploadFormatsHint, style: context.text.bodySmall),
                  ],
                )
              : Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: c.primarySoft,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(
                        fileIconFor(picked.extension ?? ''),
                        color: c.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            picked.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (size != null)
                            Text(
                              formatBytes(size!),
                              style: context.text.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    Text(
                      l10n.changeFile,
                      style: context.text.labelLarge?.copyWith(
                        color: c.primary,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
