import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/media.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import '../cameras/camera_tile.dart';
import '../files/file_widgets.dart';
import '../stages/update_card.dart';
import 'project_picker.dart';

String greeting(BuildContext context, String name) {
  final first = name.split(' ').first;
  final h = DateTime.now().hour;
  if (h < 11) return context.l.goodMorning(first);
  if (h < 18) return context.l.goodDay(first);
  return context.l.goodEvening(first);
}

class ClientHomePage extends ConsumerWidget {
  const ClientHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ClientProjectScope(
    title: context.l.tabHome,
    builder: (id) => _Home(projectId: id),
  );
}

class _Home extends ConsumerWidget {
  const _Home({required this.projectId});
  final int projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final user = ref.watch(authProvider).user!;
    final project = ref.watch(projectProvider(projectId));
    final unread = ref.watch(notificationsProvider).value?.unread ?? 0;
    final projects = ref.watch(projectsProvider).value ?? const [];
    final wide = context.isWide;

    return AppPage(
      title: greeting(context, user.name),
      barTitle: wide,
      leading: wide
          ? null
          : Pressable(
              scale: 1,
              tint: null,
              pressedOpacity: 0.45,
              onTap: () => showProjectPicker(context, ref),
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.project, style: sub.copyWith(fontSize: 12, height: 1.1)),
                    Row(
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.55),
                          child: Text(
                            projects.where((p) => p.id == projectId).firstOrNull?.name ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                          ),
                        ),
                        const Icon(LucideIcons.chevronDown, size: 18),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      actions: [
        if (!wide) NavIcon(LucideIcons.user, tooltip: l.tabProfile, onTap: () => context.go('/c/home/profile')),
        if (!wide) NavIcon(LucideIcons.bell, badge: unread > 0, tooltip: l.notifications, onTap: () => context.go('/c/home/notifications')),
      ],
      onRefresh: () async {
        ref
          ..invalidate(projectProvider(projectId))
          ..invalidate(notificationsProvider);
        await ref.read(projectProvider(projectId).future);
      },
      children: [AsyncBody(project, onRetry: () => ref.invalidate(projectProvider(projectId)), data: (p) => _HomeBody(p))],
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody(this.p);
  final ProjectDetail p;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final f = p.finance;
    final stage = p.currentStage;
    final next = f.nextPayment;
    final wide = context.isWide;

    final progress = AppCard(
      onTap: () => context.go('/c/stages'),
      child: Row(
        children: [
          ProgressRing(p.progress, size: 88, stroke: 8),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.constructionProgress, style: sub),
                const SizedBox(height: 2),
                Text(stage == null ? '—' : '${stage.name} · ${stage.progress}%', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  [if (stage != null) l.stageOf(stage.number, p.stagesCount), if (p.handoverOn != null) l.handoverOn(context.date(p.handoverOn))].join(' · '),
                  style: sub,
                ),
              ],
            ),
          ),
          const Icon(LucideIcons.chevronRight, color: C.muted),
        ],
      ),
    );

    final payment = AppCard(
      onTap: () => context.go('/c/finance'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (next != null) ...[
            Row(
              children: [
                _dueBadge(context, next),
                const Spacer(),
                Text(context.date(next.dueOn), style: sub),
              ],
            ),
            const SizedBox(height: 10),
            Text(l.nextPayment, style: sub),
            Text(context.moneyU(next.amount), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
            const SizedBox(height: 12),
          ] else ...[
            Text(l.paidLabel, style: sub),
            Text(context.moneyU(f.paid), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
            const SizedBox(height: 12),
          ],
          Bar.single(f.estimateTotal == 0 ? 0 : f.paid / f.estimateTotal),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${context.short(f.paid)} ${l.paidLower}',
                style: sub.copyWith(color: C.text, fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Text(l.estimateShort(context.short(f.estimateTotal)), style: sub),
            ],
          ),
        ],
      ),
    );

    final camera = p.cameras.isEmpty
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(l.liveCamera, action: l.all, onAction: () => context.go('/c/cameras')),
              const SizedBox(height: 10),
              CameraTile(
                name: p.cameras.first.name,
                snapshotUrl: p.cameras.first.latestSnapshotUrl,
                online: p.cameras.first.isOnline,
                onTap: () => context.go('/c/cameras/full/${p.cameras.first.serial}?project=${p.id}'),
              ),
            ],
          );

    final news = p.latestUpdate == null
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(l.latestNews, action: l.all, onAction: () => context.go('/c/stages')),
              const SizedBox(height: 10),
              UpdateCard(p.latestUpdate!),
            ],
          );

    final files = p.recentFiles.isEmpty
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(l.newFiles, action: l.all, onAction: () => context.go('/c/files')),
              const SizedBox(height: 10),
              Group(children: [for (final f in p.recentFiles) FileRow(f, onTap: () => context.go('/c/files/${f.id}'))]),
            ],
          );

    const gap = SizedBox(height: 16, width: 16);
    if (wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: progress),
                gap,
                Expanded(child: payment),
              ],
            ),
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Column(children: [?camera, if (camera != null) gap, ?files])),
              gap,
              Expanded(child: news ?? const SizedBox()),
            ],
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        progress,
        gap,
        payment,
        if (camera != null) ...[gap, camera],
        if (news != null) ...[gap, news],
        if (files != null) ...[gap, files],
      ],
    );
  }
}

Widget _dueBadge(BuildContext context, Payment p) {
  final l = context.l;
  final d = p.dueOn == null ? 0 : daysUntil(p.dueOn!);
  if (d < 0) return Pill(l.overdueDays(-d), tone: Tone.orange, icon: LucideIcons.clock);
  if (d == 0) return Pill(l.today, tone: Tone.orange, icon: LucideIcons.clock);
  return Pill(l.inDays(d), tone: d <= 7 ? Tone.orange : Tone.neutral, icon: LucideIcons.clock);
}

Widget dueBadge(BuildContext context, Payment p) => _dueBadge(context, p);
