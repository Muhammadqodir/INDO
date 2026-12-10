import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/models.dart';
import '../../ui/media.dart';
import '../../ui/widgets.dart';

/// A news post from the manager (text, progress change, photos).
class UpdateCard extends StatelessWidget {
  const UpdateCard(this.update, {super.key, this.onDelete});
  final ProjectUpdate update;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final u = update;
    final author = u.author?.name ?? '';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(initialsOf(author), size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(author, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    Text('${context.l.roleManager} · ${context.dateTime(u.createdAt)}', style: sub),
                  ],
                ),
              ),
              if (onDelete != null)
                IconButton(
                  icon: const Icon(LucideIcons.trash2, size: 18, color: C.muted),
                  onPressed: onDelete,
                  tooltip: context.l.delete,
                ),
            ],
          ),
          if (u.stageName != null && u.progressTo != null) ...[
            const SizedBox(height: 10),
            Pill('${u.stageName} · ${u.progressFrom ?? 0}% → ${u.progressTo}%', tone: Tone.blue, icon: LucideIcons.trendingUp),
          ],
          if ((u.body ?? '').isNotEmpty) ...[const SizedBox(height: 10), Text(u.body!, style: const TextStyle(fontSize: 15, height: 1.45))],
          if (u.photos.isNotEmpty) ...[const SizedBox(height: 12), PhotoStrip(u.photos)],
        ],
      ),
    );
  }
}

class PhotoStrip extends StatelessWidget {
  const PhotoStrip(this.urls, {super.key});
  final List<String> urls;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 92,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: urls.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, i) => Pressable(
        scale: 0.96,
        radius: 12,
        onTap: () => openPhotoViewer(context, urls, i),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 120,
            child: Hero(tag: urls[i], child: NetImage(urls[i])),
          ),
        ),
      ),
    ),
  );
}

/// Full-screen swipeable photos with pinch zoom.
void openPhotoViewer(BuildContext context, List<String> urls, int index, {bool svg = false}) {
  Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      pageBuilder: (_, _, _) => _PhotoViewer(urls: urls, index: index, svg: svg),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ),
  );
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.urls, required this.index, required this.svg});
  final List<String> urls;
  final int index;
  final bool svg;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final _page = PageController(initialPage: widget.index);
  late int _i = widget.index;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _page,
            itemCount: widget.urls.length,
            onPageChanged: (i) => setState(() => _i = i),
            itemBuilder: (_, i) => InteractiveViewer(
              maxScale: 5,
              child: Center(
                child: Hero(
                  tag: widget.urls[i],
                  child: NetImage(widget.urls[i], fit: BoxFit.contain, svg: widget.svg),
                ),
              ),
            ),
          ),
          Positioned(
            top: top + 4,
            left: 8,
            right: 8,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(LucideIcons.x, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Spacer(),
                if (widget.urls.length > 1)
                  Text(
                    '${_i + 1} / ${widget.urls.length}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                const SizedBox(width: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
