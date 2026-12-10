import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import '../client/project_picker.dart';

IconData _icon(String kind) => switch (kind) {
  'payment_due' || 'payment_received' => LucideIcons.banknote,
  'expense_added' => LucideIcons.receipt,
  'file_version' => LucideIcons.fileText,
  'stage_progress' => LucideIcons.chartNoAxesGantt,
  'camera_offline' => LucideIcons.videoOff,
  _ => LucideIcons.megaphone,
};

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, AppNotification n) async {
    if (!n.isRead) {
      ref.read(apiProvider).post('/notifications/${n.id}/read').then((_) => ref.invalidate(notificationsProvider), onError: (_) {});
    }
    if (n.projectId != null) ref.read(selectedProjectProvider.notifier).select(n.projectId!);
    switch (n.screen) {
      case 'finance':
        context.go('/c/finance');
      case 'stages':
        context.go('/c/stages');
      case 'cameras':
        context.go('/c/cameras');
      case 'file':
        context.go('/c/files');
        if (n.linkId != null) context.push('/c/files/${n.linkId}');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final data = ref.watch(notificationsProvider);
    return AppPage(
      title: l.notifications,
      back: l.tabHome,
      actions: [
        if ((data.value?.unread ?? 0) > 0)
          NavIcon(
            LucideIcons.checkCheck,
            tooltip: l.markAllRead,
            onTap: () async {
              if (await guard(context, () => ref.read(apiProvider).post('/notifications/read-all'))) ref.invalidate(notificationsProvider);
            },
          ),
      ],
      onRefresh: () async {
        ref.invalidate(notificationsProvider);
        await ref.read(notificationsProvider.future);
      },
      children: [
        AsyncBody(
          data,
          onRetry: () => ref.invalidate(notificationsProvider),
          data: (d) {
            if (d.items.isEmpty) return EmptyNote(l.noNotifications, icon: LucideIcons.bellOff);
            final weekAgo = DateTime.now().subtract(const Duration(days: 7));
            final recent = d.items.where((n) => n.createdAt?.isAfter(weekAgo) ?? false).toList();
            final older = d.items.where((n) => !(n.createdAt?.isAfter(weekAgo) ?? false)).toList();
            Widget group(String title, List<AppNotification> items) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Caption(title),
                const SizedBox(height: 8),
                Group(
                  children: [
                    for (final n in items)
                      RowTile(
                        leading: IconBox(_icon(n.kind), color: n.isRead ? C.zinc600 : C.primary, bg: n.isRead ? C.subtle : C.blueBg),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(n.title, style: TextStyle(fontSize: 15, fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w600)),
                            ),
                            Text(context.timeOrDate(n.createdAt), style: sub.copyWith(fontSize: 12)),
                          ],
                        ),
                        subtitle: n.body,
                        trailing: n.isRead
                            ? null
                            : Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(color: C.blue, shape: BoxShape.circle),
                              ),
                        onTap: () => _open(context, ref, n),
                      ),
                  ],
                ),
              ],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (recent.isNotEmpty) group(l.thisWeek, recent),
                if (recent.isNotEmpty && older.isNotEmpty) const SizedBox(height: 16),
                if (older.isNotEmpty) group(l.earlier, older),
              ],
            );
          },
        ),
      ],
    );
  }
}
