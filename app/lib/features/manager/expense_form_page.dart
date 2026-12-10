import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/pick.dart';
import '../../core/session.dart';
import '../../ui/inputs.dart';
import '../../ui/media.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import 'labels.dart';

/// New or edited expense, with a receipt photo.
class ExpenseFormPage extends ConsumerStatefulWidget {
  const ExpenseFormPage({super.key, required this.projectId, this.expense});
  final int projectId;

  /// The expense to edit (passed from the list); null for a new one.
  final Expense? expense;

  @override
  ConsumerState<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends ConsumerState<ExpenseFormPage> {
  final _title = TextEditingController();
  final _qty = TextEditingController();
  final _unit = TextEditingController();
  final _price = TextEditingController();
  final _amount = TextEditingController();
  final _supplier = TextEditingController();
  DateTime _date = DateTime.now();
  String _type = 'material';
  int? _lineId;
  int? _stageId;
  bool _visible = true;
  Picked? _receipt;
  String? _receiptUrl;
  bool _removeReceipt = false;
  bool _busy = false;
  Expense? _editing;

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) _fill(widget.expense!);
  }

  void _fill(Expense e) {
    _editing = e;
    _title.text = e.title;
    _qty.text = qty(e.quantity);
    _unit.text = e.unit ?? '';
    _price.text = moneyText(e.unitPrice);
    _amount.text = moneyText(e.amount);
    _supplier.text = e.supplier ?? '';
    _date = e.spentOn ?? DateTime.now();
    _type = e.type;
    _lineId = e.lineId;
    _stageId = e.stageId;
    _visible = e.visibleToClient;
    _receiptUrl = e.receiptUrl;
  }

  int? get _computed {
    final q = parseQty(_qty.text);
    final p = parseMoney(_price.text);
    return q != null && p != null ? (q * p).round() : null;
  }

  Future<void> _photo() async {
    Picked? p;
    try {
      p = context.isWide ? await pickAnyFile() : await pickPhoto(camera: true);
    } catch (_) {
      p = await pickPhoto();
    }
    if (p != null) setState(() => _receipt = p);
  }

  Future<void> _save() async {
    final amount = _computed ?? parseMoney(_amount.text);
    if (_title.text.trim().isEmpty || amount == null) {
      toast(context, context.l.required);
      return;
    }
    setState(() => _busy = true);
    final q = parseQty(_qty.text);
    final p = parseMoney(_price.text);
    final form = FormData.fromMap({
      if (_editing != null) '_method': 'PUT',
      'title': _title.text.trim(),
      'type': _type,
      'spent_on': apiDate(_date),
      'estimate_line_id': _lineId ?? '',
      'stage_id': _stageId ?? '',
      'quantity': q ?? '',
      'unit': _unit.text.trim(),
      'unit_price': p ?? '',
      'amount': _computed == null ? amount : '',
      'supplier': _supplier.text.trim(),
      'visible_to_client': flag(_visible),
      if (_receipt != null) 'receipt': _receipt!.multipart,
      if (_removeReceipt && _receipt == null) 'remove_receipt': 1,
    });
    final api = ref.read(apiProvider);
    final path = _editing == null ? '/projects/${widget.projectId}/expenses' : '/expenses/${_editing!.id}';
    final ok = await guard(context, () => api.post(path, form));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      refreshProject(ref, widget.projectId);
      context.pop();
      toast(context, context.l.saved);
    }
  }

  Future<void> _delete() async {
    final l = context.l;
    final e = _editing!;
    if (!await confirmDialog(context, title: l.confirmDelete(e.title), message: l.cannotUndo, action: l.delete)) return;
    if (!mounted) return;
    if (await guard(context, () => ref.read(apiProvider).delete('/expenses/${e.id}'))) {
      refreshProject(ref, widget.projectId);
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final estimate = ref.watch(estimateProvider(widget.projectId)).value;
    final lines = <int?, String>{null: l.noLine};
    final lineStage = <int, int>{};
    for (final s in estimate?.stages ?? const <EstimateStage>[]) {
      for (final line in s.lines) {
        if (line.id == null) continue;
        lines[line.id] = '${s.name} · ${line.name}';
        lineStage[line.id!] = s.id;
      }
    }
    final stages = <int?, String>{null: '—', for (final s in estimate?.stages ?? const <EstimateStage>[]) s.id: s.name};
    final computed = _computed;

    return AppPage(
      title: _editing == null ? l.newExpense : l.editExpense,
      largeTitle: false,
      leading: NavClose(onTap: () => context.pop()),
      actions: [if (_editing != null) NavIcon(LucideIcons.trash2, danger: true, onTap: _delete, tooltip: l.delete)],
      bottomBar: AppButton(l.saveExpense, primary: true, loading: _busy, onPressed: _save),
      children: [
        // Receipt photo.
        Pressable(
          onTap: _photo,
          scale: 0.98,
          radius: 16,
          child: Container(
            height: _receipt != null || (_receiptUrl != null && !_removeReceipt) ? 200 : 120,
            decoration: BoxDecoration(
              color: C.subtle,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: C.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: _receipt != null && _receipt!.isImage
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(_receipt!.bytes, fit: BoxFit.cover),
                      _receiptBadge(l.receiptAttached),
                    ],
                  )
                : _receipt != null
                ? Center(child: Pill(_receipt!.name, icon: LucideIcons.fileText))
                : _receiptUrl != null && !_removeReceipt
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      NetImage(_receiptUrl),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => setState(() => _removeReceipt = true),
                          child: const CircleAvatar(
                            radius: 16,
                            backgroundColor: Color(0x99000000),
                            child: Icon(LucideIcons.x, size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(LucideIcons.camera, size: 28),
                      const SizedBox(height: 8),
                      Text(l.takeReceiptPhoto, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(l.takeReceiptPhotoHint, style: sub),
                    ],
                  ),
          ),
        ),
        Field(l.title, child: TextField(controller: _title)),
        Field(
          l.type,
          child: Segmented<String>(
            items: {
              for (final t in ['material', 'labor', 'equipment', 'transport']) t: costTypeLabel(context, t),
            },
            value: _type == 'other' ? 'material' : _type,
            onChanged: (t) => setState(() => _type = t),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Field(
                l.quantity,
                child: TextField(controller: _qty, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {})),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 90,
              child: Field(l.unit, child: TextField(controller: _unit)),
            ),
          ],
        ),
        Field(
          l.price,
          child: MoneyField(controller: _price, onChanged: (_) => setState(() {})),
        ),
        Field(
          l.amountSum,
          hint: computed != null ? l.calcFromQty : null,
          child: computed != null
              ? InputDecorator(
                  decoration: const InputDecoration(),
                  child: Text(context.money(computed), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                )
              : MoneyField(controller: _amount),
        ),
        Field(
          l.date,
          child: DateField(value: _date, onChanged: (d) => setState(() => _date = d ?? _date)),
        ),
        Field(
          l.estimateLine,
          child: SelectField<int>(
            value: _lineId,
            title: l.estimateLine,
            options: lines,
            onChanged: (id) => setState(() {
              _lineId = id;
              if (id != null) _stageId = lineStage[id];
            }),
          ),
        ),
        if (_lineId == null)
          Field(
            l.estimateStage,
            child: SelectField<int>(value: _stageId, title: l.estimateStage, options: stages, onChanged: (id) => setState(() => _stageId = id)),
          ),
        Field(l.supplier, child: TextField(controller: _supplier)),
        Group(
          children: [
            SwitchRow(
              title: l.showToClient,
              subtitle: l.showToClientHint,
              value: _visible,
              onChanged: (b) => setState(() => _visible = b),
              icon: LucideIcons.eye,
            ),
          ],
        ),
      ],
    );
  }

  Widget _receiptBadge(String text) => Positioned(
    left: 10,
    bottom: 10,
    child: Pill(text, tone: Tone.green, icon: LucideIcons.circleCheck),
  );
}
