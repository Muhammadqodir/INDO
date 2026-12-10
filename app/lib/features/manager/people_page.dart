import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';

class PeoplePage extends ConsumerStatefulWidget {
  const PeoplePage({super.key});

  @override
  ConsumerState<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends ConsumerState<PeoplePage> {
  Role _role = Role.client;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final users = ref.watch(usersProvider);
    final all = users.value ?? const <User>[];
    final q = _q.trim().toLowerCase();
    final shown = all
        .where((u) => u.role == _role)
        .where((u) => q.isEmpty || u.name.toLowerCase().contains(q) || (u.phone ?? '').contains(q) || u.login.contains(q))
        .toList();
    final me = ref.watch(authProvider).user;

    return AppPage(
      title: l.tabPeople,
      actions: [
        NavIcon(
          LucideIcons.userPlus,
          tooltip: l.addUser,
          onTap: () => showUserForm(context, role: _role),
        ),
      ],
      onRefresh: () async {
        ref.invalidate(usersProvider);
        await ref.read(usersProvider.future);
      },
      children: [
        Segmented<Role>(
          items: {Role.client: l.tabClientsN(all.where((u) => !u.isManager).length), Role.manager: l.tabManagersN(all.where((u) => u.isManager).length)},
          value: _role,
          onChanged: (r) => setState(() => _role = r),
        ),
        SearchField(hint: l.searchPeople, onChanged: (v) => setState(() => _q = v)),
        AsyncBody(
          users,
          onRetry: () => ref.invalidate(usersProvider),
          data: (_) => shown.isEmpty
              ? EmptyNote(l.nothingYet, icon: LucideIcons.users)
              : Group(
                  children: [
                    for (final u in shown)
                      RowTile(
                        leading: Opacity(opacity: u.isActive ? 1 : 0.5, child: Avatar(u.initials, size: 40)),
                        title: Row(
                          children: [
                            Flexible(
                              child: Text(
                                u.name,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16, color: u.isActive ? C.text : C.muted),
                              ),
                            ),
                            if (u.id == me?.id) ...[const SizedBox(width: 6), Pill(l.you)],
                            if (!u.isActive) ...[const SizedBox(width: 6), Pill(l.deactivated, tone: Tone.orange)],
                          ],
                        ),
                        subtitle: [u.isManager ? l.allProjects : (u.projects.isEmpty ? '—' : u.projects.map((p) => p.name).join(', ')), ?u.phone].join(' · '),
                        chevron: true,
                        onTap: () => showUserForm(context, user: u),
                      ),
                  ],
                ),
        ),
        Text(l.peopleHint, style: sub, textAlign: TextAlign.center),
      ],
    );
  }
}

String generatePassword() {
  const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
  final r = Random.secure();
  return List.generate(10, (_) => chars[r.nextInt(chars.length)]).join();
}

Future<void> showUserForm(BuildContext context, {User? user, Role role = Role.client}) {
  return showAppSheet<void>(
    context,
    builder: (_) => _UserForm(user: user, role: role),
  );
}

class _UserForm extends ConsumerStatefulWidget {
  const _UserForm({this.user, required this.role});
  final User? user;
  final Role role;

  @override
  ConsumerState<_UserForm> createState() => _UserFormState();
}

class _UserFormState extends ConsumerState<_UserForm> {
  late final _name = TextEditingController(text: widget.user?.name);
  late final _login = TextEditingController(text: widget.user?.login);
  late final _phone = TextEditingController(text: widget.user?.phone);
  final _password = TextEditingController(text: generatePassword());
  late Role _role = widget.user?.role ?? widget.role;
  late final Set<int> _projects = widget.user?.projects.map((p) => p.id).toSet() ?? {};
  bool _busy = false;

  User? get u => widget.user;

  Future<void> _save() async {
    setState(() => _busy = true);
    final body = {
      'name': _name.text.trim(),
      'login': _login.text.trim().toLowerCase(),
      'phone': _phone.text.trim(),
      'role': _role.name,
      'project_ids': _role == Role.client ? _projects.toList() : <int>[],
      if (u == null) 'password': _password.text,
    };
    final api = ref.read(apiProvider);
    final ok = await guard(context, () async {
      u == null ? await api.post('/users', body) : await api.put('/users/${u!.id}', body);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    ref
      ..invalidate(usersProvider)
      ..invalidate(projectsProvider);
    Navigator.pop(context);
    if (u == null) _showCredentials(context, _login.text.trim().toLowerCase(), _password.text);
  }

  Future<void> _resetPassword() async {
    final l = context.l;
    final password = generatePassword();
    if (!await confirmDialog(context, title: l.resetPassword, message: u!.name, action: l.resetPassword, destructive: false)) return;
    if (!mounted) return;
    if (await guard(context, () => ref.read(apiProvider).post('/users/${u!.id}/password', {'password': password}))) {
      ref.invalidate(usersProvider);
      if (mounted) {
        Navigator.pop(context);
        _showCredentials(context, u!.login, password);
      }
    }
  }

  Future<void> _toggleActive() async {
    final l = context.l;
    final api = ref.read(apiProvider);
    if (u!.isActive) {
      if (!await confirmDialog(context, title: l.deactivate, message: u!.name, action: l.deactivate)) return;
      if (!mounted) return;
      if (!await guard(context, () => api.delete('/users/${u!.id}'))) return;
    } else {
      if (!await guard(context, () => api.put('/users/${u!.id}', {'is_active': true}))) return;
    }
    ref.invalidate(usersProvider);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final projects = ref.watch(projectsProvider).value ?? const <Project>[];
    final me = ref.watch(authProvider).user;
    final self = u != null && u!.id == me?.id;
    return SheetForm(
      header: SheetHeader(title: u == null ? l.addUser : l.editUser, onSave: _save, saving: _busy),
      children: [
        const SizedBox(height: 12),
        if (!self) ...[
          Field(
            l.role,
            hint: _role == Role.client ? l.roleClientHint : l.roleManagerHint,
            child: Segmented<Role>(items: {Role.client: l.roleClient, Role.manager: l.roleManager}, value: _role, onChanged: (r) => setState(() => _role = r)),
          ),
          const SizedBox(height: 14),
        ],
        Field(
          l.fullName,
          child: TextField(controller: _name, textCapitalization: TextCapitalization.words),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Field(
                l.login,
                child: TextField(controller: _login, autocorrect: false, inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._-]'))]),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Field(
                l.phone,
                child: TextField(controller: _phone, keyboardType: TextInputType.phone),
              ),
            ),
          ],
        ),
        if (u == null) ...[
          const SizedBox(height: 14),
          Field(
            l.tempPassword,
            hint: l.tempPasswordHint,
            child: TextField(
              controller: _password,
              decoration: InputDecoration(
                suffixIcon: IconButton(
                  tooltip: l.generate,
                  icon: const Icon(LucideIcons.refreshCw, size: 18),
                  onPressed: () => setState(() => _password.text = generatePassword()),
                ),
              ),
            ),
          ),
        ],
        if (_role == Role.client) ...[
          const SizedBox(height: 14),
          Caption(l.projects),
          const SizedBox(height: 8),
          Group(
            children: [
              for (final p in projects)
                RowTile(
                  title: p.name,
                  trailing: AppSwitch(value: _projects.contains(p.id), onChanged: (v) => setState(() => v ? _projects.add(p.id) : _projects.remove(p.id))),
                  onTap: () => setState(() => _projects.contains(p.id) ? _projects.remove(p.id) : _projects.add(p.id)),
                ),
            ],
          ),
        ],
        if (u != null) ...[
          const SizedBox(height: 14),
          Text(u!.lastLoginAt == null ? l.neverSignedIn : l.lastLogin(context.dateTime(u!.lastLoginAt)), style: sub),
          const SizedBox(height: 8),
          Group(
            children: [
              if (u!.phone != null)
                SheetAction(icon: LucideIcons.phone, title: l.call, onTap: () => launchUrl(Uri.parse('tel:${u!.phone!.replaceAll(' ', '')}'))),
              if (!self) SheetAction(icon: LucideIcons.keyRound, title: l.resetPassword, onTap: _resetPassword),
              if (!self)
                SheetAction(
                  icon: u!.isActive ? LucideIcons.userX : LucideIcons.userCheck,
                  title: u!.isActive ? l.deactivate : l.activate,
                  danger: u!.isActive,
                  onTap: _toggleActive,
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        AppButton(l.save, primary: true, loading: _busy, onPressed: _save),
      ],
    );
  }
}

/// Shows the login and temporary password to hand over, with copy.
void _showCredentials(BuildContext context, String login, String password) {
  final l = context.l;
  final text = '${l.login}: $login\n${l.password}: $password';
  showAdaptiveDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(l.tempPassword),
      content: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SelectableText(text, style: const TextStyle(fontSize: 16, height: 1.5)),
      ),
      actions: [
        adaptiveAction(ctx, l.close, () => Navigator.pop(ctx)),
        adaptiveAction(ctx, l.copy, () {
          Clipboard.setData(ClipboardData(text: text));
          Navigator.pop(ctx);
        }),
      ],
    ),
  );
}
