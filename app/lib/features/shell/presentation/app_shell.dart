import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_logo.dart';
import '../../auth/application/auth_controller.dart';
import '../../more/presentation/account_panel.dart';

class _Tab {
  const _Tab(this.branch, this.icon, this.label);

  final int branch;
  final IconData icon;
  final String Function(AppLocalizations) label;
}

/// Top bar with the logo, page body, bottom tab bar.
/// Tabs depend on role: only admins see People.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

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

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _TopBar(),
            Expanded(child: shell),
          ],
        ),
      ),
      bottomNavigationBar: _BottomNav(
        tabs: tabs,
        currentBranch: shell.currentIndex,
        onSelect: (branch) => shell.goBranch(
          branch,
          initialLocation: branch == shell.currentIndex,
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
