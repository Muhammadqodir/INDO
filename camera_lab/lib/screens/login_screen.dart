import 'package:flutter/material.dart';

import '../lab_controller.dart';
import '../main.dart';

/// INDO admin sign-in (same accounts as the INDO app).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.lab});
  final LabController lab;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final login = _login.text.trim();
    if (login.isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter your login and password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.lab.signIn(login, _password.text);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Constrained(
          maxWidth: 420,
          child: AutofillGroup(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
              children: [
                const Icon(Icons.videocam_outlined, size: 40),
                const SizedBox(height: 16),
                Text('Camera Lab', style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  'Sign in with your INDO administrator account.',
                  style: text.bodyMedium?.copyWith(color: Palette.mutedText),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _login,
                  decoration: const InputDecoration(labelText: 'Login'),
                  autocorrect: false,
                  enabled: !_busy,
                  autofillHints: const [AutofillHints.username],
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  enabled: !_busy,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _submit(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: text.bodyMedium?.copyWith(color: Palette.danger)),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Sign in'),
                ),
                const SizedBox(height: 24),
                Text(
                  apiBaseUrl.replaceFirst(RegExp('^https?://'), ''),
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: Palette.mutedText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
