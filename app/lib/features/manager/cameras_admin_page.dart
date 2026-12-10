import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api.dart';
import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/inputs.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';

enum _CamFilter { all, offline, unassigned }

/// All cameras of the EZVIZ account, their project links and the EZVIZ keys.
class CamerasAdminPage extends ConsumerStatefulWidget {
  const CamerasAdminPage({super.key});

  @override
  ConsumerState<CamerasAdminPage> createState() => _CamerasAdminPageState();
}

class _CamerasAdminPageState extends ConsumerState<CamerasAdminPage> {
  _CamFilter _filter = _CamFilter.all;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final settings = ref.watch(ezvizSettingsProvider);
    final configured = settings.value?['configured'] == true;
    final cameras = ref.watch(ezvizCamerasProvider);
    final all = cameras.value ?? const <EzvizCamera>[];
    final shown = switch (_filter) {
      _CamFilter.all => all,
      _CamFilter.offline => all.where((c) => !c.isOnline).toList(),
      _CamFilter.unassigned => all.where((c) => c.projectId == null).toList(),
    };

    return AppPage(
      title: l.tabCameras,
      actions: [if (configured) NavIcon(LucideIcons.plus, tooltip: l.addCamera, onTap: () => showAddCamera(context))],
      onRefresh: () async {
        ref
          ..invalidate(ezvizSettingsProvider)
          ..invalidate(ezvizCamerasProvider);
        await ref.read(ezvizSettingsProvider.future);
      },
      children: [
        AsyncBody(
          settings,
          onRetry: () => ref.invalidate(ezvizSettingsProvider),
          data: (s) => Group(
            children: [
              RowTile(
                leading: IconBox(
                  configured ? LucideIcons.circleCheck : LucideIcons.keyRound,
                  color: configured ? C.green : C.orange,
                  bg: configured ? C.greenBg : C.orangeBg,
                ),
                title: configured ? l.ezvizConnected : l.ezvizNotConnected,
                subtitle: configured ? '${s['app_key'] ?? ''} · ${s['region'] ?? ''}' : l.ezvizKeysHint,
                chevron: true,
                onTap: () => showEzvizKeys(context, s),
              ),
            ],
          ),
        ),
        if (configured) ...[
          ChipsRow(
            children: [
              AppChip(l.filterAll(all.length), selected: _filter == _CamFilter.all, onTap: () => setState(() => _filter = _CamFilter.all)),
              AppChip(
                l.filterOffline(all.where((c) => !c.isOnline).length),
                selected: _filter == _CamFilter.offline,
                onTap: () => setState(() => _filter = _CamFilter.offline),
              ),
              AppChip(
                l.filterUnassigned(all.where((c) => c.projectId == null).length),
                selected: _filter == _CamFilter.unassigned,
                onTap: () => setState(() => _filter = _CamFilter.unassigned),
              ),
            ],
          ),
          AsyncBody(
            cameras,
            onRetry: () => ref.invalidate(ezvizCamerasProvider),
            data: (_) => shown.isEmpty
                ? Column(
                    children: [
                      EmptyNote(l.noCameras, icon: LucideIcons.videoOff),
                      AppButton(l.addCamera, icon: LucideIcons.plus, onPressed: () => showAddCamera(context)),
                    ],
                  )
                : Group(
                    children: [
                      for (final c in shown)
                        RowTile(
                          leading: IconBox(c.isOnline ? LucideIcons.video : LucideIcons.videoOff, color: c.isOnline ? C.primary : C.muted),
                          title: c.name,
                          subtitle: Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(color: c.isOnline ? C.greenDot : C.muted2, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${c.isOnline ? l.online : l.offline} · ${c.projectName ?? l.noProject}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: sub,
                                ),
                              ),
                            ],
                          ),
                          trailing: c.projectId == null ? Pill(l.unassigned, tone: Tone.orange) : null,
                          chevron: true,
                          onTap: () => _actions(context, c),
                        ),
                    ],
                  ),
          ),
        ],
      ],
    );
  }

  Future<void> _actions(BuildContext context, EzvizCamera c) {
    final l = context.l;
    final api = ref.read(apiProvider);
    void refresh() {
      ref
        ..invalidate(ezvizCamerasProvider)
        ..invalidate(dashboardProvider);
      if (c.projectId != null) refreshProjectCameras(ref, c.projectId!);
    }

    return showAppSheet<void>(
      context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(c.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          Text([c.serial, ?c.model].join(' · '), style: sub),
          const SizedBox(height: 12),
          Group(
            children: [
              SheetAction(
                icon: LucideIcons.circlePlay,
                title: l.liveView,
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/m/cameras/${c.serial}');
                },
              ),
              SheetAction(
                icon: LucideIcons.link,
                title: c.projectId == null ? l.assign : '${l.assign} · ${c.projectName}',
                onTap: () async {
                  Navigator.pop(ctx);
                  final id = await pickProject(context, ref);
                  if (id == null || !context.mounted) return;
                  if (await guard(context, () => api.put('/cameras/${c.serial}', {'project_id': id}))) {
                    refresh();
                    refreshProjectCameras(ref, id);
                  }
                },
              ),
              SheetAction(
                icon: LucideIcons.pencil,
                title: l.rename,
                onTap: () async {
                  Navigator.pop(ctx);
                  final name = await _prompt(context, l.rename, c.name);
                  if (name == null || name.isEmpty || !context.mounted) return;
                  if (await guard(context, () => api.put('/cameras/${c.serial}', {'name': name}))) refresh();
                },
              ),
              if (c.projectId != null)
                SheetAction(
                  icon: LucideIcons.unlink,
                  title: l.unlink,
                  onTap: () async {
                    Navigator.pop(ctx);
                    if (await guard(context, () => api.put('/cameras/${c.serial}', {'project_id': null}))) refresh();
                  },
                ),
              SheetAction(
                icon: LucideIcons.trash2,
                title: l.removeCamera,
                danger: true,
                onTap: () async {
                  Navigator.pop(ctx);
                  if (!await confirmDialog(context, title: l.confirmDelete(c.name), message: l.cannotUndo, action: l.delete)) return;
                  if (context.mounted && await guard(context, () => api.delete('/cameras/${c.serial}'))) refresh();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void refreshProjectCameras(WidgetRef ref, int projectId) {
  ref
    ..invalidate(projectCamerasProvider(projectId))
    ..invalidate(projectProvider(projectId));
}

Future<String?> _prompt(BuildContext context, String title, String initial) {
  final c = TextEditingController(text: initial);
  return showAppSheet<String>(
    context,
    builder: (ctx) => SheetForm(
      header: SheetHeader(title: title, onSave: () => Navigator.pop(ctx, c.text.trim())),
      children: [
        const SizedBox(height: 12),
        TextField(controller: c, autofocus: true, maxLength: 50, onSubmitted: (v) => Navigator.pop(ctx, v.trim())),
      ],
    ),
  );
}

/// Choose one of the projects (sheet). Returns its id.
Future<int?> pickProject(BuildContext context, WidgetRef ref, {String? title}) async {
  final List<Project> list = ref.read(projectsProvider).value ?? await ref.read(projectsProvider.future);
  if (!context.mounted) return null;
  return showAppSheet<int>(
    context,
    scrollable: true,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title ?? ctx.l.selectProject, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Group(
          children: [
            for (final p in list.where((p) => p.status != 'completed'))
              RowTile(
                leading: const IconBox(LucideIcons.building2),
                title: p.name,
                subtitle: p.clients.map((c) => c.name).join(', '),
                onTap: () => Navigator.pop(ctx, p.id),
              ),
          ],
        ),
      ],
    ),
  );
}

/// EZVIZ AppKey / AppSecret, checked and stored by the server.
Future<void> showEzvizKeys(BuildContext context, Json settings) {
  return showAppSheet<void>(context, builder: (_) => _EzvizKeys(settings: settings));
}

class _EzvizKeys extends ConsumerStatefulWidget {
  const _EzvizKeys({required this.settings});
  final Json settings;

  @override
  ConsumerState<_EzvizKeys> createState() => _EzvizKeysState();
}

class _EzvizKeysState extends ConsumerState<_EzvizKeys> {
  final _key = TextEditingController();
  final _secret = TextEditingController();
  String? _region;
  bool _busy = false;

  Future<void> _save() async {
    if (_key.text.trim().isEmpty || _secret.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final ok = await guard(
      context,
      () => ref.read(apiProvider).put('/ezviz/settings', {'app_key': _key.text.trim(), 'app_secret': _secret.text.trim(), 'region': _region}),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref
        ..invalidate(ezvizSettingsProvider)
        ..invalidate(ezvizCamerasProvider);
      Navigator.pop(context);
      toast(context, context.l.ezvizConnected);
    }
  }

  Future<void> _disconnect() async {
    final l = context.l;
    if (!await confirmDialog(context, title: l.disconnect, message: l.ezvizKeys, action: l.disconnect)) return;
    if (!mounted) return;
    if (await guard(context, () => ref.read(apiProvider).delete('/ezviz/settings'))) {
      ref
        ..invalidate(ezvizSettingsProvider)
        ..invalidate(ezvizCamerasProvider);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final regions = [for (final r in (widget.settings['regions'] as List?) ?? const []) '$r'];
    final source = widget.settings['source'];
    return SheetForm(
      header: SheetHeader(title: l.ezvizKeys, onSave: _save, saving: _busy),
      children: [
        const SizedBox(height: 8),
        Text(l.ezvizKeysText, style: sub),
        if (source != null) ...[const SizedBox(height: 6), Text(l.ezvizSource('$source · ${widget.settings['app_key'] ?? ''}'), style: sub)],
        const SizedBox(height: 14),
        Field('AppKey', child: TextField(controller: _key, autocorrect: false)),
        const SizedBox(height: 14),
        Field('AppSecret', child: TextField(controller: _secret, autocorrect: false, obscureText: true)),
        const SizedBox(height: 14),
        Field(
          l.region,
          child: SelectField<String>(
            value: _region,
            title: l.region,
            options: {null: l.regionAuto, for (final r in regions) r: r},
            onChanged: (r) => setState(() => _region = r),
          ),
        ),
        const SizedBox(height: 16),
        AppButton(l.ezvizSaveKeys, primary: true, loading: _busy, onPressed: _save),
        if (widget.settings['source'] == 'database') ...[const SizedBox(height: 10), AppButton(l.disconnect, danger: true, onPressed: _disconnect)],
      ],
    );
  }
}

/// Add a camera from its label: serial + 6-letter code, optional project.
Future<void> showAddCamera(BuildContext context, {int? projectId}) {
  return showAppSheet<void>(context, builder: (_) => _AddCamera(projectId: projectId));
}

class _AddCamera extends ConsumerStatefulWidget {
  const _AddCamera({this.projectId});
  final int? projectId;

  @override
  ConsumerState<_AddCamera> createState() => _AddCameraState();
}

class _AddCameraState extends ConsumerState<_AddCamera> {
  final _serial = TextEditingController();
  final _code = TextEditingController();
  final _name = TextEditingController();
  late int? _projectId = widget.projectId;
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(apiProvider).post('/cameras', {
        'serial': _serial.text.trim().toUpperCase(),
        'validate_code': _code.text.trim().toUpperCase(),
        'name': _name.text.trim(),
        'project_id': _projectId,
      });
      ref
        ..invalidate(ezvizCamerasProvider)
        ..invalidate(dashboardProvider);
      if (_projectId != null) refreshProjectCameras(ref, _projectId!);
      if (mounted) {
        Navigator.pop(context);
        toast(context, context.l.saved);
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final projects = ref.watch(projectsProvider).value ?? const <Project>[];
    final upper = [FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')), _Upper()];
    return SheetForm(
      header: SheetHeader(title: l.addCamera),
      children: [
        const SizedBox(height: 8),
        Text(l.addCameraHint, style: sub),
        const SizedBox(height: 14),
        Field(
          l.serial,
          child: TextField(
            controller: _serial,
            autocorrect: false,
            inputFormatters: upper,
            decoration: const InputDecoration(hintText: 'BG1234567'),
          ),
        ),
        const SizedBox(height: 14),
        Field(
          l.verifyCode,
          child: TextField(
            controller: _code,
            autocorrect: false,
            maxLength: 6,
            inputFormatters: upper,
            decoration: const InputDecoration(hintText: 'ABCDEF', counterText: ''),
          ),
        ),
        const SizedBox(height: 14),
        Field(
          l.cameraName,
          hint: l.cameraNameHint,
          child: TextField(
            controller: _name,
            maxLength: 50,
            decoration: const InputDecoration(counterText: ''),
          ),
        ),
        const SizedBox(height: 14),
        Field(
          l.project,
          child: SelectField<int>(
            value: _projectId,
            title: l.selectProject,
            options: {null: l.noProject, for (final p in projects) p.id: p.name},
            onChanged: (id) => setState(() => _projectId = id),
          ),
        ),
        if (_error != null) ...[const SizedBox(height: 10), Text(_error!, style: const TextStyle(color: C.red))],
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: Listenable.merge([_serial, _code]),
          builder: (context, _) => AppButton(
            l.checkAndAdd,
            primary: true,
            loading: _busy,
            onPressed: _serial.text.trim().length >= 5 && _code.text.trim().length == 6 ? _save : null,
          ),
        ),
      ],
    );
  }
}

class _Upper extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) => newValue.copyWith(text: newValue.text.toUpperCase());
}
