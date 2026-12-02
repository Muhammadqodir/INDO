import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../motion.dart';
import 'drafting.dart';

/// shadcn Card: white surface, 1px border. When tappable it shrinks a touch
/// while pressed (scroll-safe: the press registers only once a drag is ruled
/// out) and lifts on hover with a mouse.
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.dashed = false,
  });

  final Widget child;

  /// Dashed outline: something drawn but not built yet.
  final bool dashed;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(AppRadius.lg);
    final tappable = widget.onTap != null;
    final lifted = tappable && _hovered && !_pressed;

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: _pressed ? const Duration(milliseconds: 100) : Motion.medium,
      curve: _pressed ? Curves.easeOut : Motion.spring,
      child: AnimatedContainer(
        duration: Motion.fast,
        curve: Motion.curve,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: lifted
              ? const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: c.card,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: widget.dashed
                ? BorderSide.none
                : BorderSide(color: lifted ? c.input : c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: tappable
                ? (v) => setState(() => _pressed = v)
                : null,
            onHover: tappable ? (v) => setState(() => _hovered = v) : null,
            highlightColor: c.muted.withValues(alpha: 0.5),
            hoverColor: Colors.transparent,
            child: widget.dashed
                ? DashedOutline(
                    color: lifted ? c.mutedForeground : c.input,
                    child: Padding(
                      padding: widget.padding,
                      child: widget.child,
                    ),
                  )
                : Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
  }
}
