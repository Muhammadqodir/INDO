import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/format.dart';
import '../../ui/widgets.dart';
import '../files/files_page.dart';
import '../finance/payment_sheets.dart';
import '../stages/stages_page.dart';
import 'cameras_admin_page.dart';

/// The manager's central "+" sheet.
Future<void> showQuickAdd(BuildContext context) {
  final l = context.l;
  return showAppSheet<void>(
    context,
    builder: (ctx) => Consumer(
      builder: (ctx, ref, _) {
        // Actions run after the sheet closes, on the root navigator context.
        void then(Future<void> Function(BuildContext root) action) {
          Navigator.pop(ctx);
          final root = rootNavigatorKey.currentContext;
          if (root != null) action(root);
        }

        Future<void> forProject(BuildContext root, void Function(int id) action) async {
          final id = await pickProject(root, ref);
          if (id != null && root.mounted) action(id);
        }

        Widget tile(IconData icon, String title, String hint, VoidCallback onTap) => Expanded(
          child: AppCard(
            onTap: onTap,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBox(icon),
                const SizedBox(height: 10),
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                Text(hint, maxLines: 1, overflow: TextOverflow.ellipsis, style: sub.copyWith(fontSize: 12)),
              ],
            ),
          ),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.quickAddTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Row(
              children: [
                tile(LucideIcons.receipt, l.quickExpense, l.quickExpenseHint, () => then((r) => forProject(r, (id) => r.push('/m/projects/$id/expense')))),
                const SizedBox(width: 10),
                tile(LucideIcons.banknote, l.quickPayment, l.quickPaymentHint, () => then((r) => forProject(r, (id) => showPaymentForm(r, ref, id)))),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                tile(LucideIcons.megaphone, l.quickNews, l.quickNewsHint, () => then((r) => forProject(r, (id) => showProgressSheet(r, ref, id, null)))),
                const SizedBox(width: 10),
                tile(LucideIcons.upload, l.quickFile, l.quickFileHint, () => then((r) => forProject(r, (id) => showUploadSheet(r, ref, id)))),
              ],
            ),
            const SizedBox(height: 12),
            Group(
              children: [
                SheetAction(icon: LucideIcons.video, title: l.connectCamera, subtitle: l.connectCameraHint, onTap: () => then((r) async => showAddCamera(r))),
                SheetAction(
                  icon: LucideIcons.building2,
                  title: l.newProject,
                  subtitle: l.newProjectHint,
                  onTap: () => then((r) async => r.push('/m/projects/new')),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}
