import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/widgets.dart';
import '../manager/labels.dart';

/// The client's chosen project (saved on the device). Falls back to the
/// first project they have.
class SelectedProject extends Notifier<int?> {
  @override
  int? build() => ref.read(localStoreProvider).projectId;

  void select(int id) {
    state = id;
    ref.read(localStoreProvider).setProjectId(id);
  }
}

final selectedProjectProvider = NotifierProvider<SelectedProject, int?>(SelectedProject.new);

/// The project the client screens show: AsyncValue of its id (null = none).
final currentProjectIdProvider = Provider.autoDispose<AsyncValue<int?>>((ref) {
  final saved = ref.watch(selectedProjectProvider);
  return ref.watch(projectsProvider).whenData((list) {
    if (list.isEmpty) return null;
    return list.any((p) => p.id == saved) ? saved : list.first.id;
  });
});

Future<void> showProjectPicker(BuildContext context, WidgetRef ref) {
  return showAppSheet(
    context,
    builder: (ctx) => Consumer(
      builder: (ctx, ref, _) {
        final current = ref.watch(currentProjectIdProvider).value;
        final list = ref.watch(projectsProvider).value ?? const <Project>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(ctx.l.yourProjects, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Group(
              children: [
                for (final p in list)
                  RowTile(
                    leading: const IconBox(LucideIcons.house),
                    title: p.name,
                    subtitle: [projectTypeLabel(ctx, p.type), '${p.progress}%', ?p.currentStage?.name].join(' · '),
                    trailing: p.id == current ? const Icon(LucideIcons.check, size: 22, color: C.primary) : null,
                    onTap: () {
                      ref.read(selectedProjectProvider.notifier).select(p.id);
                      Navigator.pop(ctx);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(ctx.l.newProjectByManager, textAlign: TextAlign.center, style: sub),
          ],
        );
      },
    ),
  );
}

/// Project switcher for the sidebar (wide layout).
class ProjectPickerCard extends ConsumerWidget {
  const ProjectPickerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(currentProjectIdProvider).value;
    final list = ref.watch(projectsProvider).value ?? const <Project>[];
    final project = list.where((p) => p.id == id).firstOrNull;
    if (project == null) return const SizedBox.shrink();
    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: list.length > 1 ? () => showProjectPicker(context, ref) : null,
      child: Row(
        children: [
          const IconBox(LucideIcons.house, size: 32, iconSize: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l.project, style: sub.copyWith(fontSize: 12)),
                Text(
                  project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
              ],
            ),
          ),
          if (list.length > 1) const Icon(LucideIcons.chevronsUpDown, size: 16, color: C.muted),
        ],
      ),
    );
  }
}

/// Wraps a client screen: resolves the current project or shows why not.
class ClientProjectScope extends ConsumerWidget {
  const ClientProjectScope({super.key, required this.builder, required this.title});
  final Widget Function(int projectId) builder;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(currentProjectIdProvider);
    return id.when(
      data: (id) => id == null
          ? Scaffold(
              backgroundColor: C.bg,
              body: Center(child: EmptyNote(context.l.noProjects, icon: LucideIcons.house)),
            )
          : builder(id),
      error: (e, _) => Scaffold(
        backgroundColor: C.bg,
        body: Center(child: ErrorNote(e, onRetry: () => ref.invalidate(projectsProvider))),
      ),
      loading: () => const Scaffold(backgroundColor: C.bg, body: Loading()),
    );
  }
}
