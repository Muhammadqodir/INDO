import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'widgets.dart';

/// The app's page: a scrolling column under a fixed app bar.
///
/// The bar is transparent at the top; as content scrolls under it the blurred
/// background and hairline fade in with the scroll. Pages with a [largeTitle]
/// or their own big [header] fade the centered bar title in once that title
/// has gone under the bar; other pages show the bar title at once. All bar
/// actions are icon-only ([NavIcon], [NavBack], [NavClose]).
class AppPage extends StatefulWidget {
  const AppPage({
    super.key,
    required this.title,
    this.largeTitle = true,
    this.header,
    this.titleTrailing,
    this.leading,
    this.back,
    this.actions = const [],
    required this.children,
    this.onRefresh,
    this.bottomBar,
    this.gap = 16,
    this.onEndReached,
    this.barTitle = true,
  });

  final String title;

  /// Shows [title] as a 32/700 large title at the top of the content.
  final bool largeTitle;

  /// Custom big header instead of the large title text; the bar title
  /// still fades in when it scrolls away.
  final Widget? header;

  /// Shown at the right of the large title (e.g. a count).
  final Widget? titleTrailing;

  /// Replaces the back button.
  final Widget? leading;

  /// Back button label (iOS style), e.g. the previous page's title.
  final String? back;
  final List<Widget> actions;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  /// Fixed bar at the bottom (e.g. a save button).
  final Widget? bottomBar;
  final double gap;

  /// Called near the end of the list (infinite scroll).
  final VoidCallback? onEndReached;

  /// Fades the centered bar title in after scrolling. Off when a wide
  /// [leading] (e.g. the project switcher) already fills the bar.
  final bool barTitle;

  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  /// Scroll offset of the main list; drives the bar and the large title.
  final _offset = ValueNotifier(0.0);

  bool get _fades => widget.largeTitle || widget.header != null;

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    _offset.value = n.metrics.pixels;
    if (widget.onEndReached != null && n.metrics.extentAfter < 400) widget.onEndReached!();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= kWide;
    final navH = pad.top + 56;
    final side = math.max(wide ? 32.0 : 16.0, (width - kContentMax) / 2);
    final bottomBarH = widget.bottomBar == null ? 0.0 : 84.0;

    final items = <Widget>[
      if (widget.header != null) widget.header! else if (widget.largeTitle) _LargeTitle(offset: _offset, title: widget.title, trailing: widget.titleTrailing),
      ...widget.children,
    ];

    final cupertino = isCupertinoPlatform;
    Widget scroll = CustomScrollView(
      physics: AlwaysScrollableScrollPhysics(parent: cupertino ? const BouncingScrollPhysics() : const ClampingScrollPhysics()),
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: navH)),
        if (widget.onRefresh != null && cupertino) CupertinoSliverRefreshControl(onRefresh: widget.onRefresh),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(side, 4, side, pad.bottom + bottomBarH + 28),
          sliver: SliverList.separated(
            itemCount: items.length,
            itemBuilder: (_, i) => items[i],
            separatorBuilder: (_, _) => SizedBox(height: widget.gap),
          ),
        ),
      ],
    );
    if (widget.onRefresh != null && !cupertino) {
      scroll = RefreshIndicator(onRefresh: widget.onRefresh!, edgeOffset: navH, color: C.primary, child: scroll);
    }

    return Scaffold(
      backgroundColor: C.bg,
      body: Stack(
        children: [
          NotificationListener<ScrollNotification>(onNotification: _onScroll, child: scroll),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<double>(
              valueListenable: _offset,
              builder: (context, y, _) => NavBar(
                title: widget.barTitle ? widget.title : '',
                // Background: as soon as content slides under the bar.
                background: _ramp(y, 0, 24),
                // Title: once the large title has mostly gone under the bar;
                // pages without a large title show it at once.
                titleShown: _fades ? _ramp(y, 20, 46) : 1,
                leading: widget.leading ?? (context.canPop() ? NavBack(label: widget.back) : null),
                actions: widget.actions,
              ),
            ),
          ),
          if (widget.bottomBar != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: EdgeInsets.fromLTRB(side, 12, side, pad.bottom + 12),
                    decoration: const BoxDecoration(
                      color: Color(0xF0FAFAFA),
                      border: Border(top: BorderSide(color: C.border)),
                    ),
                    child: widget.bottomBar,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

double _ramp(double v, double from, double to) => ((v - from) / (to - from)).clamp(0.0, 1.0);

/// The 32/700 large title of a tab page. Fades as it slides under the bar and
/// stretches a little when the list is pulled down (iOS overscroll).
class _LargeTitle extends StatelessWidget {
  const _LargeTitle({required this.offset, required this.title, this.trailing});
  final ValueListenable<double> offset;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.8, height: 1.15)),
        ),
        if (trailing != null) Padding(padding: const EdgeInsets.only(bottom: 6), child: trailing),
      ],
    );
    return ValueListenableBuilder<double>(
      valueListenable: offset,
      child: row,
      builder: (context, y, child) {
        final scale = 1 + (-y / 600).clamp(0.0, 0.1);
        return Opacity(
          opacity: 1 - _ramp(y, 6, 38),
          child: Transform.scale(scale: scale, alignment: Alignment.bottomLeft, child: child),
        );
      },
    );
  }
}

/// Fixed top bar. [background] (0–1) fades in the blurred backdrop and the
/// hairline; [titleShown] (0–1) fades the centered title in while it slides
/// up into place.
class NavBar extends StatelessWidget {
  const NavBar({super.key, required this.title, this.background = 1, this.titleShown = 1, this.leading, this.actions = const []});
  final String title;
  final double background;
  final double titleShown;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final t = Curves.easeOut.transform(titleShown);
    final bar = Container(
      padding: EdgeInsets.only(top: top, left: 10, right: 10),
      height: top + 56,
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA).withValues(alpha: 0.86 * background),
        border: Border(
          bottom: BorderSide(color: C.border.withValues(alpha: background)),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (title.isNotEmpty && t > 0)
            Positioned.fill(
              left: 64 + 50.0 * (actions.length > 1 ? actions.length - 1 : 0),
              right: 64 + 50.0 * (actions.length > 1 ? actions.length - 1 : 0),
              child: Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, 8 * (1 - t)),
                  child: Center(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
          Row(
            children: [
              ?leading,
              const Spacer(),
              for (final (i, a) in actions.indexed)
                Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                  child: a,
                ),
            ],
          ),
        ],
      ),
    );
    if (background <= 0) return bar;
    // Blur grows with the background so the bar doesn't pop in.
    final sigma = 20 * background;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: bar,
      ),
    );
  }
}

/// Back button: a chevron in a circle. [label] (the previous page's title)
/// is only read out by screen readers.
class NavBack extends StatelessWidget {
  const NavBack({super.key, this.label, this.onTap});
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      NavIcon(LucideIcons.chevronLeft, tooltip: label ?? MaterialLocalizations.of(context).backButtonTooltip, onTap: onTap ?? () => context.pop());
}

/// Close (×) for modal pages and sheets.
class NavClose extends StatelessWidget {
  const NavClose({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      NavIcon(LucideIcons.x, tooltip: MaterialLocalizations.of(context).closeButtonTooltip, onTap: onTap ?? () => Navigator.of(context).maybePop());
}

/// Icon-only bar action: a 44×44 white circle with a hairline border.
/// [primary] is the dark filled confirm button (save, done); [busy] swaps the
/// icon for a spinner; a null [onTap] dims it. Presses shrink it slightly.
class NavIcon extends StatelessWidget {
  const NavIcon(this.icon, {super.key, required this.onTap, this.primary = false, this.danger = false, this.busy = false, this.badge = false, this.tooltip});
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;
  final bool danger;
  final bool busy;
  final bool badge;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !busy;
    final fg = primary ? Colors.white : (danger ? C.red : C.primary);
    final circle = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: primary ? C.primary : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: primary ? C.primary : C.border),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 1))],
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: ScaleTransition(scale: a, child: child),
        ),
        child: busy
            ? SizedBox(
                key: const ValueKey('busy'),
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              )
            : Icon(icon, key: ValueKey(icon), size: 20, color: fg),
      ),
    );
    final child = Stack(
      clipBehavior: Clip.none,
      children: [
        circle,
        if (badge)
          Positioned(
            top: 9,
            right: 10,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: C.red,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
    final button = Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      child: Pressable(
        onTap: enabled ? onTap : null,
        scale: 0.9,
        radius: 22,
        tint: primary ? const Color(0x2EFFFFFF) : const Color(0x0F000000),
        semanticButton: false,
        child: AnimatedOpacity(opacity: onTap == null ? 0.4 : 1, duration: const Duration(milliseconds: 160), child: child),
      ),
    );
    // Long-press / hover hint on platforms with pointers.
    return tooltip == null ? button : Tooltip(message: tooltip, excludeFromSemantics: true, child: button);
  }
}
