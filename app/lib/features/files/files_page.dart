import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/pick.dart';
import '../../core/session.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import '../client/project_picker.dart';
import '../manager/labels.dart';
import 'file_widgets.dart';

/// Category filter chips + 2-column grid (client).
class ClientFilesPage extends ConsumerWidget {
  const ClientFilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ClientProjectScope(
    title: context.l.tabFiles,
    builder: (id) => FilesView(projectId: id, manager: false),
  );
}

class ManagerFilesPage extends StatelessWidget {
  const ManagerFilesPage({super.key, required this.projectId});
  final int projectId;

  @override
  Widget build(BuildContext context) => FilesView(projectId: projectId, manager: true);
}

class FilesView extends ConsumerStatefulWidget {
  const FilesView({super.key, required this.projectId, required this.manager});
  final int projectId;
  final bool manager;

  @override
  ConsumerState<FilesView> createState() => _FilesViewState();
}

class _FilesViewState extends ConsumerState<FilesView> {
  String? _cat;

  String _detailPath(int fileId) => widget.manager ? '/m/projects/${widget.projectId}/files/$fileId' : '/c/files/$fileId';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final files = ref.watch(filesProvider(widget.projectId));
    final all = files.value ?? const <FileItem>[];
    final shown = _cat == null ? all : all.where((f) => f.category == _cat).toList();
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 1300 ? 4 : (width >= 700 ? 3 : 2);

    return AppPage(
      title: l.tabFiles,
      back: widget.manager ? l.project : null,
      titleTrailing: files.hasValue ? Text(l.filesCount(all.length), style: sub) : null,
      actions: [if (widget.manager) NavIcon(LucideIcons.upload, tooltip: l.uploadFile, onTap: () => showUploadSheet(context, ref, widget.projectId))],
      onRefresh: () async {
        ref.invalidate(filesProvider(widget.projectId));
        await ref.read(filesProvider(widget.projectId).future);
      },
      children: [
        ChipsRow(
          children: [
            AppChip(l.all, selected: _cat == null, onTap: () => setState(() => _cat = null)),
            for (final c in fileCategories)
              AppChip(categoryLabel(context, c), icon: categoryIcon(c), selected: _cat == c, onTap: () => setState(() => _cat = c)),
          ],
        ),
        if (widget.manager) Text(l.filesHint, style: sub),
        AsyncBody(
          files,
          onRetry: () => ref.invalidate(filesProvider(widget.projectId)),
          data: (_) => shown.isEmpty
              ? EmptyNote(l.nothingYet, icon: LucideIcons.folderOpen)
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.98,
                  ),
                  itemCount: shown.length,
                  itemBuilder: (context, i) => FileCard(
                    shown[i],
                    onTap: () => context.push(_detailPath(shown[i].id)),
                    onLongPress: widget.manager ? () => showFileActions(context, ref, shown[i], widget.projectId) : null,
                  ),
                ),
        ),
      ],
    );
  }
}

/// Manager actions for a file: new version, hide/show, rename, delete.
Future<void> showFileActions(BuildContext context, WidgetRef ref, FileItem file, int projectId) {
  final l = context.l;
  return showAppSheet(
    context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(file.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Group(
          children: [
            SheetAction(
              icon: LucideIcons.history,
              title: l.newVersion,
              subtitle: l.newVersionHint,
              onTap: () {
                Navigator.pop(ctx);
                showUploadSheet(context, ref, projectId, versionOf: file);
              },
            ),
            SheetAction(
              icon: file.isHidden ? LucideIcons.eye : LucideIcons.eyeOff,
              title: file.isHidden ? l.unhide : l.hideFromClient,
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await guard(context, () => ref.read(apiProvider).put('/files/${file.id}', {'is_hidden': !file.isHidden}));
                if (ok) {
                  refreshProject(ref, projectId);
                  ref.invalidate(fileProvider(file.id));
                }
              },
            ),
            SheetAction(
              icon: LucideIcons.pencil,
              title: l.rename,
              onTap: () async {
                Navigator.pop(ctx);
                final name = await promptText(context, title: l.rename, initial: file.title);
                if (name == null || name.isEmpty || !context.mounted) return;
                if (await guard(context, () => ref.read(apiProvider).put('/files/${file.id}', {'title': name}))) {
                  refreshProject(ref, projectId);
                  ref.invalidate(fileProvider(file.id));
                }
              },
            ),
            SheetAction(
              icon: LucideIcons.trash2,
              title: l.delete,
              danger: true,
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await confirmDialog(context, title: l.confirmDelete(file.title), message: l.cannotUndo, action: l.delete);
                if (!ok || !context.mounted) return;
                if (await guard(context, () => ref.read(apiProvider).delete('/files/${file.id}'))) {
                  refreshProject(ref, projectId);
                  if (context.mounted && GoRouterState.of(context).uri.path.contains('/files/${file.id}')) context.pop();
                }
              },
            ),
          ],
        ),
      ],
    ),
  );
}

/// Single-line text prompt in a sheet.
Future<String?> promptText(BuildContext context, {required String title, String? initial, String? label}) {
  final c = TextEditingController(text: initial);
  return showAppSheet<String>(
    context,
    builder: (ctx) => SheetForm(
      header: SheetHeader(title: title, onSave: () => Navigator.pop(ctx, c.text.trim())),
      children: [
        const SizedBox(height: 12),
        TextField(controller: c, autofocus: true, onSubmitted: (v) => Navigator.pop(ctx, v.trim())),
      ],
    ),
  );
}

/// Upload a new file, or a new version of [versionOf].
Future<void> showUploadSheet(BuildContext context, WidgetRef ref, int projectId, {FileItem? versionOf}) async {
  final l = context.l;
  final source = await showAppSheet<String>(
    context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(versionOf == null ? l.uploadFile : '${l.newVersion} · ${versionOf.title}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Group(
          children: [
            if (!context.isWide)
              SheetAction(icon: LucideIcons.camera, title: l.fromCamera, subtitle: l.fromCameraHint, onTap: () => Navigator.pop(ctx, 'camera')),
            SheetAction(icon: LucideIcons.image, title: l.fromGallery, subtitle: l.fromGalleryHint, onTap: () => Navigator.pop(ctx, 'gallery')),
            SheetAction(icon: LucideIcons.fileText, title: l.fromFiles, subtitle: l.fromFilesHint, onTap: () => Navigator.pop(ctx, 'files')),
          ],
        ),
      ],
    ),
  );
  if (source == null) return;
  Picked? picked;
  try {
    picked = switch (source) {
      'camera' => await pickPhoto(camera: true),
      'gallery' => await pickPhoto(),
      _ => await pickAnyFile(),
    };
  } catch (e) {
    if (context.mounted) toast(context, errorText(context, e));
  }
  if (picked == null || !context.mounted) return;
  await showAppSheet<void>(
    context,
    builder: (_) => _UploadForm(projectId: projectId, file: picked!, versionOf: versionOf),
  );
}

class _UploadForm extends ConsumerStatefulWidget {
  const _UploadForm({required this.projectId, required this.file, this.versionOf});
  final int projectId;
  final Picked file;
  final FileItem? versionOf;

  @override
  ConsumerState<_UploadForm> createState() => _UploadFormState();
}

class _UploadFormState extends ConsumerState<_UploadForm> {
  late final _title = TextEditingController(text: widget.file.name.replaceAll(RegExp(r'\.[^.]+$'), ''));
  final _note = TextEditingController();
  late String _cat = widget.file.isImage ? 'render' : 'doc';
  bool _hidden = false;
  bool _notify = true;
  double? _progress;

  Future<void> _upload() async {
    final v = widget.versionOf;
    setState(() => _progress = 0);
    final form = FormData.fromMap({
      'file': widget.file.multipart,
      'note': _note.text.trim(),
      'notify': flag(_notify),
      if (v == null) ...{'title': _title.text.trim(), 'category': _cat, 'is_hidden': flag(_hidden)},
    });
    final path = v == null ? '/projects/${widget.projectId}/files' : '/files/${v.id}/versions';
    final ok = await guard(
      context,
      () => ref.read(apiProvider).post(path, form, (sent, total) {
        if (mounted && total > 0) setState(() => _progress = sent / total);
      }),
    );
    if (!mounted) return;
    setState(() => _progress = null);
    if (ok) {
      refreshProject(ref, widget.projectId);
      if (v != null) ref.invalidate(fileProvider(v.id));
      Navigator.pop(context);
      toast(context, context.l.saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final v = widget.versionOf;
    final busy = _progress != null;
    return SheetForm(
      header: SheetHeader(title: v == null ? l.uploadFile : l.newVersion),
      children: [
        const SizedBox(height: 8),
        Group(
          children: [
            RowTile(
              leading: IconBox(widget.file.isImage ? LucideIcons.image : LucideIcons.fileText),
              title: widget.file.name,
              subtitle: '${(widget.file.bytes.length / 1024 / 1024).toStringAsFixed(1)} MB',
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (v == null) ...[
          Field(l.title, child: TextField(controller: _title)),
          const SizedBox(height: 14),
          Field(
            l.category,
            child: Segmented<String>(
              items: {for (final c in fileCategories) c: categoryLabel(context, c, plural: false)},
              value: _cat,
              onChanged: (c) => setState(() => _cat = c),
            ),
          ),
          const SizedBox(height: 14),
        ],
        Field(
          l.changeNote,
          hint: l.changeNoteHint,
          child: TextField(controller: _note, minLines: 2, maxLines: 4),
        ),
        const SizedBox(height: 14),
        Group(
          children: [
            SwitchRow(title: l.notifyNewVersion, value: _notify, onChanged: (b) => setState(() => _notify = b)),
            if (v == null) SwitchRow(title: l.hideFromClient, value: _hidden, onChanged: (b) => setState(() => _hidden = b)),
          ],
        ),
        const SizedBox(height: 16),
        if (busy) ...[
          Bar.single(_progress!),
          const SizedBox(height: 6),
          Text(l.uploading((_progress! * 100).round()), style: sub, textAlign: TextAlign.center),
          const SizedBox(height: 10),
        ],
        AppButton(
          v == null ? l.upload : l.uploadAsVersion(v.versionsCount + 1),
          primary: true,
          icon: LucideIcons.upload,
          loading: busy,
          onPressed: v == null && _title.text.trim().isEmpty ? null : _upload,
        ),
      ],
    );
  }
}
