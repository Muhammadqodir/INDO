import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/pick.dart';
import '../../core/session.dart';
import '../../ui/inputs.dart';
import '../../ui/widgets.dart';
import '../manager/labels.dart';

Future<void> showPaymentActions(BuildContext context, WidgetRef ref, int projectId, Payment p) {
  final l = context.l;
  return showAppSheet<void>(
    context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(p.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        Text(context.moneyU(p.paidAmount ?? p.amount), style: sub),
        const SizedBox(height: 12),
        Group(
          children: [
            if (!p.isPaid)
              SheetAction(
                icon: LucideIcons.banknote,
                title: l.receivePayment,
                onTap: () {
                  Navigator.pop(ctx);
                  showPaySheet(context, ref, projectId, p);
                },
              ),
            if (p.receiptUrl != null)
              SheetAction(
                icon: LucideIcons.receipt,
                title: l.downloadReceipt,
                onTap: () {
                  Navigator.pop(ctx);
                  launchUrl(Uri.parse(p.receiptUrl!));
                },
              ),
            SheetAction(
              icon: LucideIcons.pencil,
              title: l.editPayment,
              onTap: () {
                Navigator.pop(ctx);
                showPaymentForm(context, ref, projectId, payment: p);
              },
            ),
            SheetAction(
              icon: LucideIcons.trash2,
              title: l.delete,
              danger: true,
              onTap: () async {
                Navigator.pop(ctx);
                if (!await confirmDialog(context, title: l.confirmDelete(p.title), message: l.cannotUndo, action: l.delete)) return;
                if (context.mounted && await guard(context, () => ref.read(apiProvider).delete('/payments/${p.id}'))) {
                  refreshProject(ref, projectId);
                }
              },
            ),
          ],
        ),
      ],
    ),
  );
}

/// Scheduled payment: title, due date, amount.
Future<void> showPaymentForm(BuildContext context, WidgetRef ref, int projectId, {Payment? payment}) {
  return showAppSheet<void>(
    context,
    builder: (_) => _PaymentForm(projectId: projectId, payment: payment),
  );
}

class _PaymentForm extends ConsumerStatefulWidget {
  const _PaymentForm({required this.projectId, this.payment});
  final int projectId;
  final Payment? payment;

  @override
  ConsumerState<_PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends ConsumerState<_PaymentForm> {
  late final _title = TextEditingController(text: widget.payment?.title);
  late final _amount = TextEditingController(text: moneyText(widget.payment?.amount));
  late final _note = TextEditingController(text: widget.payment?.note);
  late DateTime? _due = widget.payment?.dueOn;
  bool _busy = false;

  Future<void> _save() async {
    final amount = parseMoney(_amount.text);
    if (_title.text.trim().isEmpty || amount == null) return;
    setState(() => _busy = true);
    final body = {'title': _title.text.trim(), 'amount': amount, 'due_on': _due == null ? null : apiDate(_due!), 'note': _note.text.trim()};
    final api = ref.read(apiProvider);
    final ok = await guard(context, () async {
      widget.payment == null ? await api.post('/projects/${widget.projectId}/payments', body) : await api.put('/payments/${widget.payment!.id}', body);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      refreshProject(ref, widget.projectId);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SheetForm(
      header: SheetHeader(title: widget.payment == null ? l.scheduledPayment : l.editPayment, onSave: _save, saving: _busy),
      children: [
        const SizedBox(height: 12),
        Field(
          l.paymentTitle,
          child: TextField(controller: _title, autofocus: widget.payment == null),
        ),
        const SizedBox(height: 14),
        Field(l.amountSum, child: MoneyField(controller: _amount)),
        const SizedBox(height: 14),
        Field(
          l.dueDate,
          child: DateField(value: _due, clearable: true, onChanged: (d) => setState(() => _due = d)),
        ),
        const SizedBox(height: 14),
        Field(l.note, child: TextField(controller: _note)),
      ],
    );
  }
}

/// Record a payment received from the client.
Future<void> showPaySheet(BuildContext context, WidgetRef ref, int projectId, Payment p) {
  return showAppSheet<void>(
    context,
    builder: (_) => _PaySheet(projectId: projectId, payment: p),
  );
}

class _PaySheet extends ConsumerStatefulWidget {
  const _PaySheet({required this.projectId, required this.payment});
  final int projectId;
  final Payment payment;

  @override
  ConsumerState<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends ConsumerState<_PaySheet> {
  late final _amount = TextEditingController(text: moneyText(widget.payment.amount));
  final _note = TextEditingController();
  DateTime _date = DateTime.now();
  String _method = 'bank';
  bool _notify = true;
  Picked? _receipt;
  bool _busy = false;

  Future<void> _save() async {
    final amount = parseMoney(_amount.text);
    if (amount == null || amount <= 0) return;
    setState(() => _busy = true);
    final form = FormData.fromMap({
      'paid_amount': amount,
      'paid_on': apiDate(_date),
      'method': _method,
      'note': _note.text.trim(),
      'notify': flag(_notify),
      if (_receipt != null) 'receipt': _receipt!.multipart,
    });
    final ok = await guard(context, () => ref.read(apiProvider).post('/payments/${widget.payment.id}/pay', form));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      refreshProject(ref, widget.projectId);
      Navigator.pop(context);
      toast(context, context.l.saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final finance = ref.watch(financeProvider(widget.projectId)).value;
    final amount = parseMoney(_amount.text) ?? 0;
    return SheetForm(
      header: SheetHeader(title: l.receivePayment),
      children: [
        const SizedBox(height: 8),
        Text(widget.payment.title, style: sub),
        const SizedBox(height: 8),
        MoneyField(controller: _amount, big: true, onChanged: (_) => setState(() {})),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Field(
                l.date,
                child: DateField(value: _date, onChanged: (d) => setState(() => _date = d ?? _date)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Field(
          l.paymentMethod,
          child: Segmented<String>(
            items: {
              for (final m in ['bank', 'cash', 'card']) m: methodLabel(context, m),
            },
            value: _method,
            onChanged: (m) => setState(() => _method = m),
          ),
        ),
        const SizedBox(height: 14),
        Field(l.note, child: TextField(controller: _note)),
        const SizedBox(height: 14),
        Group(
          children: [
            RowTile(
              leading: IconBox(_receipt == null ? LucideIcons.paperclip : LucideIcons.circleCheck, color: _receipt == null ? C.primary : C.green),
              title: _receipt == null ? l.attachReceipt : l.receiptAttached,
              subtitle: _receipt?.name,
              onTap: () async {
                final p = context.isWide ? await pickAnyFile() : await pickPhoto();
                if (p != null) setState(() => _receipt = p);
              },
            ),
            SwitchRow(title: l.notifyClient, subtitle: l.notifyClientHint, value: _notify, onChanged: (b) => setState(() => _notify = b)),
          ],
        ),
        if (finance != null) ...[
          const SizedBox(height: 14),
          AppCard(
            color: C.subtle,
            child: Column(
              children: [
                Row(
                  children: [
                    Text(l.afterSavePaid, style: sub),
                    const Spacer(),
                    Text(context.moneyU(finance.paid + amount), style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(l.remains, style: sub),
                    const Spacer(),
                    Text(
                      context.moneyU((finance.estimateTotal - finance.paid - amount).clamp(0, 1 << 62)),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        AppButton(l.savePayment, primary: true, loading: _busy, onPressed: amount > 0 ? _save : null),
      ],
    );
  }
}
