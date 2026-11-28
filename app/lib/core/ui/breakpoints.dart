import 'package:flutter/material.dart';

/// Window size classes (Material 3 guidance, tuned for iPad + desktop web).
enum WindowSize {
  /// Phones: bottom tab bar, bottom sheets, single column.
  compact,

  /// iPad portrait, small windows: side rail, dialogs, two columns.
  medium,

  /// iPad landscape, desktop: full sidebar.
  expanded;

  static WindowSize of(double width) => width >= 1100
      ? expanded
      : width >= 700
      ? medium
      : compact;
}

extension WindowSizeContext on BuildContext {
  WindowSize get windowSize => WindowSize.of(MediaQuery.sizeOf(this).width);

  /// Tablet or desktop: side navigation, dialogs instead of bottom sheets.
  bool get isWide => windowSize != WindowSize.compact;
}

/// Bottom sheet on phones, centered dialog on tablets and desktop.
/// The [builder] content is the same in both (a padded, scrollable form).
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
  double maxWidth = 520,
}) {
  if (context.isWide) {
    return showDialog<T>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: dismissible,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: builder(context),
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    builder: builder,
  );
}
