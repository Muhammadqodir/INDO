import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import 'labels.dart';

enum _Filter { active, all, done }

class ProjectsPage extends ConsumerStatefulWidget {
  const ProjectsPage({super.key});

  @override
  ConsumerState<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends ConsumerState<ProjectsPage> {
  _Filter _filter = _Filter.active;
  String _q = '';

  bool _match(Project p) {
    final q = _q.trim().toLowerCase();
    if (q.isEmpty) return true;
    return p.name.toLowerCase().contains(q) || (p.address ?? '').toLowerCase().contains(q) || p.clients.any((c) => c.name.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final projects = ref.watch(projectsProvider);
    final dash = ref.watch(dashboardProvider).value;
    final all = projects.value ?? const <Project>[];
    final active = all.where((p) => p.status != 'completed').toList();
    final done = all.where((p) => p.status == 'completed').toList();
    final shown = switch (_filter) {
      _Filter.active => active,
      _Filter.all => all,
      _Filter.done => done,
    }.where(_match).toList();
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 1300 ? 3 : (width >= 760 ? 2 : 1);

    return AppPage(
      title: l.tabProjects,
      actions: [NavIcon(LucideIcons.plus, tooltip: l.newProject, onTap: () => context.push('/m/projects/new'))],
      onRefresh: () async {
        ref
          ..invalidate(projectsProvider)
          ..invalidate(dashboardProvider);
        await ref.read(projectsProvider.future);
      },
      children: [
        if (dash != null)
          SizedBox(
            height: 96,
            child: OverflowBox(
              maxWidth: width >= kWide ? double.infinity : width,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: width >= kWide ? 0 : 16),
                children: [
                  _StatCard(label: l.pendingPayments, value: context.short(dash.pendingPayments), hint: l.thisMonthCount(dash.pendingThisMonth)),
                  _StatCard(label: l.totalEstimate, value: context.short(dash.estimateTotal), hint: l.projectsCount(dash.projectsTotal)),
                  _StatCard(
                    label: l.tabCameras,
                    value: '${dash.camerasOnline}/${dash.camerasTotal}',
                    hint: l.onlineLower,
                    onTap: () => context.go('/m/cameras'),
                  ),
                ],
              ),
            ),
          ),
        SearchField(hint: l.searchProjects, onChanged: (v) => setState(() => _q = v)),
        ChipsRow(
          children: [
            AppChip(l.filterActive(active.length), selected: _filter == _Filter.active, onTap: () => setState(() => _filter = _Filter.active)),
            AppChip(l.filterAll(all.length), selected: _filter == _Filter.all, onTap: () => setState(() => _filter = _Filter.all)),
            AppChip(l.filterDone(done.length), selected: _filter == _Filter.done, onTap: () => setState(() => _filter = _Filter.done)),
          ],
        ),
        AsyncBody(
          projects,
          onRetry: () => ref.invalidate(projectsProvider),
          data: (_) => shown.isEmpty
              ? EmptyNote(l.nothingYet, icon: LucideIcons.building2)
              : cols == 1
              ? Column(
                  children: [
                    for (final (i, p) in shown.indexed) ...[
                      if (i > 0) const SizedBox(height: 12),
                      ProjectCard(p, grid: false, onTap: () => context.go('/m/projects/${p.id}')),
                    ],
                  ],
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 12, crossAxisSpacing: 12, mainAxisExtent: 172),
                  itemCount: shown.length,
                  itemBuilder: (context, i) => ProjectCard(shown[i], onTap: () => context.go('/m/projects/${shown[i].id}')),
                ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.hint, this.onTap});
  final String label;
  final String value;
  final String hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 10),
    child: SizedBox(
      width: 168,
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: sub),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
            Text(hint, style: sub.copyWith(fontSize: 12)),
          ],
        ),
      ),
    ),
  );
}

class ProjectCard extends StatelessWidget {
  const ProjectCard(this.p, {super.key, required this.onTap, this.grid = true});
  final Project p;
  final VoidCallback onTap;

  /// In a fixed-height grid cell the progress block sits at the bottom.
  final bool grid;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final clients = p.clients.map((c) => c.name).join(', ');
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
              Pill(projectStatusLabel(context, p.status), tone: projectStatusTone(p.status)),
            ],
          ),
          const SizedBox(height: 2),
          Text([projectTypeLabel(context, p.type), if (clients.isNotEmpty) clients].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis, style: sub),
          if (grid) const Spacer() else const SizedBox(height: 16),
          Row(
            children: [
              Text(l.progress, style: sub),
              const Spacer(),
              Text('${p.progress}%', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 4),
          Bar.single(p.progress / 100, height: 6),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  p.currentStage == null ? '—' : '${p.currentStage!.name} · ${p.currentStage!.progress}%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: sub.copyWith(fontSize: 12),
                ),
              ),
              Text(l.paidPct(p.paidPercent), style: sub.copyWith(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
