import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_colors.dart';

/// A titled group of rows with hairlines between them — no box around it.
/// Lists read as part of the page (as in native apps), not as cards.
class ListSection extends StatelessWidget {
  const ListSection({
    super.key,
    required this.children,
    this.title,
    this.count,
    this.action,
    this.dividerIndent = 0,
  });

  final List<Widget> children;
  final String? title;

  /// Small figure next to the title ("12").
  final String? count;
  final Widget? action;

  /// Where hairlines start, so they line up with the row text.
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          SectionHeading(title: title!, count: count, action: action),
        for (final (i, child) in children.indexed) ...[
          if (i > 0)
            Divider(
              height: 1,
              thickness: 0.5,
              indent: dividerIndent,
              color: c.border,
            ),
          child,
        ],
      ],
    );
  }
}

/// Section title in the display face with an optional count and action.
class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.count,
    this.action,
    this.padding = const EdgeInsets.only(bottom: 6),
  });

  final String title;
  final String? count;
  final Widget? action;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: padding,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.headlineSmall,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 8),
              Text(
                count!,
                style: context.text.headlineSmall?.copyWith(
                  color: c.mutedForeground,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const Spacer(),
            ?action,
          ],
        ),
      ),
    );
  }
}

/// Smaller heading inside a section (a file category, a role).
class SubHeading extends StatelessWidget {
  const SubHeading(this.text, {super.key, this.count});

  final String text;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
      child: Row(
        children: [
          Text(
            text,
            style: context.text.labelLarge?.copyWith(color: c.mutedForeground),
          ),
          if (count != null) ...[
            const SizedBox(width: 6),
            Text(
              '$count',
              style: context.text.labelLarge?.copyWith(color: c.input),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tappable row: leading visual, title, subtitle, trailing, chevron.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.leading,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.chevron = true,
    this.titleColor,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
  });

  final String title;
  final Widget? leading;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool chevron;
  final Color? titleColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final row = Padding(
      padding: padding,
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 14)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          if (chevron && onTap != null) ...[
            const SizedBox(width: 6),
            Icon(LucideIcons.chevronRight, size: 18, color: c.input),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return PressableRow(onTap: onTap!, child: row);
  }
}

/// Row press feedback that bleeds a little past the content edges, so a
/// hairline list keeps its alignment while the highlight still reads.
class PressableRow extends StatelessWidget {
  const PressableRow({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        highlightColor: c.muted,
        hoverColor: c.muted.withValues(alpha: 0.6),
        splashFactory: NoSplash.splashFactory,
        child: child,
      ),
    );
  }
}
