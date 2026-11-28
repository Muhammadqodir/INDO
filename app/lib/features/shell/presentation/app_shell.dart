import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/breakpoints.dart';
import '../../../core/ui/widgets/app_avatar.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_logo.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/presentation/role_label.dart';
import '../../more/presentation/account_panel.dart';

class _Tab {
  const _Tab(this.branch, this.icon, this.label);

  final int branch;
  final IconData icon;
  final String Function(AppLocalizations) label;
}

/// Phones: top bar with the logo, page body, bottom tab bar.
/// iPad / desktop: side rail (medium) or sidebar (expanded) with the account
/// at the bottom. Tabs depend on role: only admins see People.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell, this.detail = false});

  final StatefulNavigationShell shell;

  /// A detail page (project, file) is open: it has its own app bar, so the
  /// phone top bar is hidden.
  final bool detail;

  static final _tabs = [
    _Tab(0, LucideIcons.layers, (l) => l.tabProjects),
    _Tab(1, LucideIcons.users, (l) => l.tabPeople),
    _Tab(2, LucideIcons.ellipsis, (l) => l.tabMore),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(
      authControllerProvider.select((s) => s.value?.isAdmin ?? false),
    );
    final tabs = [
      for (final t in _tabs)
        if (t.branch != 1 || isAdmin) t,
    ];

    void select(int branch) =>
        shell.goBranch(branch, initialLocation: branch == shell.currentIndex);

    final size = context.windowSize;
    if (size != WindowSize.compact) {
      return Scaffold(
        body: Row(
          children: [
            _SideNav(
              tabs: [
                for (final t in tabs)
                  if (t.branch != _moreBranch) t,
              ],
              currentBranch: shell.currentIndex,
              onSelect: select,
              extended: size == WindowSize.expanded,
              accountBranch: _moreBranch,
            ),
            const VerticalDivider(width: 1),
            Expanded(child: SafeArea(left: false, child: shell)),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        top: !detail,
        child: Column(
          children: [
            if (!detail) const _TopBar(),
            Expanded(child: shell),
          ],
        ),
      ),
      bottomNavigationBar: _BottomNav(
        tabs: tabs,
        currentBranch: shell.currentIndex,
        onSelect: select,
      ),
    );
  }

  static const _moreBranch = 2;
}

/// Tablet / desktop navigation. [extended]: 248px sidebar with labels;
/// otherwise an 88px rail with labels under the icons.
class _SideNav extends ConsumerWidget {
  const _SideNav({
    required this.tabs,
    required this.currentBranch,
    required this.onSelect,
    required this.extended,
    required this.accountBranch,
  });

  final List<_Tab> tabs;
  final int currentBranch;
  final ValueChanged<int> onSelect;
  final bool extended;
  final int accountBranch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).value;

    return Container(
      width: extended ? 248 : 88,
      color: c.card,
      child: SafeArea(
        right: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: extended ? 12 : 8,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: extended
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(extended ? 12 : 0, 8, 0, 28),
                child: extended
                    ? const Align(
                        alignment: Alignment.centerLeft,
                        child: AppLogo(height: 20),
                      )
                    : SvgPicture.asset(
                        'assets/brand/mark.svg',
                        height: 28,
                        semanticsLabel: 'INDO',
                      ),
              ),
              for (final tab in tabs) ...[
                _SideNavItem(
                  icon: tab.icon,
                  label: tab.label(l10n),
                  selected: tab.branch == currentBranch,
                  extended: extended,
                  onTap: () => onSelect(tab.branch),
                ),
                const SizedBox(height: 4),
              ],
              const Spacer(),
              if (user != null)
                _AccountTile(
                  name: user.name,
                  role: user.role.label(l10n),
                  selected: currentBranch == accountBranch,
                  extended: extended,
                  onTap: () => onSelect(accountBranch),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.primary : c.mutedForeground;
    final style = context.text.labelLarge?.copyWith(
      color: selected ? c.foreground : c.mutedForeground,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
    );

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected && extended ? c.muted : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: extended
              ? SizedBox(
                  height: 40,
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      Icon(icon, size: 18, color: fg),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                    ],
                  ),
                )
              : SizedBox(
                  width: 72,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 52,
                          height: 30,
                          decoration: BoxDecoration(
                            color: selected ? c.muted : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Icon(icon, size: 20, color: fg),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style?.copyWith(fontSize: 11),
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

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.name,
    required this.role,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final String name;
  final String role;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Tooltip(
      message: extended ? '' : '$name · $role',
      child: Material(
        color: selected ? c.muted : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisSize: extended ? MainAxisSize.max : MainAxisSize.min,
              children: [
                AppAvatar(name: name, size: 34),
                if (extended) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelLarge,
                        ),
                        Text(role, style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronsUpDown,
                    size: 16,
                    color: c.mutedForeground,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const AppLogo(height: 18),
          Positioned(
            right: 8,
            child: AppIconButton(
              icon: LucideIcons.ellipsis,
              tooltip: context.l10n.menu,
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                useSafeArea: true,
                useRootNavigator: true,
                builder: (_) => const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: AccountPanel(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.tabs,
    required this.currentBranch,
    required this.onSelect,
  });

  final List<_Tab> tabs;
  final int currentBranch;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (final tab in tabs)
                Expanded(
                  child: _NavItem(
                    icon: tab.icon,
                    label: tab.label(l10n),
                    selected: tab.branch == currentBranch,
                    onTap: () => onSelect(tab.branch),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.primary : c.mutedForeground;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        highlightColor: Colors.transparent,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: selected ? 24 : 0,
              height: 2,
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
