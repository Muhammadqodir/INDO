import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/breakpoints.dart';
import '../../../core/ui/motion.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/widgets/app_alert.dart';
import '../../../core/ui/widgets/app_avatar.dart';
import '../../../core/ui/widgets/app_badge.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_card.dart';
import '../../../core/ui/widgets/app_text_field.dart';
import '../../../core/ui/widgets/empty_state.dart';
import '../../auth/domain/app_user.dart';
import '../../users/presentation/user_form_sheet.dart';
import '../application/projects_controller.dart';
import '../domain/project.dart';

/// Admin: pick which foremen work on [project], or create a new one.
/// Resolves to true when the assignment was saved.
Future<bool> showForemenSheet(BuildContext context, Project project) async {
  final saved = await showAppSheet<bool>(
    context,

    builder: (_) => ForemenSheet(project: project),
  );
  return saved ?? false;
}

class ForemenSheet extends ConsumerStatefulWidget {
  const ForemenSheet({super.key, required this.project});

  final Project project;

  @override
  ConsumerState<ForemenSheet> createState() => _ForemenSheetState();
}

class _ForemenSheetState extends ConsumerState<ForemenSheet> {
  late final Set<int> _selected = {
    for (final f in widget.project.foremen) f.id,
  };
  String _search = '';
  bool _saving = false;
  String? _error;

  Future<void> _createForeman() async {
    final result = await showUserForm(
      context,
      role: UserRole.foreman,
      lockRole: true,
    );
    final user = result?.user;
    if (user == null || !mounted) return;
    ref.invalidate(foremenProvider);
    setState(() => _selected.add(user.id));
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(projectActionsProvider)
          .setForemen(widget.project.id, _selected.toList()..sort());
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = context.l10n.errorText(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  bool _matches(AppUser u) {
    final q = _search.toLowerCase();
    return q.isEmpty ||
        u.name.toLowerCase().contains(q) ||
        u.login.contains(q) ||
        (u.phone ?? '').contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final foremen = ref.watch(foremenProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.assignForemen, style: context.text.titleLarge),
                  const SizedBox(height: 4),
                  Text(l10n.assignForemenHint, style: context.text.bodySmall),
                  const SizedBox(height: 16),
                  if (_error != null) ...[
                    AppAlert(_error!),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          hint: l10n.searchHint,
                          prefixIcon: LucideIcons.search,
                          onChanged: (v) => setState(() => _search = v.trim()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        label: l10n.newForeman,
                        icon: LucideIcons.userPlus,
                        variant: AppButtonVariant.outline,
                        onPressed: _createForeman,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            Flexible(
              child: switch (foremen) {
                AsyncValue(value: final list?) when list.isEmpty => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: EmptyState(
                    icon: LucideIcons.hardHat,
                    title: l10n.noForemenYet,
                    body: l10n.noForemenYetBody,
                  ),
                ),
                AsyncValue(value: final list?) => _ForemanList(
                  foremen: list.where(_matches).toList(),
                  selected: _selected,
                  onToggle: (id) {
                    Haptics.selection();
                    setState(
                      () => _selected.contains(id)
                          ? _selected.remove(id)
                          : _selected.add(id),
                    );
                  },
                ),
                AsyncValue(:final error?) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AppAlert(l10n.errorText(error)),
                ),
                _ => const LoadingBlock(padding: 24),
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: AppButton(
                label: l10n.saveSelected(_selected.length),
                onPressed: foremen.hasValue ? _save : null,
                loading: _saving,
                size: AppButtonSize.lg,
                expand: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ForemanList extends StatelessWidget {
  const _ForemanList({
    required this.foremen,
    required this.selected,
    required this.onToggle,
  });

  final List<AppUser> foremen;
  final Set<int> selected;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (i, user) in foremen.indexed) ...[
              if (i > 0) const Divider(indent: 64),
              InkWell(
                onTap: () => onToggle(user.id),
                highlightColor: c.muted,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Row(
                    children: [
                      AppAvatar(name: user.name, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              [user.login, ?user.phone].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (!user.isActive) ...[
                        AppBadge(
                          l10n.inactiveBadge,
                          variant: AppBadgeVariant.destructive,
                        ),
                        const SizedBox(width: 8),
                      ],
                      _Check(checked: selected.contains(user.id)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// shadcn Checkbox: 1px rounded square, filled when checked.
class _Check extends StatelessWidget {
  const _Check({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      checked: checked,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: checked ? c.primary : c.card,
          borderRadius: BorderRadius.circular(AppRadius.sm - 1),
          border: Border.all(color: checked ? c.primary : c.input),
        ),
        child: AnimatedScale(
          scale: checked ? 1 : 0,
          duration: Motion.fast,
          curve: Motion.spring,
          child: Icon(LucideIcons.check, size: 14, color: c.primaryForeground),
        ),
      ),
    );
  }
}
