import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_colors.dart';
import '../breakpoints.dart';
import '../motion.dart';

enum ToastType { success, error, info }

/// Sonner-style toast. On phones it drops in from the top (where iOS shows
/// banners, clear of the tab bar and the thumb); on tablets and desktop it
/// rises in the bottom-right corner. One at a time: a new toast replaces the
/// current one. Tap or swipe it away; it also leaves on its own.
void showToast(
  BuildContext context,
  String message, {
  ToastType type = ToastType.success,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  _Toaster.current?.dismiss();

  final key = GlobalKey<_ToastState>();
  late final OverlayEntry entry;
  var removed = false;
  entry = OverlayEntry(
    builder: (_) => _Toast(
      key: key,
      message: message,
      type: type,
      fromTop: !context.isWide,
      onGone: () {
        if (removed) return;
        removed = true;
        entry.remove();
        if (_Toaster.current?.key == key) _Toaster.current = null;
      },
    ),
  );
  overlay.insert(entry);
  _Toaster.current = _Toaster(key);

  switch (type) {
    case ToastType.success:
      Haptics.success();
    case ToastType.error:
      Haptics.error();
    case ToastType.info:
      Haptics.light();
  }
  SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.of(context),
  );
}

class _Toaster {
  _Toaster(this.key);

  static _Toaster? current;
  final GlobalKey<_ToastState> key;

  void dismiss() => key.currentState?.dismiss();
}

class _Toast extends StatefulWidget {
  const _Toast({
    super.key,
    required this.message,
    required this.type,
    required this.fromTop,
    required this.onGone,
  });

  final String message;
  final ToastType type;
  final bool fromTop;
  final VoidCallback onGone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Motion.slow,
    reverseDuration: const Duration(milliseconds: 200),
  );
  Timer? _timer;
  double _drag = 0;
  bool _leaving = false;

  Duration get _visibleFor => widget.type == ToastType.error
      ? const Duration(milliseconds: 4500)
      : const Duration(milliseconds: 3000);

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(_visibleFor, dismiss);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> dismiss() async {
    if (_leaving || !mounted) return;
    _leaving = true;
    _timer?.cancel();
    await _controller.reverse();
    widget.onGone();
  }

  /// Positive when dragged towards the edge it came from.
  double get _towardsEdge => widget.fromTop ? -_drag : _drag;

  void _onDragUpdate(DragUpdateDetails d) {
    _timer?.cancel();
    setState(() {
      _drag += d.delta.dy;
      // Rubber-band when pulled away from the edge.
      if (_towardsEdge < 0) _drag *= 0.6;
    });
  }

  void _onDragEnd(DragEndDetails d) {
    final v = d.velocity.pixelsPerSecond.dy;
    final flung = widget.fromTop ? v < -300 : v > 300;
    if (_towardsEdge > 24 || flung) {
      dismiss();
    } else {
      setState(() => _drag = 0);
      _timer = Timer(_visibleFor, dismiss);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final padding = MediaQuery.paddingOf(context);
    final reduced = Motion.reduced(context);

    final (icon, iconColor) = switch (widget.type) {
      ToastType.success => (LucideIcons.circleCheck, c.primary),
      ToastType.error => (LucideIcons.circleAlert, c.destructive),
      ToastType.info => (LucideIcons.info, c.foreground),
    };

    final slide = CurvedAnimation(
      parent: _controller,
      curve: reduced ? Curves.linear : Motion.spring,
      reverseCurve: Curves.easeInCubic,
    );
    final fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.6, curve: Curves.easeOut),
    );

    final card = Material(
      type: MaterialType.transparency,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: c.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.message,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final animated = AnimatedBuilder(
      animation: _controller,
      child: GestureDetector(
        onTap: dismiss,
        onVerticalDragUpdate: _onDragUpdate,
        onVerticalDragEnd: _onDragEnd,
        child: Semantics(liveRegion: true, container: true, child: card),
      ),
      builder: (context, child) {
        final hidden = widget.fromTop ? -90.0 : 90.0;
        final dy = reduced ? 0.0 : (1 - slide.value) * hidden;
        return Opacity(
          opacity: fade.value.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, dy + _drag),
            child: Transform.scale(
              scale: reduced ? 1 : 0.94 + 0.06 * fade.value,
              child: child,
            ),
          ),
        );
      },
    );

    if (widget.fromTop) {
      return Positioned(
        top: padding.top + 8,
        left: 16,
        right: 16,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: animated,
          ),
        ),
      );
    }
    return Positioned(
      right: 24,
      bottom: padding.bottom + 24,
      width: 380,
      child: animated,
    );
  }
}
