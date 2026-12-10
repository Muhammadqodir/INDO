import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../ui/media.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import '../client/home_page.dart' show dueBadge;
import '../client/project_picker.dart';
import '../manager/estimate_editor.dart';
import '../manager/labels.dart';
import 'payment_sheets.dart';

class ClientFinancePage extends ConsumerWidget {
  const ClientFinancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ClientProjectScope(
    title: context.l.tabFinance,
    builder: (id) => FinanceView(projectId: id, manager: false),
  );
}

class ManagerFinancePage extends StatelessWidget {
  const ManagerFinancePage({super.key, required this.projectId});
  final int projectId;

  @override
  Widget build(BuildContext context) => FinanceView(projectId: projectId, manager: true);
}

enum FinanceTab { payments, expenses, estimate }

class FinanceView extends ConsumerStatefulWidget {
  const FinanceView({super.key, required this.projectId, required this.manager});
  final int projectId;
  final bool manager;

  @override
  ConsumerState<FinanceView> createState() => _FinanceViewState();
}

class _FinanceViewState extends ConsumerState<FinanceView> {
  FinanceTab _tab = FinanceTab.payments;

  int get id => widget.projectId;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final finance = ref.watch(financeProvider(id));
    final expenses = ref.watch(expensesProvider(id));

    return AppPage(
      title: widget.manager ? l.financeAndEstimate : l.tabFinance,
      back: widget.manager ? l.project : null,
      actions: [
        if (widget.manager && _tab == FinanceTab.payments) NavIcon(LucideIcons.plus, tooltip: l.addPaymentRow, onTap: () => showPaymentForm(context, ref, id)),
        if (widget.manager && _tab == FinanceTab.expenses)
          NavIcon(LucideIcons.plus, tooltip: l.newExpense, onTap: () => context.push('/m/projects/$id/expense')),
        if (widget.manager && _tab == FinanceTab.estimate) NavIcon(LucideIcons.pencil, tooltip: l.edit, onTap: () => openEstimateEditor(context, id)),
      ],
      onEndReached: _tab == FinanceTab.expenses ? () => ref.read(expensesProvider(id).notifier).loadMore() : null,
      onRefresh: () async {
        refreshProject(ref, id);
        await ref.read(financeProvider(id).future);
      },
      children: [
        AsyncBody(
          finance,
          onRetry: () => ref.invalidate(financeProvider(id)),
          data: (f) => _Summary(f, manager: widget.manager),
        ),
        Segmented<FinanceTab>(
          items: {FinanceTab.payments: l.tabPayments, FinanceTab.expenses: l.tabExpenses, FinanceTab.estimate: l.tabEstimate},
          value: _tab,
          onChanged: (t) => setState(() => _tab = t),
        ),
        switch (_tab) {
          FinanceTab.payments => _Payments(projectId: id, manager: widget.manager),
          FinanceTab.expenses => AsyncBody(
            expenses,
            onRetry: () => ref.invalidate(expensesProvider(id)),
            data: (page) => _Expenses(page: page, projectId: id, manager: widget.manager),
          ),
          FinanceTab.estimate => _EstimateView(projectId: id, manager: widget.manager),
        },
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.f, {required this.manager});
  final Finance f;
  final bool manager;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final total = f.estimateTotal == 0 ? 1 : f.estimateTotal;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.paidLabel, style: sub),
          Text(context.moneyU(f.paid), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.6)),
          Text(l.estimateOfPct(context.moneyU(f.estimateTotal), f.paidPercent), style: sub),
          const SizedBox(height: 12),
          Bar.single(f.paid / total),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Stat(l.toPay, context.short(f.due))),
              Expanded(child: _Stat(l.spent, context.short(f.spent))),
              if (manager && f.cashBalance != null) Expanded(child: _Stat(l.cashBalance, context.short(f.cashBalance!), hint: l.cashBalanceHint)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {this.hint});
  final String label;
  final String value;
  final String? hint;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: sub),
      Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      if (hint != null) Text(hint!, style: sub.copyWith(fontSize: 11)),
    ],
  );
}

class _Payments extends ConsumerWidget {
  const _Payments({required this.projectId, required this.manager});
  final int projectId;
  final bool manager;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return AsyncBody(
      ref.watch(paymentsProvider(projectId)),
      onRetry: () => ref.invalidate(paymentsProvider(projectId)),
      data: (list) {
        if (list.isEmpty) return EmptyNote(l.noPayments, icon: LucideIcons.calendar);
        final planned = list.where((p) => !p.isPaid).toList();
        final paid = list.where((p) => p.isPaid).toList().reversed.toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (planned.isNotEmpty) ...[
              Caption(l.planned),
              const SizedBox(height: 8),
              Group(
                children: [
                  for (final p in planned)
                    RowTile(
                      leading: const IconBox(LucideIcons.calendar),
                      title: p.title,
                      subtitle: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(context.date(p.dueOn), style: sub),
                          dueBadge(context, p),
                        ],
                      ),
                      trailing: Text(context.short(p.amount), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      onTap: manager ? () => showPaymentActions(context, ref, projectId, p) : null,
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            if (paid.isNotEmpty) ...[
              Caption(l.paidCount(paid.length)),
              const SizedBox(height: 8),
              Group(
                children: [
                  for (final p in paid)
                    RowTile(
                      leading: const IconBox(LucideIcons.circleCheck, color: C.green, bg: C.greenBg),
                      title: p.title,
                      subtitle: '${context.date(p.paidOn)} · ${methodLabel(context, p.method)}',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (p.receiptUrl != null)
                            const Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: Icon(LucideIcons.receipt, size: 16, color: C.muted),
                            ),
                          Text(context.short(p.paidAmount ?? p.amount), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                        ],
                      ),
                      onTap: manager
                          ? () => showPaymentActions(context, ref, projectId, p)
                          : (p.receiptUrl != null ? () => launchUrl(Uri.parse(p.receiptUrl!)) : null),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Expenses extends ConsumerWidget {
  const _Expenses({required this.page, required this.projectId, required this.manager});
  final ExpensePage page;
  final int projectId;
  final bool manager;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    if (page.items.isEmpty) return EmptyNote(l.noExpenses, icon: LucideIcons.receipt);
    // Group by month.
    final groups = <String, List<Expense>>{};
    for (final e in page.items) {
      final d = e.spentOn;
      groups.putIfAbsent(d == null ? '—' : '${d.year}-${d.month}', () => []).add(e);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.records(page.total), style: sub),
        const SizedBox(height: 8),
        for (final g in groups.values) ...[
          Caption(_monthTitle(context, g.first.spentOn)),
          const SizedBox(height: 8),
          Group(
            children: [
              for (final e in g)
                RowTile(
                  leading: IconBox(costTypeIcon(e.type)),
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(
                          e.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                        ),
                      ),
                      if (!e.visibleToClient)
                        const Padding(
                          padding: EdgeInsets.only(left: 6),
                          child: Icon(LucideIcons.eyeOff, size: 14, color: C.orange),
                        ),
                    ],
                  ),
                  subtitle: [context.dayMonth(e.spentOn), ?e.stageName, if (e.receiptUrl != null) l.hasReceipt].join(' · '),
                  trailing: Text(context.money(e.amount), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  onTap: () => manager ? context.push('/m/projects/$projectId/expense', extra: e) : showExpenseDetail(context, e),
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        if (page.hasMore) const Loading(padding: 16),
      ],
    );
  }
}

String _monthTitle(BuildContext context, DateTime? d) {
  if (d == null) return '—';
  final s = MaterialLocalizations.of(context).formatMonthYear(d);
  return s;
}

void showExpenseDetail(BuildContext context, Expense e) {
  final l = context.l;
  showAppSheet<void>(
    context,
    scrollable: true,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconBox(costTypeIcon(e.type), size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  Text('${costTypeLabel(context, e.type)} · ${context.date(e.spentOn)}', style: sub),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(context.moneyU(e.amount), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.6)),
        const SizedBox(height: 14),
        Group(
          children: [
            if (e.stageName != null)
              RowTile(
                title: l.estimateStage,
                trailing: Text(e.stageName!, style: sub.copyWith(fontSize: 15)),
              ),
            if (e.lineName != null)
              RowTile(
                title: l.estimateLine,
                trailing: Flexible(
                  child: Text(e.lineName!, textAlign: TextAlign.right, style: sub.copyWith(fontSize: 15)),
                ),
              ),
            if (e.quantity != null && e.unitPrice != null)
              RowTile(
                title: l.qtyTimesPrice,
                trailing: Text('${qty(e.quantity)} ${e.unit ?? ''} × ${context.money(e.unitPrice!)}', style: sub.copyWith(fontSize: 15)),
              ),
            if (e.supplier != null)
              RowTile(
                title: l.supplier,
                trailing: Text(e.supplier!, style: sub.copyWith(fontSize: 15)),
              ),
          ],
        ),
        if (e.receiptUrl != null) ...[
          const SizedBox(height: 14),
          Caption(l.receiptPhoto),
          const SizedBox(height: 8),
          Pressable(
            onTap: () => launchUrl(Uri.parse(e.receiptUrl!)),
            scale: 0.98,
            radius: 16,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(height: 220, child: NetImage(e.receiptUrl)),
            ),
          ),
          const SizedBox(height: 6),
          Text(l.tapToOpen, style: sub, textAlign: TextAlign.center),
        ],
      ],
    ),
  );
}

class _EstimateView extends ConsumerWidget {
  const _EstimateView({required this.projectId, required this.manager});
  final int projectId;
  final bool manager;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return AsyncBody(
      ref.watch(estimateProvider(projectId)),
      onRetry: () => ref.invalidate(estimateProvider(projectId)),
      data: (est) {
        if (est.version == 0 && est.total == 0) {
          return Column(
            children: [
              EmptyNote(l.noEstimate, icon: LucideIcons.fileSpreadsheet),
              if (manager) AppButton(l.edit, icon: LucideIcons.pencil, onPressed: () => openEstimateEditor(context, projectId)),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(l.estimateVersion(est.version), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
                NavTextButton(l.versionsLabel, color: C.blue, onTap: () => showEstimateVersions(context, projectId)),
              ],
            ),
            Text('${context.moneyU(est.total)} · ${l.spentAmount(context.short(est.spent))}', style: sub),
            const SizedBox(height: 12),
            for (final s in est.stages.where((s) => s.lines.isNotEmpty)) ...[_StageEstimate(s), const SizedBox(height: 10)],
          ],
        );
      },
    );
  }
}

class _StageEstimate extends StatefulWidget {
  const _StageEstimate(this.s);
  final EstimateStage s;

  @override
  State<_StageEstimate> createState() => _StageEstimateState();
}

class _StageEstimateState extends State<_StageEstimate> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final over = s.spent > s.plan;
    final l = context.l;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onTap: () => setState(() => _open = !_open),
            scale: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      ),
                      Text(context.short(s.plan), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(width: 6),
                      AnimatedRotation(
                        turns: _open ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(LucideIcons.chevronDown, size: 18, color: C.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Bar.single(s.plan == 0 ? 0 : s.spent / s.plan, color: over ? C.orangeBar : C.primary, height: 6),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(l.spentAmount(context.short(s.spent)), style: sub.copyWith(color: over ? C.orange : C.muted)),
                      const Spacer(),
                      Text(l.leftAmount(context.short((s.plan - s.spent).clamp(0, s.plan))), style: sub),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox(width: double.infinity)
                : Column(
                    children: [
                      for (final line in s.lines) ...[
                        const Divider(height: 1, color: C.line),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(line.name, style: const TextStyle(fontSize: 15)),
                                    Text(
                                      '${qty(line.quantity)} ${line.unit ?? ''} × ${context.money(line.unitPrice)} · ${costTypeLabel(context, line.type)}',
                                      style: sub.copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              Text(context.money(line.amount), style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

void showEstimateVersions(BuildContext context, int projectId) {
  showAppSheet<void>(
    context,
    scrollable: true,
    builder: (ctx) => Consumer(
      builder: (ctx, ref, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ctx.l.estimateVersionsTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          AsyncBody(
            ref.watch(estimateVersionsProvider(projectId)),
            data: (list) => Group(
              children: [
                for (final (i, v) in list.indexed)
                  RowTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: i == 0 ? C.primary : C.subtle, borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        'v${v['number']}',
                        style: TextStyle(fontWeight: FontWeight.w700, color: i == 0 ? Colors.white : C.text),
                      ),
                    ),
                    title: ctx.moneyU(asInt(v['total'])),
                    subtitle: [ctx.date(asDate(v['created_at'])), if (v['note'] != null) '${v['note']}', if (v['author'] != null) '${v['author']}'].join(' · '),
                    trailing: i == 0 ? Pill(ctx.l.current, tone: Tone.green) : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
