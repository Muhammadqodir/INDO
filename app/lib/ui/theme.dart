import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tokens.dart';
import 'transitions.dart';

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.primary, primary: C.primary, onPrimary: Colors.white, surface: C.bg, onSurface: C.text, error: C.red),
    scaffoldBackgroundColor: C.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: const Color(0x0C000000),
    hoverColor: const Color(0x08000000),
  );
  final text = GoogleFonts.interTextTheme(base.textTheme).apply(bodyColor: C.text, displayColor: C.text);
  final input = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: C.border),
  );
  return base.copyWith(
    textTheme: text.copyWith(bodyMedium: text.bodyMedium?.copyWith(fontSize: 16, height: 1.4)),
    dividerColor: C.line,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      hintStyle: const TextStyle(color: C.muted2),
      border: input,
      enabledBorder: input,
      focusedBorder: input.copyWith(borderSide: const BorderSide(color: C.primary, width: 1.5)),
      errorBorder: input.copyWith(borderSide: const BorderSide(color: C.red)),
      focusedErrorBorder: input.copyWith(borderSide: const BorderSide(color: C.red, width: 1.5)),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: C.primary),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: C.primary),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: C.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: AppPageTransitionsBuilder(),
        TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
        TargetPlatform.linux: AppPageTransitionsBuilder(),
        TargetPlatform.windows: AppPageTransitionsBuilder(),
      },
    ),
    cupertinoOverrideTheme: const CupertinoThemeData(primaryColor: C.primary),
  );
}
