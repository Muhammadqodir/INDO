import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../../ui/page.dart';
import '../../ui/widgets.dart';
import '../auth/change_password_page.dart';

const _languages = {'uz': 'O‘zbekcha', 'ru': 'Русский', 'en': 'English'};

/// Language picker chip (login screen).
class LanguageChip extends ConsumerWidget {
  const LanguageChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    return AppChip(lang.toUpperCase(), icon: LucideIcons.globe, onTap: () => pickLanguage(context, ref));
  }
}

Future<void> pickLanguage(BuildContext context, WidgetRef ref) async {
  final current = ref.read(languageProvider);
  final code = await showAppSheet<String>(
    context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(ctx.l.language, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Group(
          children: [
            for (final e in _languages.entries)
              RowTile(title: e.value, trailing: e.key == current ? const Icon(LucideIcons.check, size: 20) : null, onTap: () => Navigator.pop(ctx, e.key)),
          ],
        ),
      ],
    ),
  );
  if (code != null) ref.read(languageProvider.notifier).set(code);
}

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final user = ref.watch(authProvider).user;
    final lang = ref.watch(languageProvider);
    if (user == null) return const SizedBox();
    return AppPage(
      title: l.tabProfile,
      back: user.isManager ? null : l.tabHome,
      children: [
        AppCard(
          child: Row(
            children: [
              Avatar(user.initials, size: 56, dark: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
                    Text(l.loginLabel(user.isManager ? l.roleManager : l.roleClient, user.login), style: sub),
                    if (user.phone != null) Text(user.phone!, style: sub),
                  ],
                ),
              ),
            ],
          ),
        ),
        Caption(l.account),
        Group(
          children: [
            RowTile(
              leading: const IconBox(LucideIcons.lock),
              title: l.changePassword,
              chevron: true,
              onTap: () => Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => const ChangePasswordPage())),
            ),
            if (!user.isManager && user.projects.isNotEmpty)
              RowTile(leading: const IconBox(LucideIcons.house), title: l.projects, subtitle: user.projects.map((p) => p.name).join(', ')),
          ],
        ),
        Caption(l.appSection),
        Group(
          children: [
            RowTile(
              leading: const IconBox(LucideIcons.globe),
              title: l.language,
              trailing: Text(_languages[lang] ?? lang, style: sub.copyWith(fontSize: 15)),
              chevron: true,
              onTap: () => pickLanguage(context, ref),
            ),
            if (AppConfig.supportUrl.isNotEmpty)
              RowTile(
                leading: const IconBox(LucideIcons.messageCircle),
                title: l.help,
                subtitle: l.helpHint,
                chevron: true,
                onTap: () => launchUrl(Uri.parse(AppConfig.supportUrl), mode: LaunchMode.externalApplication),
              ),
          ],
        ),
        Group(
          children: [
            RowTile(
              leading: const IconBox(LucideIcons.logOut, color: C.red),
              title: Text(
                l.logout,
                style: const TextStyle(color: C.red, fontWeight: FontWeight.w500, fontSize: 16),
              ),
              onTap: () async {
                if (await confirmDialog(context, title: l.logout, action: l.logout)) {
                  await ref.read(authProvider.notifier).signOut();
                }
              },
            ),
          ],
        ),
        Center(child: Text(l.appVersion(AppConfig.version), style: sub)),
      ],
    );
  }
}
