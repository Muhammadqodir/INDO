import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/models.dart';
import '../../ui/media.dart';
import '../../ui/widgets.dart';
import '../manager/labels.dart';

/// Preview square: the picture for images, otherwise an icon with the extension.
class FileThumb extends StatelessWidget {
  const FileThumb(this.file, {super.key, this.size});
  final FileItem file;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final v = file.current;
    final child = v != null && v.isImage
        ? NetImage(v.url, svg: v.isSvg)
        : ColoredBox(
            color: C.subtle,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(categoryIcon(file.category), size: 28, color: C.zinc600),
                  if (v != null && v.extension.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      v.extension,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: C.muted),
                    ),
                  ],
                ],
              ),
            ),
          );
    return size == null ? child : SizedBox(width: size, height: size, child: child);
  }
}

bool isNewFile(FileItem f) {
  final d = f.current?.createdAt;
  return d != null && DateTime.now().difference(d).inDays < 7;
}

/// Grid card: preview, title, version and date.
class FileCard extends StatelessWidget {
  const FileCard(this.file, {super.key, required this.onTap, this.onLongPress});
  final FileItem file;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final v = file.current;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                FileThumb(file),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Row(
                    children: [
                      if (isNewFile(file)) Pill(context.l.newBadge, tone: Tone.dark),
                      if (file.isHidden) ...[const SizedBox(width: 4), Pill(context.l.hidden, tone: Tone.orange, icon: LucideIcons.eyeOff)],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text('v${v?.number ?? 1} · ${context.dayMonth(v?.createdAt)}', style: sub.copyWith(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// List row variant (home "new files", manager list).
class FileRow extends StatelessWidget {
  const FileRow(this.file, {super.key, required this.onTap, this.onLongPress, this.trailing});
  final FileItem file;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final v = file.current;
    return RowTile(
      leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: FileThumb(file, size: 48)),
      title: Row(
        children: [
          Flexible(
            child: Text(
              file.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
            ),
          ),
          if (file.isHidden)
            const Padding(
              padding: EdgeInsets.only(left: 6),
              child: Icon(LucideIcons.eyeOff, size: 14, color: C.orange),
            ),
        ],
      ),
      subtitle: '${categoryLabel(context, file.category, plural: false)} · v${v?.number ?? 1} · ${context.dayMonth(v?.createdAt)}',
      trailing: trailing ?? (isNewFile(file) ? Pill(context.l.newBadge, tone: Tone.dark) : null),
      chevron: trailing == null,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}
