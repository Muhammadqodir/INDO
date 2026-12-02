import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/motion.dart';
import '../domain/project.dart';
import 'project_labels.dart';

/// Shared by the project card and the project page so the cover flies
/// between them.
String projectCoverHeroTag(int projectId) => 'project-cover-$projectId';

/// Five-stage pipeline: Design · Approval · Construction · Finishing · Ready.
class StageProgress extends StatelessWidget {
  const StageProgress({super.key, required this.status});

  final ProjectStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final current = status.index;

    // The bars fill one after another up to the current stage.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: current + 1.0),
      duration: Motion.reduced(context)
          ? Duration.zero
          : Duration(milliseconds: 250 + 150 * current),
      curve: Curves.easeInOutCubic,
      builder: (context, filled, _) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final stage in ProjectStatus.values) ...[
            if (stage.index > 0) const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 4,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: c.muted,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: (filled - stage.index).clamp(0.0, 1.0),
                      heightFactor: 1,
                      child: ColoredBox(color: c.primary),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    stage.label(l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelMedium?.copyWith(
                      fontSize: 11,
                      color: stage.index == current
                          ? c.foreground
                          : c.mutedForeground,
                      fontWeight: stage.index == current
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Latest render of a project, or a neutral blueprint placeholder.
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
    final placeholder = ColoredBox(
      color: c.muted,
      child: Center(
        child: Icon(LucideIcons.building2, size: 32, color: c.input),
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
