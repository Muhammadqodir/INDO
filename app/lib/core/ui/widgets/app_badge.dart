import 'package:flutter/material.dart';

import '../app_colors.dart';

enum AppBadgeVariant { neutral, primary, outline, warning, destructive }

class AppBadge extends StatelessWidget {
  const AppBadge(
    this.label, {
    super.key,
    this.variant = AppBadgeVariant.neutral,
  });

  final String label;
  final AppBadgeVariant variant;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, border) = switch (variant) {
      AppBadgeVariant.neutral => (c.muted, c.foreground, c.muted),
      AppBadgeVariant.primary => (c.primarySoft, c.primary, c.primarySoft),
      AppBadgeVariant.outline => (
        Colors.transparent,
        c.mutedForeground,
        c.border,
      ),
      AppBadgeVariant.warning => (c.warningSoft, c.warning, c.warningSoft),
      AppBadgeVariant.destructive => (
        c.destructiveSoft,
        c.destructive,
        c.destructiveSoft,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: context.text.labelMedium?.copyWith(color: fg, height: 1.4),
      ),
    );
  }
}
