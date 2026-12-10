import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/media.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import '../manager/labels.dart';
import '../stages/update_card.dart';
import 'file_widgets.dart';
import 'files_page.dart';

class FileDetailPage extends ConsumerStatefulWidget {
  const FileDetailPage({super.key, required this.fileId});
  final int fileId;

  @override
  ConsumerState<FileDetailPage> createState() => _FileDetailPageState();
}

class _FileDetailPageState extends ConsumerState<FileDetailPage> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final file = ref.watch(fileProvider(widget.fileId));
    final manager = ref.watch(authProvider).user?.isManager ?? false;
    final f = file.value;
    final versions = f?.versions ?? const <FileVersion>[];
    final v = versions.where((v) => v.id == _selected).firstOrNull ?? f?.current;
    final isCurrent = v?.id == f?.current?.id;

    return AppPage(
      title: f?.title ?? '',
      largeTitle: false,
      back: l.tabFiles,
      actions: [if (f != null && manager) NavIcon(LucideIcons.ellipsis, onTap: () => showFileActions(context, ref, f, asInt(f.json['project_id'])))],
      bottomBar: v == null
          ? null
          : AppButton(
              l.download,
              primary: true,
              icon: LucideIcons.download,
              onPressed: () => launchUrl(Uri.parse(v.downloadUrl), mode: LaunchMode.externalApplication),
            ),
      children: [
        AsyncBody(
          file,
          onRetry: () => ref.invalidate(fileProvider(widget.fileId)),
          data: (f) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: C.border),
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white,
                  ),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: v != null && v.isImage
                        ? GestureDetector(
                            onTap: () => openPhotoViewer(context, [v.url], 0, svg: v.isSvg),
                            child: Hero(
                              tag: v.url,
                              child: NetImage(v.url, svg: v.isSvg, fit: BoxFit.contain),
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FileThumb(f, size: 96),
                              const SizedBox(height: 12),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 24),
                                child: Text(l.noPreview, textAlign: TextAlign.center, style: sub),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              if (v != null && v.isImage) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(LucideIcons.zoomIn, size: 14, color: C.muted),
                    const SizedBox(width: 6),
                    Text(l.pinchToZoom, style: sub),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(f.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
                  ),
                  if (f.isHidden) Pill(l.hidden, tone: Tone.orange, icon: LucideIcons.eyeOff),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                [
                  categoryLabel(context, f.category, plural: false),
                  if (v != null) 'v${v.number}${isCurrent ? ' · ${l.currentSuffix}' : ''}',
                  if (v != null) context.date(v.createdAt),
                  if (v != null) _size(v.size),
                ].join(' · '),
                style: sub,
              ),
              if (v?.note != null && v!.note!.isNotEmpty) ...[const SizedBox(height: 12), AppCard(child: Text(v.note!, style: const TextStyle(fontSize: 15)))],
              const SizedBox(height: 20),
              Caption(l.versionHistory(versions.length)),
              const SizedBox(height: 8),
              Group(
                children: [
                  for (final ver in versions)
                    RowTile(
                      selected: ver.id == v?.id,
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: ver.id == f.current?.id ? C.primary : C.subtle, borderRadius: BorderRadius.circular(12)),
                        alignment: Alignment.center,
                        child: Text(
                          'v${ver.number}',
                          style: TextStyle(fontWeight: FontWeight.w700, color: ver.id == f.current?.id ? Colors.white : C.text),
                        ),
                      ),
                      title: ver.note?.isNotEmpty == true ? ver.note! : ver.originalName,
                      subtitle: [context.date(ver.createdAt), ?ver.uploadedBy].join(' · '),
                      trailing: ver.id == f.current?.id ? Pill(l.current, tone: Tone.green) : null,
                      onTap: () => setState(() => _selected = ver.id),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _size(int bytes) {
  if (bytes >= 1024 * 1024) return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  return '${(bytes / 1024).ceil()} KB';
}
