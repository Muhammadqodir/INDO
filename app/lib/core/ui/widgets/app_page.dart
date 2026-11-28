import 'package:flutter/material.dart';

/// Tab page layout: scrollable content centred in a [maxWidth] column,
/// optional pinned primary action above the bottom bar (like "+ New project").
/// Widths come from the page's own constraints, so a side rail is accounted for.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.slivers,
    this.bottomAction,
    this.onRefresh,
    this.controller,
    this.maxWidth = maxContentWidth,
  });

  final List<Widget> slivers;
  final Widget? bottomAction;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;
  final double maxWidth;

  static const gutter = 16.0;

  /// Default content column width on tablets and desktop browsers.
  static const maxContentWidth = 760.0;

  /// Wider column for grids (projects on desktop).
  static const maxGridWidth = 1200.0;

  /// Horizontal padding that centres a [maxWidth] column in [width].
  static double sidePadding(double width, double maxWidth) {
    final g = width >= 700 ? 32.0 : gutter;
    return width > maxWidth + 2 * g ? (width - maxWidth) / 2 : g;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final side = sidePadding(width, maxWidth);
        final top = width >= 700 ? 28.0 : 8.0;

        Widget scroll = CustomScrollView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(side, top, side, 32),
              sliver: SliverMainAxisGroup(slivers: slivers),
            ),
          ],
        );
        if (onRefresh != null) {
          scroll = RefreshIndicator(onRefresh: onRefresh!, child: scroll);
        }

        return Column(
          children: [
            Expanded(child: scroll),
            if (bottomAction != null)
              Padding(
                padding: EdgeInsets.fromLTRB(side, 8, side, 12),
                child: bottomAction,
              ),
          ],
        );
      },
    );
  }
}
