import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/motion.dart';
import '../../../core/ui/widgets/app_alert.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_logo.dart';
import '../../../core/ui/widgets/app_text_field.dart';
import '../../../core/ui/widgets/language_switcher.dart';
import '../../projects/domain/project.dart';
import '../../projects/presentation/project_widgets.dart';
import '../application/auth_controller.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  String? _error;
  int _shakes = 0;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(login: _login.text.trim(), password: _password.text);
      // The router redirects to the app on success.
    } on ApiException catch (e) {
      if (!mounted) return;
      Haptics.error();
      setState(() {
        _shakes++;
        _error = e is ValidationException
            ? (e.first('login') ?? e.first('password') ?? e.message)
            : context.l10n.errorText(e);
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  const _BlueprintToBuilt(),
                  const SizedBox(height: 28),
                  const FadeSlideIn(child: AppLogo(height: 30)),
                  const SizedBox(height: 48),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 80),
                    child: Shake(
                      trigger: _shakes,
                      child: Padding(
                        padding: EdgeInsets.zero,
                        child: Form(
                          key: _formKey,
                          child: AutofillGroup(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.loginTitle,
                                  style: context.text.headlineMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  l10n.loginSubtitle,
                                  style: context.text.bodyMedium?.copyWith(
                                    color: context.colors.mutedForeground,
                                  ),
                                ),
                                const SizedBox(height: 28),
                                AnimatedSize(
                                  duration: Motion.medium,
                                  curve: Motion.curve,
                                  alignment: Alignment.topCenter,
                                  child: _error == null
                                      ? const SizedBox(width: double.infinity)
                                      : Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 16,
                                          ),
                                          child: AppAlert(_error!),
                                        ),
                                ),
                                AppTextField(
                                  label: l10n.loginLabel,
                                  controller: _login,
                                  prefixIcon: LucideIcons.user,
                                  validator: required,
                                  textInputAction: TextInputAction.next,
                                  keyboardType: TextInputType.visiblePassword,
                                  autofillHints: const [AutofillHints.username],
                                ),
                                const SizedBox(height: 16),
                                AppTextField(
                                  label: l10n.passwordLabel,
                                  controller: _password,
                                  prefixIcon: LucideIcons.lock,
                                  obscure: true,
                                  showPasswordLabel: l10n.showPassword,
                                  hidePasswordLabel: l10n.hidePassword,
                                  validator: required,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: const [AutofillHints.password],
                                  onSubmitted: (_) => _submit(),
                                ),
                                const SizedBox(height: 28),
                                AppButton(
                                  label: l10n.signIn,
                                  onPressed: _submit,
                                  loading: _submitting,
                                  size: AppButtonSize.lg,
                                  expand: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  const FadeSlideIn(
                    delay: Duration(milliseconds: 160),
                    child: LanguageSwitcher(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The five stage marks filling one after another — the product in one
/// gesture: from blueprint to built. Plays once when the screen opens.
class _BlueprintToBuilt extends StatelessWidget {
  const _BlueprintToBuilt();

  @override
  Widget build(BuildContext context) {
    const stages = ProjectStatus.values;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: stages.length.toDouble()),
        duration: Motion.reduced(context)
            ? Duration.zero
            : const Duration(milliseconds: 1500),
        curve: Curves.easeInOutCubic,
        builder: (context, t, _) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final stage in stages) ...[
              if (stage.index > 0) const SizedBox(width: 10),
              Opacity(
                opacity: (0.25 + (t - stage.index).clamp(0.0, 1.0)).clamp(
                  0.0,
                  1.0,
                ),
                child: StageMark(
                  status: stage,
                  size: 20,
                  progress: (t - stage.index).clamp(0.0, 1.0),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
