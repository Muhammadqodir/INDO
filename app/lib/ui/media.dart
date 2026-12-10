import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'tokens.dart';

/// Network image from a signed API URL; SVG when [svg].
class NetImage extends StatelessWidget {
  const NetImage(this.url, {super.key, this.svg = false, this.fit = BoxFit.cover});
  final String? url;
  final bool svg;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty) return const ColoredBox(color: C.subtle);
    if (svg) {
      return SvgPicture.network(
        u,
        fit: fit,
        placeholderBuilder: (_) => const ColoredBox(color: C.subtle),
      );
    }
    return Image.network(
      u,
      fit: fit,
      gaplessPlayback: true,
      loadingBuilder: (context, child, progress) => progress == null ? child : const ColoredBox(color: C.subtle),
      errorBuilder: (_, _, _) => const ColoredBox(
        color: C.subtle,
        child: Center(child: Icon(Icons.image_not_supported_outlined, color: C.muted2)),
      ),
    );
  }
}

/// Circular progress ring with the percentage in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing(this.percent, {super.key, this.size = 96, this.stroke = 9, this.label, this.color = C.primary});
  final int percent;
  final double size;
  final double stroke;
  final String? label;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: percent / 100),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => CustomPaint(
        painter: _RingPainter(v, stroke, color),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$percent%',
                style: TextStyle(fontSize: size * 0.24, fontWeight: FontWeight.w700, letterSpacing: -0.5),
              ),
              if (label != null)
                Text(
                  label!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: size * 0.1, color: C.muted, height: 1.15),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.stroke, this.color);
  final double value;
  final double stroke;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    canvas.drawArc(
      r,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = C.subtle,
    );
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.color != color;
}
