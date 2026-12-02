import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../motion.dart';
import 'page_header.dart';

/// Tab page layout, built like a native screen:
/// - [title]: a large title that, once scrolled under, collapses into a
///   compact translucent bar at the top (iOS large-title navigation).
/// - [onRefresh]: native pull-to-refresh (iOS bounce spinner on Apple
///   devices, the Material indicator elsewhere).
/// - [bottomAction]: primary action floating in a translucent footer that
///   content scrolls beneath.
/// Content sits in a centred [maxWidth] column; widths come from the page's
/// own constraints, so a side rail is accounted for.
class AppPage extends StatefulWidget {
  const AppPage({
    super.key,
    required this.slivers,
    this.leading = const [],
    this.title,
    this.subtitle,
    this.headerTrailing,
    this.bottomAction,
    this.onRefresh,
    this.controller,
    this.maxWidth = maxContentWidth,
  });

  final List<Widget> slivers;

  /// Edge-to-edge slivers above the centred column (e.g. a cover photo).
  final List<Widget> leading;
  final String? title;
  final String? subtitle;

  /// Next to the large title (e.g. "+ New project" on wide screens).
  final Widget? headerTrailing;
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
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  final _collapsed = ValueNotifier(false);

  /// Height reserved under the content for the floating footer.
  static const _footerReserve = 78.0;

  @override
  void dispose() {
    _collapsed.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0 && widget.title != null) {
      _collapsed.value = n.metrics.pixels > 34;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.paddingOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= 700;
        final side = AppPage.sidePadding(width, widget.maxWidth);
        final title = widget.title;
        final cupertinoRefresh = widget.onRefresh != null && isApplePlatform;
        final bottomInset =
            mq.bottom + (widget.bottomAction != null ? _footerReserve : 0);

        final slivers = <Widget>[
          if (title != null)
            SliverPersistentHeader(
              pinned: true,
              delegate: _CollapsingBar(
                title: title,
                collapsed: _collapsed,
                topInset: mq.top,
                height: wide ? 56 : 44,
              ),
            )
          else
            SliverToBoxAdapter(child: SizedBox(height: mq.top)),
          if (cupertinoRefresh)
            CupertinoSliverRefreshControl(onRefresh: widget.onRefresh),
          ...widget.leading,
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              side,
              title != null
                  ? 2
                  : widget.leading.isNotEmpty
                  ? 20
                  : (wide ? 28 : 8),
              side,
              32 + bottomInset,
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                if (title != null) ...[
                  SliverToBoxAdapter(
                    child: PageHeader(
                      title: title,
                      subtitle: widget.subtitle,
                      trailing: widget.headerTrailing,
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: wide ? 24 : 16)),
                ],
                ...widget.slivers,
              ],
            ),
          ),
        ];

        Widget scroll = NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: CustomScrollView(
            controller: widget.controller,
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: slivers,
          ),
        );
        if (widget.onRefresh != null && !cupertinoRefresh) {
          scroll = RefreshIndicator(
            onRefresh: widget.onRefresh!,
            edgeOffset: mq.top + (title != null ? (wide ? 56 : 44) : 0),
            child: scroll,
          );
        }

        // The scroll view handles the insets itself (content may scroll
        // under the translucent bars), so children don't pad them again.
        scroll = MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: scroll,
        );

        if (widget.bottomAction == null) return scroll;
        return Stack(
          children: [
            Positioned.fill(child: scroll),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _Footer(
                side: side,
                bottomInset: mq.bottom,
                child: widget.bottomAction!,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Frosted surface used by bars that content scrolls beneath.
class FrostedBar extends StatelessWidget {
  const FrostedBar({
    super.key,
    required this.child,
    this.border = const Border(),
    this.opacity = 0.82,
  });

  final Widget child;
  final BoxBorder border;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.background.withValues(alpha: opacity),
            border: border,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.side,
    required this.bottomInset,
    required this.child,
  });

  final double side;
  final double bottomInset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FrostedBar(
      opacity: 0.88,
      child: Padding(
        padding: EdgeInsets.fromLTRB(side, 10, side, 12 + bottomInset),
        child: child,
      ),
    );
  }
}

class _CollapsingBar extends SliverPersistentHeaderDelegate {
  _CollapsingBar({
    required this.title,
    required this.collapsed,
    required this.topInset,
    required this.height,
  });

  final String title;
  final ValueNotifier<bool> collapsed;
  final double topInset;
  final double height;

  @override
  double get minExtent => topInset + height;

  @override
  double get maxExtent => topInset + height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final c = context.colors;
    return ValueListenableBuilder(
      valueListenable: collapsed,
      builder: (context, isCollapsed, _) => Stack(
        fit: StackFit.expand,
        children: [
          // Frosted background + hairline appear only once content is under.
          AnimatedOpacity(
            opacity: isCollapsed ? 1 : 0,
            duration: Motion.medium,
            child: FrostedBar(
              border: Border(bottom: BorderSide(color: c.border, width: 0.5)),
              child: const SizedBox.expand(),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: topInset),
            child: Center(
              child: AnimatedOpacity(
                opacity: isCollapsed ? 1 : 0,
                duration: Motion.fast,
                child: AnimatedSlide(
                  offset: isCollapsed ? Offset.zero : const Offset(0, 0.4),
                  duration: Motion.medium,
                  curve: Motion.curve,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 56),
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_CollapsingBar old) =>
      old.title != title ||
      old.topInset != topInset ||
      old.height != height ||
      old.collapsed != collapsed;
}
