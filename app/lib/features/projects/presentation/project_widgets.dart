import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/motion.dart';
import '../../../core/ui/widgets/drafting.dart';
import '../domain/project.dart';
import 'project_labels.dart';

/// Shared by the project card and the project page so the cover flies
/// between them.
String projectCoverHeroTag(int projectId) => 'project-cover-$projectId';

extension ProjectStageShape on ProjectStatus {
  /// How much of the stage mark is solid: the logo's O fills clockwise
  /// from an empty dashed ring (design) to a solid disc (ready).
  double get fill => switch (this) {
    ProjectStatus.design => 0,
    ProjectStatus.approval => 0.25,
    ProjectStatus.construction => 0.5,
    ProjectStatus.finishing => 0.75,
    ProjectStatus.ready => 1,
  };

  /// Still on paper: drawn, not built.
  bool get onPaper =>
      this == ProjectStatus.design || this == ProjectStatus.approval;
}

/// The stage glyph: a ring that fills clockwise from the top, like the O in
/// the INDO logo. Design is a dashed ring — a line not yet built.
class StageMark extends StatelessWidget {
  const StageMark({
    super.key,
    required this.status,
    this.size = 16,
    this.color,
    this.progress = 1,
  });

  final ProjectStatus status;
  final double size;
  final Color? color;

  /// 0–1 share of the fill drawn, for the sweep-in animation.
  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _StageMarkPainter(
          fill: status.fill * progress,
          dashed: status == ProjectStatus.design,
          color: color ?? context.colors.foreground,
        ),
      ),
    );
  }
}

class _StageMarkPainter extends CustomPainter {
  const _StageMarkPainter({
    required this.fill,
    required this.dashed,
    required this.color,
  });

  final double fill;
  final bool dashed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = math.max(1.4, size.width * 0.12);
    final center = size.center(Offset.zero);
    final r = size.width / 2 - stroke / 2;
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final circle = Path()..addOval(Rect.fromCircle(center: center, radius: r));
    final dashLen = 2 * math.pi * r / 10;
    canvas.drawPath(
      dashed ? dashPath(circle, dashLen * 0.6, dashLen * 0.4) : circle,
      ring,
    );
    if (fill > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        -math.pi / 2,
        2 * math.pi * fill,
        true,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_StageMarkPainter old) =>
      old.fill != fill || old.dashed != dashed || old.color != color;
}

/// Mark + stage name, e.g. on a card or a project header.
class StageChip extends StatelessWidget {
  const StageChip({super.key, required this.status, this.onPhoto = false});

  final ProjectStatus status;

  /// Sits on a cover photo: gets its own white plate.
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final chip = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StageMark(status: status, size: 13),
        const SizedBox(width: 6),
        Text(
          status.label(context.l10n),
          style: context.text.labelMedium?.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: c.foreground,
          ),
        ),
      ],
    );
    if (!onPhoto) return chip;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 6)],
      ),
      child: chip,
    );
  }
}

/// Five-stage pipeline, design → ready. Past stages in ink, the current one
/// in hi-vis, future ones pencilled in grey; the line is solid where the
/// project has been and dashed where it is going. Fills in once on appear.
class StagePipeline extends StatelessWidget {
  const StagePipeline({super.key, required this.status, this.markSize = 26});

  final ProjectStatus status;
  final double markSize;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final current = status.index;
    const stages = ProjectStatus.values;

    return Semantics(
      label: '${l10n.stageLabel}: ${status.label(l10n)}',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: current + 1.0),
        duration: Motion.reduced(context)
            ? Duration.zero
            : Duration(milliseconds: 300 + 160 * current),
        curve: Curves.easeInOutCubic,
        builder: (context, t, _) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final stage in stages)
              Expanded(
                child: _PipelineStep(
                  stage: stage,
                  markSize: markSize,
                  reached: (t - stage.index).clamp(0.0, 1.0),
                  isCurrent: stage.index == current,
                  isPast: stage.index < current,
                  lineIn: stage.index == 0
                      ? null
                      : stage.index <= current && t >= stage.index
                      ? c.foreground
                      : c.input,
                  lineOut: stage.index == stages.length - 1
                      ? null
                      : stage.index < current && t >= stage.index + 0.5
                      ? c.foreground
                      : c.input,
                  dashedIn: stage.index > current,
                  dashedOut: stage.index >= current,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PipelineStep extends StatelessWidget {
  const _PipelineStep({
    required this.stage,
    required this.markSize,
    required this.reached,
    required this.isCurrent,
    required this.isPast,
    required this.lineIn,
    required this.lineOut,
    required this.dashedIn,
    required this.dashedOut,
  });

  final ProjectStatus stage;
  final double markSize;
  final double reached;
  final bool isCurrent;
  final bool isPast;
  final Color? lineIn;
  final Color? lineOut;
  final bool dashedIn;
  final bool dashedOut;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final active = isCurrent || isPast;
    final markColor = isCurrent && reached > 0
        ? c.signal
        : isPast && reached >= 1
        ? c.foreground
        : c.input;

    Widget line(Color? color, bool dashed) => Expanded(
      child: color == null
          ? const SizedBox.shrink()
          : SizedBox(
              height: 2,
              child: CustomPaint(
                painter: _LinePainter(color: color, dashed: dashed),
              ),
            ),
    );

    return Column(
      children: [
        Row(
          children: [
            line(lineIn, dashedIn),
            const SizedBox(width: 4),
            StageMark(
              status: stage,
              size: markSize,
              color: markColor,
              progress: active ? reached : 1,
            ),
            const SizedBox(width: 4),
            line(lineOut, dashedOut),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          stage.label(context.l10n),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: context.text.labelMedium?.copyWith(
            color: active ? c.foreground : c.mutedForeground,
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter({required this.color, required this.dashed});

  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final path = Path()
      ..moveTo(0, y)
      ..lineTo(size.width, y);
    canvas.drawPath(
      dashed ? dashPath(path, 3, 3) : path,
      Paint()
        ..color = color
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.color != color || old.dashed != dashed;
}

/// Portfolio at a glance and the stage filter in one: how many projects
/// sit at each stage. Tap a stage to show only those; tap again for all.
class StageOverview extends StatelessWidget {
  const StageOverview({
    super.key,
    required this.counts,
    required this.selected,
    required this.onSelect,
  });

  /// Null while loading.
  final Map<ProjectStatus, int>? counts;
  final ProjectStatus? selected;
  final ValueChanged<ProjectStatus?> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.muted,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          for (final stage in ProjectStatus.values) ...[
            if (stage.index > 0) const SizedBox(width: 2),
            Expanded(
              child: _StageCell(
                stage: stage,
                count: counts?[stage],
                selected: stage == selected,
                label: stage.label(l10n),
                onTap: () {
                  Haptics.selection();
                  onSelect(stage == selected ? null : stage);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StageCell extends StatelessWidget {
  const _StageCell({
    required this.stage,
    required this.count,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final ProjectStatus stage;
  final int? count;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final empty = count == 0;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label ${count ?? ''}',
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: Motion.fast,
            curve: Motion.curve,
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
            decoration: BoxDecoration(
              color: selected ? c.foreground : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: [
                StageMark(
                  status: stage,
                  size: 18,
                  color: selected
                      ? c.card
                      : empty
                      ? c.input
                      : c.foreground,
                ),
                const SizedBox(height: 6),
                AnimatedSwitcher(
                  duration: Motion.fast,
                  child: Text(
                    count?.toString() ?? '–',
                    key: ValueKey(count),
                    style: context.text.headlineSmall?.copyWith(
                      fontSize: 24,
                      height: 1.1,
                      color: selected
                          ? c.card
                          : empty
                          ? c.mutedForeground
                          : c.foreground,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelSmall?.copyWith(
                    color: selected ? c.card : c.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Latest render of a project, or a blueprint grid while it has none.
class ProjectCover extends StatelessWidget {
  const ProjectCover({
    super.key,
    required this.url,
    this.aspectRatio = 16 / 9,
    this.maxHeight = 320,
    this.fill = false,
    this.heroTag,
  });

  final String? url;
  final double aspectRatio;

  /// Caps the height on wide (desktop web) layouts.
  final double maxHeight;

  /// Fill the parent instead (e.g. inside an Expanded in a fixed-height card).
  final bool fill;

  /// Flies the image to/from the same tag on another screen.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final placeholder = BlueprintGrid(
      child: Center(
        child: Icon(
          LucideIcons.building2,
          size: 30,
          color: Color.lerp(c.blueprint, c.foreground, 0.3),
        ),
      ),
    );

    Widget image = url == null
        ? placeholder
        : Stack(
            fit: StackFit.expand,
            children: [
              placeholder,
              // Fades in over the placeholder once decoded, instead of
              // popping in.
              Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
                frameBuilder: (_, child, frame, sync) => sync
                    ? child
                    : AnimatedOpacity(
                        opacity: frame == null ? 0 : 1,
                        duration: Motion.medium,
                        curve: Motion.curve,
                        child: child,
                      ),
              ),
            ],
          );
    if (heroTag != null && url != null) {
      image = Hero(tag: heroTag!, child: image);
    }
    if (fill) return SizedBox.expand(child: image);

    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: double.infinity,
        height: (constraints.maxWidth / aspectRatio).clamp(0, maxHeight),
        child: image,
      ),
    );
  }
}
