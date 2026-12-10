import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/inputs.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import 'labels.dart';

/// Create a project, or edit one ([projectId]).
class ProjectFormPage extends ConsumerStatefulWidget {
  const ProjectFormPage({super.key, this.projectId});
  final int? projectId;

  @override
  ConsumerState<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends ConsumerState<ProjectFormPage> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _area = TextEditingController();
  final _desc = TextEditingController();
  String _type = 'house';
  String _status = 'design';
  DateTime? _start;
  DateTime? _handover;
  int? _managerId;
  Set<int> _clients = {};
  bool _loaded = false;
  bool _busy = false;

  bool get _editing => widget.projectId != null;

  @override
  void initState() {
    super.initState();
    if (_editing) {
      ref.read(projectProvider(widget.projectId!).future).then((p) {
        if (!mounted) return;
        setState(() {
          _name.text = p.name;
          _address.text = p.address ?? '';
          _area.text = p.area == null ? '' : qty(p.area);
          _desc.text = p.description ?? '';
          _type = p.type;
          _status = p.status;
          _start = p.startsOn;
          _handover = p.handoverOn;
          _managerId = p.manager?.id;
          _clients = p.clients.map((c) => c.id).toSet();
          _loaded = true;
        });
      });
    } else {
      _loaded = true;
      _managerId = ref.read(authProvider).user?.id;
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      toast(context, context.l.required);
      return;
    }
    setState(() => _busy = true);
    final body = {
      'name': _name.text.trim(),
      'type': _type,
      'status': _status,
      'address': _address.text.trim(),
      'area': parseQty(_area.text),
      'description': _desc.text.trim(),
      'starts_on': _start == null ? null : apiDate(_start!),
      'handover_on': _handover == null ? null : apiDate(_handover!),
      'manager_id': _managerId,
      'client_ids': _clients.toList(),
    };
    final api = ref.read(apiProvider);
    Json? created;
    final ok = await guard(context, () async {
      if (_editing) {
        await api.put('/projects/${widget.projectId}', body);
      } else {
        created = asMap(await api.post('/projects', body));
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    ref
      ..invalidate(projectsProvider)
      ..invalidate(dashboardProvider)
      ..invalidate(usersProvider);
    if (_editing) {
      refreshProject(ref, widget.projectId!);
      context.pop();
    } else {
      context.pop();
      final id = asInt(created?['id']);
      if (id > 0) context.go('/m/projects/$id');
    }
  }

  Future<void> _delete() async {
    final l = context.l;
    if (!await confirmDialog(context, title: l.deleteProject, message: l.deleteProjectHint, action: l.delete)) return;
    if (!mounted) return;
    if (await guard(context, () => ref.read(apiProvider).delete('/projects/${widget.projectId}'))) {
      ref
        ..invalidate(projectsProvider)
        ..invalidate(dashboardProvider);
      if (mounted) context.go('/m/projects');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final users = ref.watch(usersProvider).value ?? const <User>[];
    final managers = users.where((u) => u.isManager && u.isActive).toList();
    final clients = users.where((u) => !u.isManager && (u.isActive || _clients.contains(u.id))).toList();

    return AppPage(
      title: _editing ? l.projectSettings : l.newProject,
      largeTitle: false,
      leading: NavClose(onTap: () => context.pop()),
      actions: [NavIcon(LucideIcons.check, primary: true, busy: _busy, tooltip: _editing ? l.save : l.createProject, onTap: _save)],
      children: [
        if (!_loaded) const Loading(),
        if (_loaded) ...[
          Field(
            l.projectName,
            child: TextField(controller: _name, autofocus: !_editing),
          ),
          Field(
            l.objectType,
            child: Segmented<String>(
              items: {
                for (final t in ['house', 'apartment', 'office']) t: projectTypeLabel(context, t),
              },
              value: _type,
              onChanged: (t) => setState(() => _type = t),
            ),
          ),
          Field(
            l.status,
            child: SelectField<String>(
              value: _status,
              title: l.status,
              options: {
                for (final s in ['design', 'construction', 'paused', 'completed']) s: projectStatusLabel(context, s),
              },
              onChanged: (s) => setState(() => _status = s ?? _status),
            ),
          ),
          Field(l.address, child: TextField(controller: _address)),
          Field(
            l.area,
            child: TextField(controller: _area, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          ),
          Row(
            children: [
              Expanded(
                child: Field(
                  l.startsOn,
                  child: DateField(value: _start, clearable: true, onChanged: (d) => setState(() => _start = d)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Field(
                  l.handoverDate,
                  child: DateField(value: _handover, clearable: true, onChanged: (d) => setState(() => _handover = d)),
                ),
              ),
            ],
          ),
          Field(
            l.responsibleManager,
            child: SelectField<int>(
              value: _managerId,
              title: l.responsibleManager,
              options: {null: l.notSet, for (final m in managers) m.id: m.name},
              onChanged: (id) => setState(() => _managerId = id),
            ),
          ),
          Caption(l.clients),
          Text(l.accessHint, style: sub),
          Group(
            children: [
              if (clients.isEmpty) RowTile(title: Text(l.nothingYet, style: sub)),
              for (final c in clients)
                RowTile(
                  leading: Avatar(c.initials),
                  title: c.name,
                  subtitle: [c.login, ?c.phone].join(' · '),
                  trailing: AppSwitch(value: _clients.contains(c.id), onChanged: (v) => setState(() => v ? _clients.add(c.id) : _clients.remove(c.id))),
                  onTap: () => setState(() => _clients.contains(c.id) ? _clients.remove(c.id) : _clients.add(c.id)),
                ),
            ],
          ),
          Field(l.description, child: TextField(controller: _desc, minLines: 3, maxLines: 6)),
          AppButton(_editing ? l.save : l.createProject, primary: true, loading: _busy, onPressed: _save),
          if (_editing) AppButton(l.deleteProject, danger: true, icon: LucideIcons.trash2, onPressed: _delete),
        ],
      ],
    );
  }
}
