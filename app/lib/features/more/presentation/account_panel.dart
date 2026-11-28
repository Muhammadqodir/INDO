import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/widgets/app_avatar.dart';
import '../../../core/ui/widgets/app_badge.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_card.dart';
import '../../../core/ui/widgets/feedback.dart';
import '../../../core/ui/widgets/language_switcher.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/presentation/role_label.dart';

/// Profile, language and sign out. Used on the More tab and in the ••• menu.
class AccountPanel extends ConsumerWidget {
  const AccountPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;
    final l10n = context.l10n;
    if (user == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppCard(
          child: Row(
            children: [
              AppAvatar(name: user.name, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: context.text.titleMedium),
                    const SizedBox(height: 2),
                    Text('@${user.login}', style: context.text.bodySmall),
                  ],
                ),
              ),
              AppBadge(user.role.label(l10n), variant: AppBadgeVariant.primary),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _SectionLabel(l10n.language),
        const SizedBox(height: 8),
        const LanguageSwitcher(),
        const SizedBox(height: 24),
        AppButton(
          label: l10n.signOut,
          icon: LucideIcons.logOut,
          variant: AppButtonVariant.outline,
          expand: true,
          onPressed: () async {
            final ok = await showConfirmDialog(
              context,
              title: l10n.signOutTitle,
              body: l10n.signOutBody,
              confirmLabel: l10n.signOut,
              cancelLabel: l10n.cancel,
            );
            if (ok) await ref.read(authControllerProvider.notifier).logout();
          },
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.text.labelLarge?.copyWith(
        color: context.colors.mutedForeground,
      ),
    );
  }
}
