import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_colors.dart';

/// Inline destructive alert (shadcn `Alert variant="destructive"`).
class AppAlert extends StatelessWidget {
  const AppAlert(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.destructiveSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.destructive.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.circleAlert, size: 18, color: c.destructive),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: context.text.bodyMedium?.copyWith(color: c.destructive),
            ),
          ),
        ],
      ),
    );
  }
}
