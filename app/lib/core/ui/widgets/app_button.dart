import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../motion.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, destructive }

enum AppButtonSize { sm, md, lg }

/// shadcn-style button: flat, 1px border on outline. Presses shrink it
/// slightly (like native buttons) and loading crossfades to a spinner.
class AppButton extends StatefulWidget {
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
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  final _states = WidgetStatesController();
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _states.addListener(() {
      final pressed = _states.value.contains(WidgetState.pressed);
      if (pressed != _pressed) setState(() => _pressed = pressed);
    });
  }

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppButton(
      :label,
      :onPressed,
      :icon,
      :variant,
      :size,
      :loading,
      :expand,
    ) = widget;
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
        AnimatedSize(
          duration: Motion.fast,
          curve: Motion.curve,
          child: AnimatedSwitcher(
            duration: Motion.fast,
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: ScaleTransition(scale: a, child: child),
            ),
            child: loading
                ? Padding(
                    key: const ValueKey('spinner'),
                    padding: const EdgeInsets.only(right: 8),
                    child: AppSpinner(size: iconSize - 2, color: fg),
                  )
                : icon != null
                ? Padding(
                    key: ValueKey(icon),
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(icon, size: iconSize),
                  )
                : const SizedBox.shrink(),
          ),
        ),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );

    return AnimatedScale(
      scale: _pressed && enabled && !loading ? 0.97 : 1,
      duration: _pressed ? const Duration(milliseconds: 90) : Motion.medium,
      curve: _pressed ? Curves.easeOut : Motion.spring,
      child: AnimatedOpacity(
        opacity: enabled || loading ? 1 : 0.5,
        duration: Motion.fast,
        child: TextButton(
          statesController: _states,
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
              (s) =>
                  s.contains(WidgetState.pressed) && !loading ? pressedBg : bg,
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
