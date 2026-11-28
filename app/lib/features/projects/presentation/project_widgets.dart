import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/app_colors.dart';
import '../domain/project.dart';
import 'project_labels.dart';

/// Five-stage pipeline: Design · Approval · Construction · Finishing · Ready.
class StageProgress extends StatelessWidget {
  const StageProgress({super.key, required this.status});

  final ProjectStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final current = status.index;

    return Row(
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
                  decoration: BoxDecoration(
                    color: stage.index <= current ? c.primary : c.muted,
                    borderRadius: BorderRadius.circular(2),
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
  });

  final String? url;
  final double aspectRatio;

  /// Caps the height on wide (desktop web) layouts.
  final double maxHeight;

  /// Fill the parent instead (e.g. inside an Expanded in a fixed-height card).
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final placeholder = ColoredBox(
      color: c.muted,
      child: Center(
        child: Icon(LucideIcons.building2, size: 32, color: c.input),
      ),
    );

    final image = url == null
        ? placeholder
        : Image.network(
            url!,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => placeholder,
            frameBuilder: (_, child, frame, sync) =>
                frame == null && !sync ? placeholder : child,
          );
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
