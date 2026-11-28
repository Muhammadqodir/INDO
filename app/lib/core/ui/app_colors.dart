import 'package:flutter/material.dart';

/// Design tokens, shadcn/ui style: neutral surfaces, 1px borders,
/// one brand accent. Read them with `context.colors`.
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
  });

  static const light = AppColors(
    background: Color(0xFFF6F5F1),
    card: Color(0xFFFFFFFF),
    foreground: Color(0xFF18181B),
    muted: Color(0xFFF0EFEA),
    mutedForeground: Color(0xFF71717A),
    border: Color(0xFFE6E4DE),
    input: Color(0xFFDDDAD3),
    primary: Color(0xFF1F6B4A),
    primaryForeground: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFE6F0EA),
    secondary: Color(0xFFF0EFEA),
    destructive: Color(0xFFDC2626),
    destructiveSoft: Color(0xFFFDECEC),
    warning: Color(0xFFB45309),
    warningSoft: Color(0xFFFEF3E2),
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

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// Corner radii, shadcn `--radius` scale.
abstract final class AppRadius {
  static const sm = 6.0;
  static const md = 8.0;
  static const lg = 12.0;
  static const xl = 16.0;
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
