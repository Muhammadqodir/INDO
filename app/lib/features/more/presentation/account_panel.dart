import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/widgets/app_avatar.dart';
import '../../../core/ui/widgets/app_badge.dart';
import '../../../core/ui/widgets/list_section.dart';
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

    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            AppAvatar(name: user.name, size: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: context.text.headlineSmall),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '@${user.login}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyMedium?.copyWith(
                            color: c.mutedForeground,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppBadge(
                        user.role.label(l10n),
                        variant: AppBadgeVariant.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 36),
        SectionHeading(title: l10n.language),
        const SizedBox(height: 4),
        const LanguageSwitcher(),
        const SizedBox(height: 36),
        Divider(height: 1, thickness: 0.5, color: c.border),
        ListRow(
          leading: Icon(LucideIcons.logOut, size: 20, color: c.destructive),
          title: l10n.signOut,
          titleColor: c.destructive,
          chevron: false,
          padding: const EdgeInsets.symmetric(vertical: 16),
          onTap: () async {
            final ok = await showConfirmDialog(
              context,
              title: l10n.signOutTitle,
              body: l10n.signOutBody,
              confirmLabel: l10n.signOut,
              cancelLabel: l10n.cancel,
              destructive: true,
            );
            if (ok) await ref.read(authControllerProvider.notifier).logout();
          },
        ),
        Divider(height: 1, thickness: 0.5, color: c.border),
      ],
    );
  }
}
