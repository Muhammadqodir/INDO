import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// iOS-style press feedback, used instead of Material ink ripples: while held the child
/// shrinks a little ([scale]), gets a light [tint] (clipped to [radius]) and/or dims to
/// [pressedOpacity], then springs back. A quick tap still shows the press briefly.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
    this.tint = const Color(0x0C000000),
    this.pressedOpacity = 1,
    this.radius = 0,
    this.haptic = false,
    this.semanticButton = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final Color? tint;
  final double pressedOpacity;
  final double radius;
  final bool haptic;
  final bool semanticButton;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  static const _minHold = Duration(milliseconds: 110);
  bool _down = false;
  DateTime _downAt = DateTime(0);
  Timer? _release;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  void _press() {
    _release?.cancel();
    _downAt = DateTime.now();
    if (!_down) setState(() => _down = true);
  }

  void _unpress() {
    final left = _minHold - DateTime.now().difference(_downAt);
    _release?.cancel();
    if (left <= Duration.zero) {
      if (mounted && _down) setState(() => _down = false);
    } else {
      _release = Timer(left, () {
        if (mounted && _down) setState(() => _down = false);
      });
    }
  }

  @override
  void dispose() {
    _release?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final down = _down && _enabled;
    final noMotion = MediaQuery.disableAnimationsOf(context);
    final dur = noMotion ? Duration.zero : Duration(milliseconds: down ? 90 : 240);
    Widget child = widget.child;
    final tint = widget.tint;
    if (tint != null) {
      child = AnimatedContainer(
        duration: dur,
        curve: Curves.easeOut,
        foregroundDecoration: BoxDecoration(
          color: down ? tint : tint.withValues(alpha: 0),
          borderRadius: widget.radius > 0 ? BorderRadius.circular(widget.radius) : null,
        ),
        child: child,
      );
    }
    if (widget.pressedOpacity < 1) {
      child = AnimatedOpacity(opacity: down ? widget.pressedOpacity : 1, duration: dur, curve: Curves.easeOut, child: child);
    }
    if (widget.scale != 1) {
      child = AnimatedScale(scale: down ? widget.scale : 1, duration: dur, curve: down ? Curves.easeOut : Curves.easeOutBack, child: child);
    }
    if (!_enabled) return child;
    child = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _press(),
      onTapUp: (_) => _unpress(),
      onTapCancel: _unpress,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.selectionClick();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              HapticFeedback.mediumImpact();
              _unpress();
              widget.onLongPress!();
            },
      child: MouseRegion(cursor: SystemMouseCursors.click, child: child),
    );
    return widget.semanticButton ? Semantics(button: true, child: child) : child;
  }
}
