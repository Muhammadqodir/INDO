import 'package:flutter/material.dart';

/// Tab page layout: scrollable content, optional pinned primary action
/// above the bottom bar (like "+ New project").
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.slivers,
    this.bottomAction,
    this.onRefresh,
    this.controller,
  });

  final List<Widget> slivers;
  final Widget? bottomAction;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;

  static const gutter = 16.0;

  /// Content column width on tablets and desktop browsers.
  static const maxContentWidth = 760.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final side = width > maxContentWidth + 2 * gutter
        ? (width - maxContentWidth) / 2
        : gutter;

    Widget scroll = CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 24),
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
  }
}
