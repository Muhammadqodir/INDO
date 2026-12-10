import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../ui/media.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import '../client/project_picker.dart';
import '../stages/update_card.dart';
import 'live_panel.dart';

class ClientCamerasPage extends ConsumerWidget {
  const ClientCamerasPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ClientProjectScope(
    title: context.l.tabCamera,
    builder: (id) => ProjectCamerasView(projectId: id, manager: false),
  );
}

class ProjectCamerasPage extends StatelessWidget {
  const ProjectCamerasPage({super.key, required this.projectId});
  final int projectId;

  @override
  Widget build(BuildContext context) => ProjectCamerasView(projectId: projectId, manager: true);
}

/// Live view of the selected camera, the project's camera list and the
/// selected camera's daily photos.
class ProjectCamerasView extends ConsumerStatefulWidget {
  const ProjectCamerasView({super.key, required this.projectId, required this.manager});
  final int projectId;
  final bool manager;

  @override
  ConsumerState<ProjectCamerasView> createState() => _ProjectCamerasViewState();
}

class _ProjectCamerasViewState extends ConsumerState<ProjectCamerasView> {
  String? _serial;

  String _fullPath(String serial) => widget.manager ? '/m/projects/${widget.projectId}/cameras/$serial' : '/c/cameras/full/$serial?project=${widget.projectId}';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final cameras = ref.watch(projectCamerasProvider(widget.projectId));
    final list = cameras.value ?? const <ProjectCamera>[];
    final cam = list.where((c) => c.serial == _serial).firstOrNull ?? list.firstOrNull;

    return AppPage(
      title: widget.manager ? l.tabCameras : l.tabCamera,
      back: widget.manager ? l.project : null,
      onRefresh: () async {
        ref.invalidate(projectCamerasProvider(widget.projectId));
        await ref.read(projectCamerasProvider(widget.projectId).future);
      },
      children: [
        AsyncBody(
          cameras,
          onRetry: () => ref.invalidate(projectCamerasProvider(widget.projectId)),
          data: (list) => list.isEmpty
              ? Column(
                  children: [
                    EmptyNote(l.noCameras, icon: LucideIcons.videoOff),
                    if (widget.manager) AppButton(l.connectCamera, icon: LucideIcons.plus, onPressed: () => context.go('/m/cameras')),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: LivePanel(
                        key: ValueKey(cam!.serial),
                        serial: cam.serial,
                        name: cam.name,
                        channel: cam.channel,
                        online: cam.isOnline,
                        snapshotUrl: cam.latestSnapshotUrl,
                        statusChangedAt: cam.statusChangedAt,
                        onFullscreen: () => context.push(_fullPath(cam.serial)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Caption(l.camerasOnSite(list.length)),
                    const SizedBox(height: 8),
                    Group(
                      children: [
                        for (final c in list)
                          RowTile(
                            selected: c.serial == cam.serial,
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 64,
                                height: 40,
                                child: c.latestSnapshotUrl == null
                                    ? const ColoredBox(
                                        color: C.primary,
                                        child: Icon(LucideIcons.video, color: Colors.white, size: 18),
                                      )
                                    : NetImage(c.latestSnapshotUrl),
                              ),
                            ),
                            title: c.name,
                            subtitle: Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(color: c.isOnline == false ? C.muted2 : C.greenDot, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 6),
                                Text(c.isOnline == false ? l.offline : l.online, style: sub),
                              ],
                            ),
                            trailing: c.serial == cam.serial ? const Icon(LucideIcons.circlePlay, size: 20) : null,
                            onTap: () => setState(() => _serial = c.serial),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _DailyPhotos(serial: cam.serial),
                  ],
                ),
        ),
      ],
    );
  }
}

class _DailyPhotos extends ConsumerWidget {
  const _DailyPhotos({required this.serial});
  final String serial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final snaps = ref.watch(snapshotsProvider(serial)).value ?? const <Json>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.dailyPhotos),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(l.dailyPhotosHint, style: sub),
        ),
        const SizedBox(height: 10),
        if (snaps.isEmpty)
          EmptyNote(l.nothingYet, icon: LucideIcons.image)
        else
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: snaps.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final s = snaps[i];
                return Pressable(
                  scale: 0.96,
                  tint: null,
                  onTap: () => openPhotoViewer(context, [for (final s in snaps) '${s['url']}'], i),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 132,
                          height: 86,
                          child: Hero(tag: '${s['url']}', child: NetImage('${s['url']}')),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(context.dayMonth(asDate(s['taken_at'])), style: sub.copyWith(fontSize: 12)),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
