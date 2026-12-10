import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/models.dart';
import '../../core/session.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';

/// Own password change. [forced] after signing in with a temporary password.
class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key, this.forced = false});
  final bool forced;

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    final l = context.l;
    if (_new.text.length < 8) return setState(() => _error = l.passwordTooShort);
    if (_new.text != _repeat.text) return setState(() => _error = l.passwordsDontMatch);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final json = await ref.read(apiProvider).put('/auth/password', {
        'current_password': _current.text,
        'password': _new.text,
        'password_confirmation': _repeat.text,
      });
      ref.read(authProvider.notifier).updateUser(User(asMap(json)));
      if (mounted) {
        toast(context, l.passwordChanged);
        if (!widget.forced) Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AppPage(
      title: widget.forced ? l.mustChangeTitle : l.changePassword,
      largeTitle: widget.forced,
      leading: widget.forced ? NavIcon(LucideIcons.logOut, tooltip: l.logout, onTap: () => ref.read(authProvider.notifier).signOut()) : null,
      children: [
        if (widget.forced) Text(l.mustChangeText, style: const TextStyle(color: C.muted, fontSize: 16)),
        Field(
          l.currentPassword,
          child: TextField(controller: _current, obscureText: true, autofillHints: const [AutofillHints.password]),
        ),
        Field(
          l.newPassword,
          hint: l.passwordTooShort,
          child: TextField(controller: _new, obscureText: true, autofillHints: const [AutofillHints.newPassword]),
        ),
        Field(
          l.repeatPassword,
          child: TextField(controller: _repeat, obscureText: true, onSubmitted: (_) => _save()),
        ),
        if (_error != null) Text(_error!, style: const TextStyle(color: C.red)),
        AppButton(l.save, primary: true, loading: _busy, onPressed: _save),
      ],
    );
  }
}
