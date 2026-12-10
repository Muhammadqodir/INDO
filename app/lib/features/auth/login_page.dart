import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/widgets.dart';
import '../profile/profile_page.dart';
import 'splash_page.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_login.text.trim().isEmpty || _password.text.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).signIn(_login.text.trim(), _password.text);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, pad.top + 8, 24, pad.bottom + 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight - pad.top - pad.bottom - 32),
                child: IntrinsicHeight(
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(alignment: Alignment.centerRight, child: LanguageChip()),
                        const SizedBox(height: 24),
                        const Align(alignment: Alignment.centerLeft, child: LogoMark()),
                        const SizedBox(height: 16),
                        Text(l.welcomeTitle, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.6)),
                        const SizedBox(height: 8),
                        Text(l.welcomeText, style: const TextStyle(fontSize: 16, color: C.muted)),
                        const SizedBox(height: 24),
                        Field(
                          l.login,
                          child: TextField(
                            controller: _login,
                            autofillHints: const [AutofillHints.username],
                            autocorrect: false,
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.visiblePassword,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Field(
                          l.password,
                          child: TextField(
                            controller: _password,
                            obscureText: _obscure,
                            autofillHints: const [AutofillHints.password],
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              suffixIcon: IconButton(
                                tooltip: l.showPassword,
                                icon: Icon(_obscure ? LucideIcons.eye : LucideIcons.eyeOff, size: 20, color: C.muted),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: NavTextButton(
                            l.forgotPassword,
                            color: C.blue,
                            onTap: () => showAdaptiveDialog<void>(
                              context: context,
                              builder: (ctx) => AlertDialog.adaptive(
                                title: Text(l.forgotPassword),
                                content: Text(l.forgotPasswordHint),
                                actions: [adaptiveAction(ctx, l.close, () => Navigator.pop(ctx))],
                              ),
                            ),
                          ),
                        ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(_error!, style: const TextStyle(color: C.red, fontSize: 14)),
                          ),
                        const Spacer(),
                        const SizedBox(height: 24),
                        ListenableBuilder(
                          listenable: Listenable.merge([_login, _password]),
                          builder: (context, _) => AppButton(
                            l.signIn,
                            primary: true,
                            loading: _busy,
                            onPressed: _login.text.trim().isEmpty || _password.text.isEmpty ? null : _submit,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(l.loginHint, textAlign: TextAlign.center, style: sub),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
