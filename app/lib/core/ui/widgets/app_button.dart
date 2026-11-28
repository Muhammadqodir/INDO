import 'package:flutter/material.dart';

import '../app_colors.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, destructive }

enum AppButtonSize { sm, md, lg }

/// shadcn-style button: flat, 1px border on outline, subtle press state.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.loading = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, borderColor) = switch (variant) {
      AppButtonVariant.primary => (c.primary, c.primaryForeground, c.primary),
      AppButtonVariant.secondary => (c.secondary, c.foreground, c.secondary),
      AppButtonVariant.outline => (c.card, c.foreground, c.input),
      AppButtonVariant.ghost => (
        Colors.transparent,
        c.foreground,
        Colors.transparent,
      ),
      AppButtonVariant.destructive => (
        c.destructive,
        Colors.white,
        c.destructive,
      ),
    };
    final (height, hPad, fontSize, iconSize) = switch (size) {
      AppButtonSize.sm => (36.0, 12.0, 13.0, 16.0),
      AppButtonSize.md => (44.0, 16.0, 14.0, 18.0),
      AppButtonSize.lg => (54.0, 20.0, 16.0, 20.0),
    };
    final enabled = onPressed != null;
    final pressedBg = bg == Colors.transparent
        ? c.muted
        : Color.lerp(
            bg,
            variant == AppButtonVariant.outline ? c.muted : Colors.black,
            0.08,
          )!;

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox.square(
            dimension: iconSize - 2,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        else if (icon != null)
          Icon(icon, size: iconSize),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );

    return Opacity(
      opacity: enabled || loading ? 1 : 0.5,
      child: TextButton(
        onPressed: loading ? () {} : onPressed,
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(
            Size(expand ? double.infinity : 0, height),
          ),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: hPad),
          ),
          foregroundColor: WidgetStatePropertyAll(fg),
          iconColor: WidgetStatePropertyAll(fg),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.pressed) && !loading ? pressedBg : bg,
          ),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                size == AppButtonSize.lg ? AppRadius.lg : AppRadius.md,
              ),
              side: BorderSide(color: borderColor),
            ),
          ),
          textStyle: WidgetStatePropertyAll(
            TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.1,
            ),
          ),
          mouseCursor: WidgetStatePropertyAll(
            enabled && !loading
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Square icon-only button (toolbar actions).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(
        foregroundColor: context.colors.foreground,
        minimumSize: const Size.square(40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }
}
