import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Durations and curves shared by every animation, so motion feels like one
/// system: quick for feedback, a little longer for things entering the screen.
abstract final class Motion {
  /// Press feedback, toggles, colour changes.
  static const fast = Duration(milliseconds: 150);

  /// Most transitions: content swaps, sheets of small content.
  static const medium = Duration(milliseconds: 250);

  /// Things entering the screen (list items, toasts).
  static const slow = Duration(milliseconds: 380);

  static const curve = Curves.easeOutCubic;

  /// Decelerates with a slight overshoot — reads as a soft spring.
  static const spring = Cubic(0.34, 1.36, 0.64, 1);

  /// "Reduce motion" (iOS) / "Remove animations" (Android) is on.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Native iOS / macOS app (not the web build running in Safari).
bool get isApplePlatform =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);

/// Phone or tablet app, where haptics and touch conventions apply.
bool get isMobileApp =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android);

/// Haptics for meaningful moments only (selection changes, results) —
/// never on every tap. No-ops on web and desktop.
abstract final class Haptics {
  static void selection() {
    if (isMobileApp) HapticFeedback.selectionClick();
  }

  static void light() {
    if (isMobileApp) HapticFeedback.lightImpact();
  }

  static void medium() {
    if (isMobileApp) HapticFeedback.mediumImpact();
  }

  static void success() {
    if (isMobileApp) HapticFeedback.successNotification();
  }

  static void warning() {
    if (isMobileApp) HapticFeedback.warningNotification();
  }

  static void error() {
    if (isMobileApp) HapticFeedback.errorNotification();
  }
}

/// Fades and lifts its child into place once, after [delay]. Used for list
/// items and sections appearing after a load. Skipped with reduce motion.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 14,
    this.enabled = true,
  });

  final Widget child;
  final Duration delay;
  final double offset;
  final bool enabled;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    final total = widget.delay + Motion.slow;
    _controller = AnimationController(vsync: this, duration: total);
    final start = widget.delay.inMicroseconds / total.inMicroseconds;
    _t = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: Motion.curve),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (!widget.enabled || Motion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _t.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _t.value) * widget.offset),
          child: child,
        ),
      ),
    );
  }
}

/// Activity indicator in the platform's style: the iOS spinner on Apple
/// devices, a thin Material ring elsewhere.
class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, this.size = 20, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (isApplePlatform) {
      return CupertinoActivityIndicator(radius: size / 2.2, color: color);
    }
    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );
  }
}

/// Centered spinner with breathing room, for sections that are loading.
class LoadingBlock extends StatelessWidget {
  const LoadingBlock({super.key, this.padding = 32});

  final double padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(padding),
      child: const Center(child: AppSpinner()),
    );
  }
}

/// Shakes its child sideways each time [trigger] changes — the iOS "wrong
/// password" gesture. Use it for rejected input, not for general errors.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && !Motion.reduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        // Three swings that die out.
        final dx = 10 * (1 - t) * math.sin(t * math.pi * 6);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}
