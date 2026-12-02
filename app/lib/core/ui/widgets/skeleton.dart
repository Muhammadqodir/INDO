import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../motion.dart';

/// shadcn Skeleton: placeholder shapes that gently pulse while content loads.
/// Wrap a whole placeholder layout in one [SkeletonPulse] so every shape
/// breathes in sync; the shapes themselves are plain [SkeletonBox]es.
class SkeletonPulse extends StatefulWidget {
  const SkeletonPulse({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<SkeletonPulse>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: Tween<double>(begin: 0.45, end: 1).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 14,
    this.radius = AppRadius.sm,
    this.circle = false,
    this.onBackground = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  /// Placed on the page background rather than inside a card: needs a
  /// slightly darker tone to stay visible.
  final bool onBackground;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: circle ? height : width,
      height: height,
      decoration: BoxDecoration(
        color: onBackground ? c.border : c.muted,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// Placeholder for a card holding a list of rows (files, people).
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.rows = 4,
    this.leadingSize = 44,
    this.circleLeading = false,
  });

  final int rows;
  final double leadingSize;
  final bool circleLeading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SkeletonPulse(
      child: Container(
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: c.border),
        ),
        child: Column(
          children: [
            for (var i = 0; i < rows; i++) ...[
              if (i > 0) Divider(indent: leadingSize + 24),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Row(
                  children: [
                    SkeletonBox(
                      width: leadingSize,
                      height: leadingSize,
                      radius: AppRadius.md,
                      circle: circleLeading,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(
                            widthFactor: i.isEven ? 0.55 : 0.4,
                            child: const SkeletonBox(height: 14),
                          ),
                          const SizedBox(height: 8),
                          FractionallySizedBox(
                            widthFactor: i.isEven ? 0.75 : 0.6,
                            child: const SkeletonBox(height: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
