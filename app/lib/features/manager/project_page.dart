import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../ui/media.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import '../files/files_page.dart';
import '../finance/payment_sheets.dart';
import '../stages/stages_page.dart';
import 'labels.dart';

/// Manager's hub for one project.
class ProjectPage extends ConsumerWidget {
  const ProjectPage({super.key, required this.projectId});
  final int projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final project = ref.watch(projectProvider(projectId));
    final p = project.value;
    final base = '/m/projects/$projectId';

    return AppPage(
      title: p?.name ?? '',
      back: l.tabProjects,
      largeTitle: p != null,
      header: p == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Pill(projectStatusLabel(context, p.status), tone: projectStatusTone(p.status)),
                const SizedBox(height: 8),
                Text(p.name, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.7, height: 1.15)),
                const SizedBox(height: 4),
                Text([projectTypeLabel(context, p.type), if (p.area != null) l.m2(qty(p.area)), ?p.address].join(' · '), style: sub.copyWith(fontSize: 14)),
              ],
            ),
      actions: [NavIcon(LucideIcons.settings, tooltip: l.projectSettings, onTap: () => context.push('$base/edit'))],
      onRefresh: () async {
        refreshProject(ref, projectId);
        await ref.read(projectProvider(projectId).future);
      },
      children: [
        AsyncBody(
          project,
          onRetry: () => ref.invalidate(projectProvider(projectId)),
          data: (p) {
            final f = p.finance;
            final offline = p.cameras.where((c) => c.isOnline == false).length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _Quick(LucideIcons.megaphone, l.quickNews, () => showProgressSheet(context, ref, projectId, null)),
                    _Quick(LucideIcons.receipt, l.quickExpense, () => context.push('$base/expense')),
                    _Quick(LucideIcons.banknote, l.quickPayment, () => showPaymentForm(context, ref, projectId)),
                    _Quick(LucideIcons.upload, l.quickFile, () => showUploadSheet(context, ref, projectId)),
                  ],
                ),
                const SizedBox(height: 16),
                AppCard(
                  onTap: () => context.go('$base/stages'),
                  child: Row(
                    children: [
                      ProgressRing(p.progress, size: 72, stroke: 7),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.stagesAndProgress, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                            Text(
                              p.currentStage == null
                                  ? '—'
                                  : '${p.currentStage!.name} · ${p.currentStage!.progress}% · ${l.stageOf(p.currentStage!.number, p.stagesCount)}',
                              style: sub,
                            ),
                            if (p.handoverOn != null) Text(l.handoverDateLabel(context.date(p.handoverOn)), style: sub),
                          ],
                        ),
                      ),
                      const Icon(LucideIcons.chevronRight, color: C.muted),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  onTap: () => context.go('$base/finance'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(l.financeAndEstimate, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                          const Spacer(),
                          const Icon(LucideIcons.chevronRight, color: C.muted),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Bar([
                        (f.estimateTotal == 0 ? 0 : f.spent / f.estimateTotal, C.orangeBar),
                        (f.estimateTotal == 0 ? 0 : (f.paid - f.spent).clamp(0, f.paid) / f.estimateTotal, C.primary),
                      ]),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: _Mini(l.paidLabel, context.short(f.paid))),
                          Expanded(child: _Mini(l.spent, context.short(f.spent))),
                          Expanded(child: _Mini(l.cashBalance, context.short(f.cashBalance ?? 0))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(l.estimateOfPct(context.moneyU(f.estimateTotal), f.paidPercent), style: sub.copyWith(fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Group(
                  children: [
                    RowTile(
                      leading: const IconBox(LucideIcons.folder),
                      title: l.tabFiles,
                      subtitle: l.filesSummary(p.filesCount, p.hiddenFiles),
                      chevron: true,
                      onTap: () => context.go('$base/files'),
                    ),
                    RowTile(
                      leading: const IconBox(LucideIcons.video),
                      title: l.tabCameras,
                      subtitle: l.camerasSummary(p.cameras.length, offline),
                      chevron: true,
                      onTap: () => context.go('$base/cameras'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Caption(l.clients),
                const SizedBox(height: 8),
                Group(
                  children: [
                    for (final c in p.clients)
                      RowTile(
                        leading: Avatar(initialsOf(c.name)),
                        title: c.name,
                        subtitle: [if (c.login != null) 'login: ${c.login}', ?c.phone].join(' · '),
                        trailing: c.phone == null
                            ? null
                            : IconButton(
                                tooltip: l.call,
                                icon: const Icon(LucideIcons.phone, size: 20),
                                onPressed: () => launchUrl(Uri.parse('tel:${c.phone!.replaceAll(' ', '')}')),
                              ),
                      ),
                    RowTile(
                      leading: const IconBox(LucideIcons.settings),
                      title: l.projectSettings,
                      subtitle: l.projectSettingsHint,
                      chevron: true,
                      onTap: () => context.push('$base/edit'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Quick extends StatelessWidget {
  const _Quick(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 12),
        onTap: onTap,
        child: Column(
          children: [
            Icon(icon, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Mini extends StatelessWidget {
  const _Mini(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: sub.copyWith(fontSize: 12)),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
    ],
  );
}
