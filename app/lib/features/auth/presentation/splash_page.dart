import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/motion.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_logo.dart';
import '../application/auth_controller.dart';

/// Shown while the saved session is restored, or when that failed offline.
class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final failed = auth.hasError && !auth.isLoading;
    final l10n = context.l10n;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Balances the spinner below so the logo sits exactly where
              // the native launch screen drew it — no jump on hand-off.
              const SizedBox(height: 54),
              const AppLogo(height: 28),
              const SizedBox(height: 32),
              if (failed) ...[
                Text(
                  l10n.errorText(auth.error!),
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    AppButton(
                      label: l10n.retry,
                      onPressed: ref
                          .read(authControllerProvider.notifier)
                          .retry,
                    ),
                    AppButton(
                      label: l10n.signOut,
                      variant: AppButtonVariant.ghost,
                      onPressed: ref
                          .read(authControllerProvider.notifier)
                          .logout,
                    ),
                  ],
                ),
              ] else
                const AppSpinner(size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
