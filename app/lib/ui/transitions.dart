import 'package:flutter/material.dart';

/// Push / pop for Android, Windows, Linux and the web on those systems
/// (iOS and macOS keep Cupertino's slide with swipe-back).
///
/// A pushed page slides in from the right and fades in over the page under
/// it, which drifts a little to the left. Full-screen dialogs (forms) rise from
/// the bottom instead.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 340);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 280);

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final enter = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);

    if (route.fullscreenDialog) {
      return SlideTransition(
        position: Tween(begin: const Offset(0, 0.12), end: Offset.zero).animate(enter),
        child: FadeTransition(opacity: enter, child: child),
      );
    }

    final under = CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    return SlideTransition(
      position: Tween(begin: Offset.zero, end: const Offset(-0.08, 0)).animate(under),
      child: SlideTransition(
        position: Tween(begin: const Offset(0.22, 0), end: Offset.zero).animate(enter),
        child: FadeTransition(opacity: enter, child: child),
      ),
    );
  }
}

/// Holds the tab branches of a shell route. Like an IndexedStack (each tab
/// keeps its state and scroll position), but the tab you switch to fades in
/// while rising a few pixels and settling from 98.5 % scale.
class TabSwitcher extends StatefulWidget {
  const TabSwitcher({super.key, required this.index, required this.children});
  final int index;
  final List<Widget> children;

  @override
  State<TabSwitcher> createState() => _TabSwitcherState();
}

class _TabSwitcherState extends State<TabSwitcher> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 260), value: 1);
  late final _curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  late final _scale = Tween(begin: 0.985, end: 1.0).animate(_curve);
  late final _slide = Tween(begin: const Offset(0, 0.012), end: Offset.zero).animate(_curve);

  @override
  void didUpdateWidget(TabSwitcher old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _c.value = 1;
      } else {
        _c.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final (i, child) in widget.children.indexed)
          // Same structure for every tab so switching never rebuilds a
          // tab's subtree; only the animation it listens to changes.
          Offstage(
            offstage: i != widget.index,
            child: TickerMode(
              enabled: i == widget.index,
              child: FadeTransition(
                opacity: i == widget.index ? _curve : kAlwaysCompleteAnimation,
                child: SlideTransition(
                  position: i == widget.index ? _slide : const AlwaysStoppedAnimation(Offset.zero),
                  child: ScaleTransition(scale: i == widget.index ? _scale : const AlwaysStoppedAnimation(1.0), child: child),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
