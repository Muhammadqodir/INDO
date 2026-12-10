import 'package:flutter/widgets.dart';

/// Design tokens from the approved mobile design (zinc palette, Inter).
abstract final class C {
  static const bg = Color(0xFFFAFAFA);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFE4E4E7);
  static const line = Color(0xFFF4F4F5);
  static const subtle = Color(0xFFF4F4F5);
  static const text = Color(0xFF09090B);
  static const primary = Color(0xFF18181B);
  static const muted = Color(0xFF71717A);
  static const muted2 = Color(0xFFA1A1AA);
  static const grey = Color(0xFFD4D4D8);
  static const zinc600 = Color(0xFF52525B);
  static const zinc700 = Color(0xFF3F3F46);
  static const blue = Color(0xFF2563EB);
  static const blueBg = Color(0xFFEFF6FF);
  static const blueBorder = Color(0xFFBFDBFE);
  static const blueText = Color(0xFF1D4ED8);
  static const orange = Color(0xFFC2410C);
  static const orangeBg = Color(0xFFFFF7ED);
  static const orangeBorder = Color(0xFFFED7AA);
  static const orangeBar = Color(0xFFFB923C);
  static const green = Color(0xFF15803D);
  static const greenBg = Color(0xFFF0FDF4);
  static const greenBorder = Color(0xFFBBF7D0);
  static const greenDot = Color(0xFF16A34A);
  static const red = Color(0xFFDC2626);
  static const scrim = Color(0x7309090B);
}

/// Width from which the app uses the desktop layout (sidebar, wider grids).
const kWide = 1000.0;

/// Max content width on wide screens.
const kContentMax = 1080.0;

extension Responsive on BuildContext {
  bool get isWide => MediaQuery.sizeOf(this).width >= kWide;
}
