import 'package:flutter/material.dart';

/// Design tokens — "from blueprint to built". Drawing-sheet white, ink black
/// (the logo), concrete greys, a cool blueprint line for grids and
/// placeholders, and one hi-vis signal colour reserved for the stage a
/// project is in right now. Read them with `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.card,
    required this.foreground,
    required this.muted,
    required this.mutedForeground,
    required this.border,
    required this.input,
    required this.primary,
    required this.primaryForeground,
    required this.primarySoft,
    required this.secondary,
    required this.destructive,
    required this.destructiveSoft,
    required this.warning,
    required this.warningSoft,
    required this.signal,
    required this.signalInk,
    required this.signalSoft,
    required this.blueprint,
  });

  static const light = AppColors(
    // Sheet: pure white, the paper drawings are printed on.
    background: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    // Ink: the logo's black.
    foreground: Color(0xFF000000),
    // Concrete: fills for fields, placeholders, pressed rows.
    muted: Color(0xFFF1F2F4),
    // Graphite: secondary text (7:1 on white).
    mutedForeground: Color(0xFF5A5F67),
    border: Color(0xFFE2E4E8),
    input: Color(0xFFCDD1D7),
    primary: Color(0xFF000000),
    primaryForeground: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFF1F2F4),
    secondary: Color(0xFFF1F2F4),
    destructive: Color(0xFFD92D20),
    destructiveSoft: Color(0xFFFDEDEB),
    warning: Color(0xFFB54708),
    warningSoft: Color(0xFFFEF4E6),
    // Hi-vis: the current stage, active work. Fill only — use [signalInk]
    // for text on white.
    signal: Color(0xFFFF5A00),
    signalInk: Color(0xFFB83F00),
    signalSoft: Color(0xFFFFEDE3),
    // Blueprint line: drafting grids on placeholders.
    blueprint: Color(0xFFD8DEE8),
  );

  final Color background;
  final Color card;
  final Color foreground;
  final Color muted;
  final Color mutedForeground;
  final Color border;
  final Color input;
  final Color primary;
  final Color primaryForeground;
  final Color primarySoft;
  final Color secondary;
  final Color destructive;
  final Color destructiveSoft;
  final Color warning;
  final Color warningSoft;
  final Color signal;
  final Color signalInk;
  final Color signalSoft;
  final Color blueprint;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// Corner radii. Crisp, drawing-like corners; larger only for photo cards.
abstract final class AppRadius {
  static const sm = 6.0;
  static const md = 10.0;
  static const lg = 14.0;
  static const xl = 20.0;
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
