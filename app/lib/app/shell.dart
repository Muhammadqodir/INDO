import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/data.dart';
import '../core/format.dart';
import '../core/session.dart';
import '../features/client/project_picker.dart';
import '../features/manager/quick_add.dart';
import '../ui/widgets.dart';

class TabSpec {
  const TabSpec(this.icon, this.label, {this.branch, this.action = false});
  final IconData icon;
  final String label;
  final int? branch;

  /// The manager's central "+" (opens the quick-add sheet).
  final bool action;
}

/// Tabs on phones, a sidebar on wide screens.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell, required this.manager});
  final StatefulNavigationShell shell;
  final bool manager;

  List<TabSpec> _tabs(BuildContext context) {
    final l = context.l;
    return manager
        ? [
            TabSpec(LucideIcons.building2, l.tabProjects, branch: 0),
            TabSpec(LucideIcons.video, l.tabCameras, branch: 1),
            TabSpec(LucideIcons.plus, l.add, action: true),
            TabSpec(LucideIcons.users, l.tabPeople, branch: 2),
            TabSpec(LucideIcons.user, l.tabProfile, branch: 3),
          ]
        : [
            TabSpec(LucideIcons.house, l.tabHome, branch: 0),
            TabSpec(LucideIcons.folder, l.tabFiles, branch: 1),
            TabSpec(LucideIcons.wallet, l.tabFinance, branch: 2),
            TabSpec(LucideIcons.chartNoAxesGantt, l.tabStages, branch: 3),
            TabSpec(LucideIcons.video, l.tabCamera, branch: 4),
          ];
  }

  void _select(BuildContext context, TabSpec t) {
    HapticFeedback.selectionClick();
    if (t.action) {
      showQuickAdd(context);
      return;
    }
    // Tapping the current tab goes back to its root, like native apps.
    shell.goBranch(t.branch!, initialLocation: t.branch == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabs = _tabs(context);
    if (context.isWide) {
      return Scaffold(
        backgroundColor: C.bg,
        body: Row(
          children: [
            _Sidebar(tabs: tabs, current: shell.currentIndex, manager: manager, onSelect: (t) => _select(context, t)),
            Expanded(child: shell),
          ],
        ),
      );
    }
    return Scaffold(
      backgroundColor: C.bg,
      extendBody: true,
      body: shell,
      bottomNavigationBar: _TabBar(tabs: tabs, current: shell.currentIndex, onSelect: (t) => _select(context, t)),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.tabs, required this.current, required this.onSelect});
  final List<TabSpec> tabs;
  final int current;
  final ValueChanged<TabSpec> onSelect;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.fromLTRB(4, 4, 4, bottom == 0 ? 8 : bottom),
          decoration: const BoxDecoration(
            color: Color(0xF5FFFFFF),
            border: Border(top: BorderSide(color: C.border)),
          ),
          child: Row(
            children: [
              for (final t in tabs)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: t.branch == current,
                    label: t.label,
                    child: Pressable(
                      onTap: () => onSelect(t),
                      scale: 0.9,
                      tint: null,
                      semanticButton: false,
                      child: SizedBox(
                        height: 50,
                        child: t.action
                            ? Center(
                                child: Container(
                                  width: 52,
                                  height: 40,
                                  decoration: BoxDecoration(color: C.primary, borderRadius: BorderRadius.circular(14)),
                                  child: const Icon(LucideIcons.plus, color: Colors.white, size: 24),
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(t.icon, size: 24, color: t.branch == current ? C.text : C.muted),
                                  const SizedBox(height: 3),
                                  Text(
                                    t.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: t.branch == current ? FontWeight.w600 : FontWeight.w500,
                                      color: t.branch == current ? C.text : C.muted,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.tabs, required this.current, required this.manager, required this.onSelect});
  final List<TabSpec> tabs;
  final int current;
  final bool manager;
  final ValueChanged<TabSpec> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      width: 256,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: C.border)),
      ),
      padding: EdgeInsets.fromLTRB(12, top + 16, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: C.primary, borderRadius: BorderRadius.circular(9)),
                  child: const Icon(LucideIcons.house, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Text('INDO', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, letterSpacing: -0.3)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (!manager) ...[const ProjectPickerCard(), const SizedBox(height: 12)],
          if (manager) ...[
            AppButton(context.l.add, icon: LucideIcons.plus, primary: true, height: 40, onPressed: () => showQuickAdd(context)),
            const SizedBox(height: 12),
          ],
          for (final t in tabs.where((t) => !t.action)) _SideItem(icon: t.icon, label: t.label, selected: t.branch == current, onTap: () => onSelect(t)),
          const Spacer(),
          if (!manager)
            _SideItem(
              icon: LucideIcons.bell,
              label: context.l.notifications,
              selected: false,
              badge: (ref.watch(notificationsProvider).value?.unread ?? 0) > 0,
              onTap: () => context.go('/c/home/notifications'),
            ),
          if (user != null)
            Pressable(
              radius: 10,
              scale: 0.98,
              onTap: () => manager ? onSelect(tabs.last) : context.go('/c/home/profile'),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Avatar(user.initials, size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          Text(user.isManager ? context.l.roleManager : context.l.roleClient, style: sub),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem({required this.icon, required this.label, required this.selected, required this.onTap, this.badge = false});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: Pressable(
      onTap: onTap,
      radius: 10,
      scale: 0.98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(color: selected ? C.subtle : Colors.transparent, borderRadius: BorderRadius.circular(10)),
        child: SizedBox(
          height: 40,
          child: Row(
            children: [
              const SizedBox(width: 10),
              Icon(icon, size: 18, color: selected ? C.text : C.zinc600),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 14, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? C.text : C.zinc600),
                ),
              ),
              if (badge)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: const BoxDecoration(color: C.red, shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
