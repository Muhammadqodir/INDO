import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'motion.dart';

abstract final class AppTheme {
  static ThemeData light() {
    const c = AppColors.light;

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: c.primary,
        onPrimary: c.primaryForeground,
        secondary: c.secondary,
        onSecondary: c.foreground,
        surface: c.card,
        onSurface: c.foreground,
        error: c.destructive,
        onError: Colors.white,
        outline: c.border,
        outlineVariant: c.border,
      ),
      scaffoldBackgroundColor: c.background,
      splashFactory: NoSplash.splashFactory,
      hoverColor: c.muted.withValues(alpha: 0.6),
      pageTransitionsTheme: _transitions,
      extensions: const [c],
    );

    // iPhone / iPad / Mac app: Apple's system font (SF Pro) — the strongest
    // "this is a native app" cue, and nothing to download. Web and Android:
    // Inter, the brand typeface.
    final apple = isApplePlatform;
    TextStyle font({
      required double fontSize,
      FontWeight? fontWeight,
      double? height,
      double? letterSpacing,
      Color? color,
    }) {
      final style = TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        color: color,
      );
      return apple
          ? base.textTheme.bodyMedium!
                // SF Pro applies its own optical tracking; Material's
                // default letter-spacing would double it.
                .copyWith(letterSpacing: letterSpacing ?? 0)
                .merge(style)
          : GoogleFonts.inter(textStyle: style);
    }

    // Display: Barlow Semi Condensed — DIN-like lettering of drawing title
    // blocks and site signage. Used only for names and titles; everything
    // else stays in the body face.
    TextStyle display(double size, {double height = 1.08}) =>
        GoogleFonts.barlowSemiCondensed(
          fontSize: size,
          fontWeight: FontWeight.w600,
          height: height,
          letterSpacing: 0,
          color: c.foreground,
        );

    final text =
        (apple ? base.textTheme : GoogleFonts.interTextTheme(base.textTheme))
            .apply(bodyColor: c.foreground, displayColor: c.foreground)
            .copyWith(
              displaySmall: display(36, height: 1.02),
              headlineMedium: display(30, height: 1.04),
              headlineSmall: display(22),
              titleLarge: display(24),
              titleMedium: font(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: apple ? null : -0.1,
                color: c.foreground,
              ),
              bodyLarge: font(fontSize: 16, height: 1.4, color: c.foreground),
              bodyMedium: font(fontSize: 14, height: 1.45, color: c.foreground),
              bodySmall: font(
                fontSize: 13,
                height: 1.35,
                color: c.mutedForeground,
              ),
              labelLarge: font(fontSize: 14, fontWeight: FontWeight.w600),
              labelMedium: font(fontSize: 12, fontWeight: FontWeight.w500),
              labelSmall: font(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: c.mutedForeground,
              ),
            );

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: text,
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.muted,
        hoverColor: Colors.transparent,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        hintStyle: text.bodyMedium?.copyWith(color: c.mutedForeground),
        errorStyle: text.bodySmall?.copyWith(color: c.destructive),
        border: border(Colors.transparent),
        enabledBorder: border(Colors.transparent),
        focusedBorder: border(c.foreground, 1.5),
        errorBorder: border(c.destructive),
        focusedErrorBorder: border(c.destructive, 1.5),
        disabledBorder: border(c.border),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primary,
        selectionColor: c.primary.withValues(alpha: 0.2),
        selectionHandleColor: c.primary,
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primary : c.input,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.input,
        dragHandleSize: const Size(36, 5),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.card,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: const Color(0x33000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        textStyle: text.bodyLarge,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.foreground,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: text.labelMedium?.copyWith(color: c.card),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.foreground,
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: c.foreground,
        centerTitle: apple,
        titleTextStyle: text.titleMedium,
        systemOverlayStyle: overlayStyle,
      ),
    );
  }

  /// Dark status-bar icons over the light app, transparent bars.
  static const overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  /// Native transitions per platform: the iOS slide with edge swipe-back,
  /// Android predictive back, and a quick fade for desktop browsers where a
  /// full-width slide feels heavy.
  static const _transitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.macOS: kIsWeb
          ? _FadePageTransitionsBuilder()
          : CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: _FadePageTransitionsBuilder(),
      TargetPlatform.linux: _FadePageTransitionsBuilder(),
      TargetPlatform.fuchsia: _FadePageTransitionsBuilder(),
    },
  );
}

class _FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const _FadePageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 220);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.015),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
