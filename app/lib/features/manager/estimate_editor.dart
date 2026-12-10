import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/inputs.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import 'labels.dart';

void openEstimateEditor(BuildContext context, int projectId) {
  Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => EstimateEditorPage(projectId: projectId)));
}

class _Line {
  _Line();
  _Line.from(EstimateLine l) : id = l.id, name = l.name, type = l.type, unit = l.unit, quantity = l.quantity, unitPrice = l.unitPrice;
  int? id;
  String name = '';
  String type = 'material';
  String? unit;
  double quantity = 1;
  int unitPrice = 0;
  int get amount => (quantity * unitPrice).round();

  Json toJson() => {'id': id, 'name': name, 'type': type, 'unit': unit, 'quantity': quantity, 'unit_price': unitPrice};
}

class _Stage {
  _Stage(this.id, this.name, this.lines);
  final int id;
  final String name;
  final List<_Line> lines;
  int get total => lines.fold(0, (s, l) => s + l.amount);
}

/// Edit the smeta by stage; each save becomes a new version the client sees.
class EstimateEditorPage extends ConsumerStatefulWidget {
  const EstimateEditorPage({super.key, required this.projectId});
  final int projectId;

  @override
  ConsumerState<EstimateEditorPage> createState() => _EstimateEditorPageState();
}

class _EstimateEditorPageState extends ConsumerState<EstimateEditorPage> {
  List<_Stage>? _stages;
  int _version = 0;
  bool _dirty = false;
  bool _busy = false;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref.read(estimateProvider(widget.projectId).future).then((e) {
      if (!mounted) return;
      setState(() {
        _version = e.version;
        _stages = [
          for (final s in e.stages) _Stage(s.id, s.name, [for (final l in s.lines) _Line.from(l)]),
        ];
      });
    }, onError: (Object e) => mounted ? toast(context, errorText(context, e)) : null);
  }

  int get _total => _stages?.fold<int>(0, (s, st) => s + st.total) ?? 0;

  Future<void> _save() async {
    setState(() => _busy = true);
    final body = {
      'note': _note.text.trim(),
      'stages': [
        for (final s in _stages!)
          {
            'id': s.id,
            'lines': [for (final l in s.lines) l.toJson()],
          },
      ],
    };
    final ok = await guard(context, () => ref.read(apiProvider).put('/projects/${widget.projectId}/estimate', body));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      refreshProject(ref, widget.projectId);
      ref.invalidate(estimateVersionsProvider(widget.projectId));
      Navigator.pop(context);
      toast(context, context.l.saved);
    }
  }

  Future<void> _editLine(_Stage stage, [_Line? line]) async {
    final result = await showAppSheet<_Line?>(context, builder: (_) => _LineForm(line: line));
    if (result == null) return;
    setState(() {
      _dirty = true;
      if (result.name.isEmpty) {
        stage.lines.remove(line); // deleted
      } else if (line == null) {
        stage.lines.add(result);
      }
    });
  }

  Future<bool> _confirmLeave() async {
    if (!_dirty) return true;
    final l = context.l;
    return confirmDialog(context, title: l.unsavedChanges, message: l.cannotUndo, action: l.close);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final stages = _stages;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && await _confirmLeave() && context.mounted) {
          _dirty = false;
          Navigator.pop(context);
        }
      },
      child: AppPage(
        title: l.tabEstimate,
        largeTitle: false,
        leading: const NavClose(),
        bottomBar: stages == null
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(l.totalEstimate, style: sub),
                      const Spacer(),
                      Text(context.moneyU(_total), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppButton(l.saveAsVersion(_version + 1), primary: true, loading: _busy, onPressed: _dirty ? _save : null),
                ],
              ),
        children: [
          if (stages == null) const Loading(),
          if (stages != null) ...[
            Text(l.estimateVersionHint, style: sub),
            for (final s in stages)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Caption(s.name)),
                      Text(
                        context.short(s.total),
                        style: sub.copyWith(fontWeight: FontWeight.w600, color: C.text),
                      ),
                      const SizedBox(width: 4),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Group(
                    children: [
                      for (final line in s.lines)
                        RowTile(
                          title: line.name,
                          subtitle: '${qty(line.quantity)} ${line.unit ?? ''} × ${context.money(line.unitPrice)} · ${costTypeLabel(context, line.type)}',
                          trailing: Text(context.money(line.amount), style: const TextStyle(fontWeight: FontWeight.w600)),
                          onTap: () => _editLine(s, line),
                        ),
                      RowTile(
                        leading: const Icon(LucideIcons.plus, color: C.blue, size: 20),
                        title: Text(
                          l.addLine,
                          style: const TextStyle(color: C.blue, fontWeight: FontWeight.w500, fontSize: 16),
                        ),
                        onTap: () => _editLine(s),
                      ),
                    ],
                  ),
                ],
              ),
            Field(
              l.note,
              child: TextField(controller: _note, onChanged: (_) {}),
            ),
          ],
        ],
      ),
    );
  }
}

/// Returns the edited line; a line with an empty name means "delete".
class _LineForm extends StatefulWidget {
  const _LineForm({this.line});
  final _Line? line;

  @override
  State<_LineForm> createState() => _LineFormState();
}

class _LineFormState extends State<_LineForm> {
  late final _name = TextEditingController(text: widget.line?.name);
  late final _unit = TextEditingController(text: widget.line?.unit);
  late final _qty = TextEditingController(text: widget.line == null ? '1' : qty(widget.line!.quantity));
  late final _price = TextEditingController(text: moneyText(widget.line?.unitPrice));
  late String _type = widget.line?.type ?? 'material';

  void _done() {
    final q = parseQty(_qty.text);
    final p = parseMoney(_price.text);
    if (_name.text.trim().isEmpty || q == null || p == null) {
      toast(context, context.l.required);
      return;
    }
    final line = widget.line ?? _Line();
    line
      ..name = _name.text.trim()
      ..unit = _unit.text.trim().isEmpty ? null : _unit.text.trim()
      ..quantity = q
      ..unitPrice = p
      ..type = _type;
    Navigator.pop(context, line);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final amount = ((parseQty(_qty.text) ?? 0) * (parseMoney(_price.text) ?? 0)).round();
    return SheetForm(
      header: SheetHeader(title: widget.line == null ? l.addLine : l.edit, onSave: _done, saveLabel: l.done),
      children: [
        const SizedBox(height: 12),
        Field(
          l.lineName,
          child: TextField(controller: _name, autofocus: widget.line == null),
        ),
        const SizedBox(height: 14),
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
              width: 100,
              child: Field(l.unit, child: TextField(controller: _unit)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Field(
          l.price,
          child: MoneyField(controller: _price, onChanged: (_) => setState(() {})),
        ),
        const SizedBox(height: 14),
        Field(
          l.type,
          child: SelectField<String>(
            value: _type,
            options: {for (final t in costTypes) t: costTypeLabel(context, t)},
            onChanged: (t) => setState(() => _type = t ?? _type),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Text(l.amountSum, style: sub),
            const Spacer(),
            Text(context.money(amount), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          ],
        ),
        if (widget.line != null) ...[
          const SizedBox(height: 16),
          AppButton(l.delete, danger: true, icon: LucideIcons.trash2, onPressed: () => Navigator.pop(context, _Line())),
        ],
      ],
    );
  }
}
