import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app_colors.dart';

/// Drawing-sheet primitives: dashed outlines ("still on paper") and the
/// blueprint grid used where a photo or content doesn't exist yet.

/// Paints a dashed rounded rectangle over [child] — the outline of
/// something drawn but not built.
class DashedOutline extends StatelessWidget {
  const DashedOutline({
    super.key,
    required this.child,
    this.radius = AppRadius.lg,
    this.color,
    this.strokeWidth = 1.2,
    this.dash = 6,
    this.gap = 4,
  });

  final Widget child;
  final double radius;
  final Color? color;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: DashedRRectPainter(
        color: color ?? context.colors.input,
        radius: radius,
        strokeWidth: strokeWidth,
        dash: dash,
        gap: gap,
      ),
      child: child,
    );
  }
}

class DashedRRectPainter extends CustomPainter {
  const DashedRRectPainter({
    required this.color,
    required this.radius,
    this.strokeWidth = 1.2,
    this.dash = 6,
    this.gap = 4,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        inset,
        inset,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawPath(dashPath(Path()..addRRect(rrect), dash, gap), paint);
  }

  @override
  bool shouldRepaint(DashedRRectPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth ||
      old.dash != dash ||
      old.gap != gap;
}

/// [source] cut into dashes of [dash] separated by [gap].
Path dashPath(Path source, double dash, double gap) {
  final out = Path();
  for (final ui.PathMetric metric in source.computeMetrics()) {
    var distance = 0.0;
    while (distance < metric.length) {
      out.addPath(metric.extractPath(distance, distance + dash), Offset.zero);
      distance += dash + gap;
    }
  }
  return out;
}

/// Drafting-paper grid: fine lines every [cell], a heavier one every fourth.
/// Stands in for a missing render, so an empty project still looks like a
/// drawing rather than a grey box.
class BlueprintGrid extends StatelessWidget {
  const BlueprintGrid({super.key, this.cell = 14, this.child});

  final double cell;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      painter: _GridPainter(line: c.blueprint, cell: cell),
      child: child ?? const SizedBox.expand(),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({required this.line, required this.cell});

  final Color line;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color.lerp(line, Colors.white, 0.82)!,
    );
    final fine = Paint()
      ..color = line.withValues(alpha: 0.55)
      ..strokeWidth = 0.5;
    final major = Paint()
      ..color = line
      ..strokeWidth = 1;
    // Centre the grid so it looks deliberate at any size.
    final ox = (size.width / 2) % (cell * 4);
    final oy = (size.height / 2) % (cell * 4);
    var i = 0;
    for (var x = ox - cell * 4; x <= size.width; x += cell, i++) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        i % 4 == 0 ? major : fine,
      );
    }
    i = 0;
    for (var y = oy - cell * 4; y <= size.height; y += cell, i++) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        i % 4 == 0 ? major : fine,
      );
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.line != line || old.cell != cell;
}
