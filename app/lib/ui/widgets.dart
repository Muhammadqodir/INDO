import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/api.dart';
import '../core/format.dart';
import 'page.dart';
import 'pressable.dart';
import 'tokens.dart';

export 'package:lucide_icons_flutter/lucide_icons.dart';

export 'pressable.dart';

export 'tokens.dart';

bool get isCupertinoPlatform => defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS;

const sub = TextStyle(fontSize: 13, color: C.muted, height: 1.35);

/// White card, radius 16, 1px border.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.onLongPress, this.color = C.card});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.border),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 2, offset: Offset(0, 1))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null && onLongPress == null) return card;
    return Pressable(onTap: _tap(onTap), onLongPress: onLongPress, scale: 0.98, radius: 16, child: card);
  }
}

VoidCallback? _tap(VoidCallback? f) => f == null
    ? null
    : () {
        HapticFeedback.selectionClick();
        f();
      };

/// iOS-style grouped list: white rounded box, hairlines between rows.
class Group extends StatelessWidget {
  const Group({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const Divider(height: 1, thickness: 1, color: C.line), children[i]],
        ],
      ),
    );
  }
}

class RowTile extends StatelessWidget {
  const RowTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.chevron = false,
    this.selected = false,
    this.titleWeight = FontWeight.w500,
  });
  final Widget? leading;
  final Object title;
  final Object? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool chevron;
  final bool selected;
  final FontWeight titleWeight;

  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  title is Widget ? title as Widget : Text('$title', style: TextStyle(fontWeight: titleWeight, fontSize: 16)),
                  if (subtitle != null) ...[const SizedBox(height: 2), subtitle is Widget ? subtitle as Widget : Text('$subtitle', style: sub)],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            if (chevron)
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(LucideIcons.chevronRight, size: 20, color: C.muted),
              ),
          ],
        ),
      ),
    );
    return Pressable(
      onTap: _tap(onTap),
      onLongPress: onLongPress,
      scale: 1,
      tint: const Color(0x0F000000),
      child: ColoredBox(color: selected ? C.subtle : Colors.transparent, child: row),
    );
  }
}

/// 40×40 rounded square with an icon (list leading).
class IconBox extends StatelessWidget {
  const IconBox(this.icon, {super.key, this.color = C.primary, this.bg = C.subtle, this.size = 40, this.iconSize = 20});
  final IconData icon;
  final Color color;
  final Color bg;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.3)),
    alignment: Alignment.center,
    child: Icon(icon, size: iconSize, color: color),
  );
}

class Avatar extends StatelessWidget {
  const Avatar(this.initials, {super.key, this.size = 36, this.dark = false});
  final String initials;
  final double size;
  final bool dark;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: dark ? C.primary : C.subtle, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: Text(
      initials,
      style: TextStyle(fontSize: size * 0.36, fontWeight: FontWeight.w600, color: dark ? Colors.white : C.text),
    ),
  );
}

/// "Section" header: 20/600 title with a blue link on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.2)),
        ),
        if (action != null)
          Pressable(
            onTap: onAction,
            scale: 1,
            tint: null,
            pressedOpacity: 0.4,
            child: Text(
              action!,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: C.blue),
            ),
          ),
      ],
    ),
  );
}

/// Small uppercase caption above a group.
class Caption extends StatelessWidget {
  const Caption(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: C.muted, letterSpacing: 0.6),
    ),
  );
}

/// iOS-like segmented control.
class Segmented<T> extends StatelessWidget {
  const Segmented({super.key, required this.items, required this.value, required this.onChanged});
  final Map<T, String> items;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: C.subtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.border),
      ),
      child: Row(
        children: [
          for (final e in items.entries)
            Expanded(
              child: GestureDetector(
                onTap: () {
                  if (e.key != value) {
                    HapticFeedback.selectionClick();
                    onChanged(e.key);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: e.key == value ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: e.key == value ? const [BoxShadow(color: Color(0x1F000000), blurRadius: 3, offset: Offset(0, 1))] : null,
                  ),
                  child: Text(
                    e.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: e.key == value ? C.text : C.zinc600),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AppChip extends StatelessWidget {
  const AppChip(this.label, {super.key, this.selected = false, this.onTap, this.icon});
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: _tap(onTap),
    scale: 0.95,
    radius: 999,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: selected ? C.primary : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: selected ? C.primary : C.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 16, color: selected ? Colors.white : C.text), const SizedBox(width: 6)],
          Text(
            label,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: selected ? Colors.white : C.text),
          ),
        ],
      ),
    ),
  );
}

/// Horizontally scrolling chips that bleed to the screen edges.
class ChipsRow extends StatelessWidget {
  const ChipsRow({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 36,
    child: OverflowBox(
      maxWidth: MediaQuery.sizeOf(context).width,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => children[i],
      ),
    ),
  );
}

enum Tone { neutral, blue, orange, green, dark, red }

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.tone = Tone.neutral, this.icon, this.dot});
  final String text;
  final Tone tone;
  final IconData? icon;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (tone) {
      Tone.neutral => (Colors.white, C.border, C.text),
      Tone.blue => (C.blueBg, C.blueBorder, C.blueText),
      Tone.orange => (C.orangeBg, C.orangeBorder, C.orange),
      Tone.green => (C.greenBg, C.greenBorder, C.green),
      Tone.dark => (C.primary, C.primary, Colors.white),
      Tone.red => (C.red, C.red, Colors.white),
    };
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot != null) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 5)],
          Text(
            text,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: fg),
          ),
        ],
      ),
    );
  }
}

/// Rounded progress bar with one or more segments (fractions 0..1).
class Bar extends StatelessWidget {
  const Bar(this.segments, {super.key, this.height = 8});
  Bar.single(double fraction, {super.key, Color color = C.primary, this.height = 8}) : segments = [(fraction, color)];
  final List<(double, Color)> segments;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(99),
    child: Container(
      height: height,
      color: C.subtle,
      child: LayoutBuilder(
        builder: (context, c) => Row(
          children: [
            for (final (f, color) in segments) AnimatedContainer(duration: const Duration(milliseconds: 300), width: c.maxWidth * f.clamp(0, 1), color: color),
          ],
        ),
      ),
    ),
  );
}

class AppButton extends StatelessWidget {
  const AppButton(this.label, {super.key, this.onPressed, this.icon, this.primary = false, this.loading = false, this.danger = false, this.height = 52});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  final bool loading;
  final bool danger;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fg = primary ? Colors.white : (danger ? C.red : C.text);
    return Pressable(
      onTap: loading ? null : _tap(onPressed),
      scale: 0.97,
      radius: 14,
      tint: primary ? const Color(0x24FFFFFF) : const Color(0x0C000000),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: primary ? C.primary : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: primary ? C.primary : C.border),
        ),
        child: Opacity(
          opacity: onPressed == null && !loading ? 0.5 : 1,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading)
                SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
              else ...[
                if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: 8)],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: fg),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => CupertinoSwitch(value: value, onChanged: onChanged, activeTrackColor: C.primary);
}

/// Grey rounded search field.
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.hint, required this.onChanged});
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    height: 44,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: C.subtle, borderRadius: BorderRadius.circular(12)),
    child: Row(
      children: [
        const Icon(LucideIcons.search, size: 18, color: C.muted),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            onChanged: onChanged,
            style: const TextStyle(fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isCollapsed: true,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Label above an input.
class Field extends StatelessWidget {
  const Field(this.label, {super.key, required this.child, this.hint});
  final String label;
  final Widget child;
  final String? hint;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      child,
      if (hint != null) ...[const SizedBox(height: 6), Text(hint!, style: sub)],
    ],
  );
}

/// A row with a label and a switch (settings style).
class SwitchRow extends StatelessWidget {
  const SwitchRow({super.key, required this.title, this.subtitle, required this.value, required this.onChanged, this.icon});
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => RowTile(
    leading: icon == null ? null : IconBox(icon!),
    title: title,
    subtitle: subtitle,
    trailing: AppSwitch(value: value, onChanged: onChanged),
    onTap: () => onChanged(!value),
  );
}

class Loading extends StatelessWidget {
  const Loading({super.key, this.padding = 48});
  final double padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: padding),
    child: const Center(child: CircularProgressIndicator.adaptive()),
  );
}

class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {super.key, this.icon = LucideIcons.inbox});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
    child: Column(
      children: [
        Icon(icon, size: 32, color: C.muted2),
        const SizedBox(height: 10),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: C.muted, fontSize: 15),
        ),
      ],
    ),
  );
}

String errorText(BuildContext context, Object error) {
  if (error is ApiException) return error.isNetwork ? context.l.networkError : error.message;
  return context.l.errorGeneric;
}

class ErrorNote extends StatelessWidget {
  const ErrorNote(this.error, {super.key, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
    child: Column(
      children: [
        const Icon(LucideIcons.cloudAlert, size: 32, color: C.muted2),
        const SizedBox(height: 10),
        Text(
          errorText(context, error),
          textAlign: TextAlign.center,
          style: const TextStyle(color: C.muted, fontSize: 15),
        ),
        if (onRetry != null) ...[const SizedBox(height: 14), SizedBox(width: 180, child: AppButton(context.l.retry, onPressed: onRetry, height: 44))],
      ],
    ),
  );
}

/// Renders an AsyncValue: spinner, error with retry, or [data].
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody(this.value, {super.key, required this.data, this.onRetry});
  final AsyncValue<T> value;
  final Widget Function(T) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final v = value.value;
    if (v != null) return data(v);
    if (value.hasError) return ErrorNote(value.error!, onRetry: onRetry);
    return const Loading();
  }
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Runs [action], shows errors as a toast. Returns true on success.
Future<bool> guard(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) toast(context, errorText(context, e));
    return false;
  }
}

/// Bottom sheet with radius 22 and a grab handle, above the tab bar.
Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder, bool scrollable = false}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    barrierColor: C.scrim,
    constraints: const BoxConstraints(maxWidth: 640),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: SheetBody(scrollable: scrollable, child: builder(ctx)),
    ),
  );
}

class SheetBody extends StatelessWidget {
  const SheetBody({super.key, required this.child, this.scrollable = false});
  final Widget child;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final body = Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, bottom + 20), child: child);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 8, bottom: 10),
            width: 36,
            height: 5,
            decoration: BoxDecoration(color: C.grey, borderRadius: BorderRadius.circular(99)),
          ),
        ),
        // Flexible either way, so a [SheetForm] gets a bounded height and scrolls under its pinned header.
        Flexible(child: scrollable ? SingleChildScrollView(child: body) : body),
      ],
    );
  }
}

/// Form sheet layout: [header] stays pinned under the grab handle while [children] scroll
/// below it; a hairline fades in under the header once the content is scrolled.
/// Open it with `showAppSheet` without `scrollable` (this scrolls by itself).
class SheetForm extends StatefulWidget {
  const SheetForm({super.key, required this.header, required this.children});
  final Widget header;
  final List<Widget> children;

  @override
  State<SheetForm> createState() => _SheetFormState();
}

class _SheetFormState extends State<SheetForm> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
      final s = n.metrics.pixels > 0.5;
      if (s != _scrolled) setState(() => _scrolled = s);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      widget.header,
      // Full-width hairline (the sheet body is inset by 16 on each side).
      SizedBox(
        height: 1,
        child: LayoutBuilder(
          builder: (context, c) => OverflowBox(
            minWidth: c.maxWidth + 32,
            maxWidth: c.maxWidth + 32,
            child: AnimatedOpacity(
              opacity: _scrolled ? 1 : 0,
              duration: const Duration(milliseconds: 150),
              child: const ColoredBox(color: C.line, child: SizedBox.expand()),
            ),
          ),
        ),
      ),
      Flexible(
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: widget.children),
          ),
        ),
      ),
    ],
  );
}

/// Header row of a form sheet: × · Title · ✓ (icon-only, like the app bar).
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, this.onSave, this.saveLabel, this.saving = false});
  final String title;
  final VoidCallback? onSave;
  final String? saveLabel;
  final bool saving;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: Row(
      children: [
        NavIcon(LucideIcons.x, tooltip: context.l.cancelShort, onTap: () => Navigator.of(context).pop()),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        if (onSave != null || saving)
          NavIcon(LucideIcons.check, primary: true, busy: saving, tooltip: saveLabel ?? context.l.save, onTap: onSave)
        else
          const SizedBox(width: 44),
      ],
    ),
  );
}

class NavTextButton extends StatelessWidget {
  const NavTextButton(this.label, {super.key, this.onTap, this.bold = false, this.color = C.primary});
  final String label;
  final VoidCallback? onTap;
  final bool bold;
  final Color color;

  @override
  Widget build(BuildContext context) => CupertinoButton(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    minimumSize: const Size(44, 44),
    onPressed: onTap,
    child: Text(
      label,
      style: TextStyle(fontSize: 16, fontWeight: bold ? FontWeight.w600 : FontWeight.w500, color: color),
    ),
  );
}

/// Option row in an action sheet (icon box + title + subtitle).
class SheetAction extends StatelessWidget {
  const SheetAction({super.key, required this.icon, required this.title, this.subtitle, required this.onTap, this.danger = false});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) => RowTile(
    leading: IconBox(icon, color: danger ? C.red : C.primary),
    title: Text(
      title,
      style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16, color: danger ? C.red : C.text),
    ),
    subtitle: subtitle,
    onTap: onTap,
  );
}

Future<bool> confirmDialog(BuildContext context, {required String title, String? message, required String action, bool destructive = true}) async {
  final ok = await showAdaptiveDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        adaptiveAction(ctx, context.l.cancel, () => Navigator.pop(ctx, false)),
        adaptiveAction(ctx, action, () => Navigator.pop(ctx, true), destructive: destructive),
      ],
    ),
  );
  return ok ?? false;
}

Widget adaptiveAction(BuildContext context, String label, VoidCallback onPressed, {bool destructive = false}) {
  if (isCupertinoPlatform) {
    return CupertinoDialogAction(onPressed: onPressed, isDestructiveAction: destructive, child: Text(label));
  }
  return TextButton(
    onPressed: onPressed,
    child: Text(label, style: TextStyle(color: destructive ? C.red : C.primary)),
  );
}

/// Picks a date with the platform picker.
Future<DateTime?> pickDate(BuildContext context, DateTime? initial) async {
  final init = initial ?? DateTime.now();
  if (isCupertinoPlatform) {
    var picked = init;
    final ok = await showAppSheet<bool>(
      context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 216,
            child: CupertinoDatePicker(mode: CupertinoDatePickerMode.date, initialDateTime: init, onDateTimeChanged: (d) => picked = d),
          ),
          AppButton(context.l.done, primary: true, onPressed: () => Navigator.pop(ctx, true)),
        ],
      ),
    );
    return ok == true ? picked : null;
  }
  return showDatePicker(context: context, initialDate: init, firstDate: DateTime(2020), lastDate: DateTime(2040));
}
