import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/pick.dart';
import '../../core/session.dart';
import '../../ui/inputs.dart';
import '../../ui/media.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import '../client/project_picker.dart';
import 'update_card.dart';

class ClientStagesPage extends ConsumerWidget {
  const ClientStagesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ClientProjectScope(
    title: context.l.tabStages,
    builder: (id) => StagesView(projectId: id, manager: false),
  );
}

class ManagerStagesPage extends StatelessWidget {
  const ManagerStagesPage({super.key, required this.projectId});
  final int projectId;

  @override
  Widget build(BuildContext context) => StagesView(projectId: projectId, manager: true);
}

class StagesView extends ConsumerWidget {
  const StagesView({super.key, required this.projectId, required this.manager});
  final int projectId;
  final bool manager;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final project = ref.watch(projectProvider(projectId));
    final stages = ref.watch(stagesProvider(projectId));
    final updates = ref.watch(updatesProvider(projectId));
    final wide = context.isWide;

    final timeline = AsyncBody(
      stages,
      onRetry: () => ref.invalidate(stagesProvider(projectId)),
      data: (list) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(
              children: [
                for (final (i, s) in list.indexed)
                  _StageRow(
                    stage: s,
                    number: i + 1,
                    last: i == list.length - 1,
                    onTap: manager ? () => showProgressSheet(context, ref, projectId, s) : null,
                    onLongPress: manager ? () => showStageForm(context, ref, projectId, stage: s) : null,
                  ),
              ],
            ),
          ),
          if (manager) ...[
            const SizedBox(height: 8),
            Text(l.stageUpdateHint, style: sub),
            const SizedBox(height: 10),
            AppButton(l.addStage, icon: LucideIcons.plus, onPressed: () => showStageForm(context, ref, projectId)),
          ],
        ],
      ),
    );

    final news = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.news, action: manager ? l.postUpdate : null, onAction: () => showProgressSheet(context, ref, projectId, null)),
        const SizedBox(height: 10),
        AsyncBody(
          updates,
          onRetry: () => ref.invalidate(updatesProvider(projectId)),
          data: (list) => list.isEmpty
              ? EmptyNote(l.noNews, icon: LucideIcons.megaphone)
              : Column(
                  children: [
                    for (final u in list) ...[
                      UpdateCard(
                        u,
                        onDelete: manager
                            ? () async {
                                if (!await confirmDialog(context, title: l.delete, message: l.cannotUndo, action: l.delete)) return;
                                if (context.mounted && await guard(context, () => ref.read(apiProvider).delete('/updates/${u.id}'))) {
                                  refreshProject(ref, projectId);
                                }
                              }
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
        ),
      ],
    );

    return AppPage(
      title: manager ? l.stagesAndProgress : l.tabStages,
      back: manager ? l.project : null,
      actions: [if (manager) NavIcon(LucideIcons.megaphone, tooltip: l.postUpdate, onTap: () => showProgressSheet(context, ref, projectId, null))],
      onRefresh: () async {
        refreshProject(ref, projectId);
        await ref.read(stagesProvider(projectId).future);
      },
      children: [
        AsyncBody(project, data: (p) => _Header(p)),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: timeline),
              const SizedBox(width: 16),
              Expanded(child: news),
            ],
          )
        else ...[
          timeline,
          news,
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.p);
  final ProjectDetail p;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final behind = p.handoverOn != null && p.startsOn != null && _expected(p) - p.progress > 10;
    return AppCard(
      child: Row(
        children: [
          ProgressRing(p.progress, size: 104, label: l.overallReadiness),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (p.startsOn != null) Pill(behind ? l.behindSchedule : l.onSchedule, tone: behind ? Tone.orange : Tone.green),
                const SizedBox(height: 8),
                if (p.startsOn != null) Text(l.startedOn(context.date(p.startsOn)), style: sub),
                if (p.handoverOn != null)
                  Text(
                    l.handoverDateLabel(context.date(p.handoverOn)),
                    style: sub.copyWith(color: C.text, fontWeight: FontWeight.w500),
                  ),
                const SizedBox(height: 4),
                Text('${p.stagesDone} / ${p.stagesCount} · ${l.statusDone.toLowerCase()}', style: sub),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Share of the planned time already gone, in percent.
  static int _expected(Project p) {
    final total = p.handoverOn!.difference(p.startsOn!).inDays;
    if (total <= 0) return 100;
    final gone = DateTime.now().difference(p.startsOn!).inDays;
    return (gone * 100 / total).clamp(0, 100).round();
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({required this.stage, required this.number, required this.last, this.onTap, this.onLongPress});
  final Stage stage;
  final int number;
  final bool last;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = stage.progress;
    final done = p >= 100;
    final active = p > 0 && !done;
    final dates = [if (stage.startsOn != null) context.dayMonth(stage.startsOn), if (stage.endsOn != null) context.dayMonth(stage.endsOn)].join(' – ');
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      scale: 0.98,
      radius: 12,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: done ? C.primary : (active ? Colors.white : C.subtle),
                    shape: BoxShape.circle,
                    border: Border.all(color: active ? C.primary : (done ? C.primary : C.border), width: active ? 2 : 1),
                  ),
                  alignment: Alignment.center,
                  child: done
                      ? const Icon(LucideIcons.check, size: 16, color: Colors.white)
                      : Text(
                          '$number',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: active ? C.text : C.muted),
                        ),
                ),
                if (!last)
                  Expanded(
                    child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 4), color: done ? C.primary : C.border),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18, top: 3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            stage.name,
                            style: TextStyle(fontSize: 16, fontWeight: active ? FontWeight.w600 : FontWeight.w500, color: p == 0 ? C.zinc600 : C.text),
                          ),
                        ),
                        if (onTap != null) const Icon(LucideIcons.chevronRight, size: 18, color: C.muted),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [done ? l.statusDone : (active ? l.statusInProgress(p) : l.statusWaiting), if (dates.isNotEmpty) dates].join(' · '),
                      style: sub.copyWith(color: active ? C.blueText : C.muted),
                    ),
                    if (active) ...[const SizedBox(height: 8), Bar.single(p / 100, color: C.blue, height: 6)],
                    if ((stage.description ?? '').isNotEmpty) ...[const SizedBox(height: 4), Text(stage.description!, style: sub)],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Manager: set a stage's progress and/or post news (text, photos).
Future<void> showProgressSheet(BuildContext context, WidgetRef ref, int projectId, Stage? stage) {
  return showAppSheet<void>(
    context,
    builder: (_) => _ProgressSheet(projectId: projectId, stage: stage),
  );
}

class _ProgressSheet extends ConsumerStatefulWidget {
  const _ProgressSheet({required this.projectId, this.stage});
  final int projectId;
  final Stage? stage;

  @override
  ConsumerState<_ProgressSheet> createState() => _ProgressSheetState();
}

class _ProgressSheetState extends ConsumerState<_ProgressSheet> {
  late Stage? _stage = widget.stage;
  late double _value = (widget.stage?.progress ?? 0).toDouble();
  final _body = TextEditingController();
  final _photos = <Picked>[];
  bool _notify = true;
  bool _busy = false;

  bool get _changed => _stage != null && _value.round() != _stage!.progress;

  void _set(double v) {
    HapticFeedback.selectionClick();
    setState(() => _value = v.clamp(0, 100));
  }

  Future<void> _save() async {
    if (!_changed && _body.text.trim().isEmpty && _photos.isEmpty) return;
    setState(() => _busy = true);
    final form = FormData.fromMap({
      if (_stage != null) 'stage_id': _stage!.id,
      if (_changed) 'progress': _value.round(),
      'body': _body.text.trim(),
      'notify': flag(_notify),
      'photos': [for (final p in _photos) p.multipart],
    }, ListFormat.multiCompatible);
    final ok = await guard(context, () => ref.read(apiProvider).post('/projects/${widget.projectId}/updates', form));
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
    final stages = ref.watch(stagesProvider(widget.projectId)).value ?? const <Stage>[];
    return SheetForm(
      header: SheetHeader(title: _stage?.name ?? l.postUpdate, onSave: _save, saving: _busy),
      children: [
        const SizedBox(height: 8),
        Field(
          l.stage,
          child: SelectField<int>(
            value: _stage?.id,
            title: l.stage,
            options: {null: '—', for (final s in stages) s.id: '${s.name} · ${s.progress}%'},
            onChanged: (id) => setState(() {
              _stage = stages.where((s) => s.id == id).firstOrNull;
              _value = (_stage?.progress ?? 0).toDouble();
            }),
          ),
        ),
        if (_stage != null) ...[
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${_value.round()}%', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700, letterSpacing: -1)),
              const SizedBox(width: 10),
              if (_changed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text('${_stage!.progress}% → ${_value.round()}%', style: sub),
                ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(
              context,
            ).copyWith(activeTrackColor: C.primary, inactiveTrackColor: C.subtle, thumbColor: C.primary, overlayColor: const Color(0x1418181B), trackHeight: 6),
            child: Slider(value: _value, max: 100, divisions: 100, onChanged: (v) => setState(() => _value = v)),
          ),
          Row(
            children: [
              for (final (label, v) in [('−5', _value - 5), ('+5', _value + 5), ('+10', _value + 10), ('100%', 100.0)]) ...[
                Expanded(child: AppChip(label, onTap: () => _set(v))),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ],
        const SizedBox(height: 16),
        Field(l.messageToClient, child: TextField(controller: _body, minLines: 3, maxLines: 6)),
        const SizedBox(height: 12),
        SizedBox(
          height: 76,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Pressable(
                scale: 0.95,
                radius: 12,
                onTap: () async {
                  final picked = context.isWide ? await pickPhotos(limit: 10 - _photos.length) : [?await pickPhoto(camera: true)];
                  setState(() => _photos.addAll(picked.take(10 - _photos.length)));
                },
                onLongPress: () async {
                  final picked = await pickPhotos(limit: 10 - _photos.length);
                  setState(() => _photos.addAll(picked));
                },
                child: Container(
                  width: 76,
                  decoration: BoxDecoration(
                    color: C.subtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: C.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(LucideIcons.camera, size: 22),
                      const SizedBox(height: 4),
                      Text(l.photo, style: sub.copyWith(fontSize: 12)),
                    ],
                  ),
                ),
              ),
              if (!context.isWide) ...[
                const SizedBox(width: 8),
                Pressable(
                  scale: 0.95,
                  radius: 12,
                  onTap: () async {
                    final picked = await pickPhotos(limit: 10 - _photos.length);
                    setState(() => _photos.addAll(picked));
                  },
                  child: Container(
                    width: 76,
                    decoration: BoxDecoration(
                      color: C.subtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: C.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.image, size: 22),
                        const SizedBox(height: 4),
                        Text(l.fromGallery, style: sub.copyWith(fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ),
              ],
              for (final (i, p) in _photos.indexed) ...[
                const SizedBox(width: 8),
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(p.bytes, width: 76, height: 76, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => setState(() => _photos.removeAt(i)),
                        child: const CircleAvatar(
                          radius: 11,
                          backgroundColor: Color(0x99000000),
                          child: Icon(LucideIcons.x, size: 13, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Group(
          children: [SwitchRow(title: l.notifyClient, subtitle: l.notifyClientHint, value: _notify, onChanged: (b) => setState(() => _notify = b))],
        ),
        const SizedBox(height: 16),
        AppButton(l.save, primary: true, loading: _busy, onPressed: _save),
      ],
    );
  }
}

/// Manager: add or edit a stage.
Future<void> showStageForm(BuildContext context, WidgetRef ref, int projectId, {Stage? stage}) {
  return showAppSheet<void>(
    context,
    builder: (_) => _StageForm(projectId: projectId, stage: stage),
  );
}

class _StageForm extends ConsumerStatefulWidget {
  const _StageForm({required this.projectId, this.stage});
  final int projectId;
  final Stage? stage;

  @override
  ConsumerState<_StageForm> createState() => _StageFormState();
}

class _StageFormState extends ConsumerState<_StageForm> {
  late final _name = TextEditingController(text: widget.stage?.name);
  late final _desc = TextEditingController(text: widget.stage?.description);
  late DateTime? _start = widget.stage?.startsOn;
  late DateTime? _end = widget.stage?.endsOn;
  bool _busy = false;

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final body = {
      'name': _name.text.trim(),
      'description': _desc.text.trim(),
      'starts_on': _start == null ? null : apiDate(_start!),
      'ends_on': _end == null ? null : apiDate(_end!),
    };
    final api = ref.read(apiProvider);
    final ok = await guard(context, () async {
      widget.stage == null ? await api.post('/projects/${widget.projectId}/stages', body) : await api.put('/stages/${widget.stage!.id}', body);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      refreshProject(ref, widget.projectId);
      Navigator.pop(context);
    }
  }

  Future<void> _delete() async {
    final l = context.l;
    final s = widget.stage!;
    if (!await confirmDialog(context, title: l.confirmDelete(s.name), message: l.cannotUndo, action: l.delete)) return;
    if (mounted && await guard(context, () => ref.read(apiProvider).delete('/stages/${s.id}'))) {
      refreshProject(ref, widget.projectId);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SheetForm(
      header: SheetHeader(title: widget.stage == null ? l.addStage : l.editStage, onSave: _save, saving: _busy),
      children: [
        const SizedBox(height: 12),
        Field(
          l.stageName,
          child: TextField(controller: _name, autofocus: widget.stage == null),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Field(
                l.startDate,
                child: DateField(value: _start, clearable: true, onChanged: (d) => setState(() => _start = d)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Field(
                l.endDate,
                child: DateField(value: _end, clearable: true, onChanged: (d) => setState(() => _end = d)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Field(l.description, child: TextField(controller: _desc, minLines: 2, maxLines: 4)),
        if (widget.stage != null) ...[const SizedBox(height: 16), AppButton(l.delete, danger: true, icon: LucideIcons.trash2, onPressed: _delete)],
      ],
    );
  }
}
