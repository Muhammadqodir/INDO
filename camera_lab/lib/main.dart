import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import 'lab_controller.dart';
import 'screens/cameras_screen.dart';
import 'screens/setup_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  final lab = await LabController.load();
  runApp(CameraLabApp(lab: lab));
}

/// INDO palette: white sheet, ink black, concrete greys, one hi-vis signal.
abstract final class Palette {
  static const ink = Color(0xFF000000);
  static const muted = Color(0xFFF1F2F4);
  static const mutedText = Color(0xFF5A5F67);
  static const border = Color(0xFFE2E4E8);
  static const signal = Color(0xFFFF5A00);
  static const online = Color(0xFF12B76A);
  static const danger = Color(0xFFD92D20);
}

class CameraLabApp extends StatelessWidget {
  const CameraLabApp({super.key, required this.lab});
  final LabController lab;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: Palette.ink)
        .copyWith(primary: Palette.ink, onPrimary: Colors.white, surface: Colors.white, error: Palette.danger);
    return MaterialApp(
      title: 'INDO Camera Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(backgroundColor: Colors.white, surfaceTintColor: Colors.white),
        dividerTheme: const DividerThemeData(color: Palette.border, space: 1),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Palette.muted,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
      home: ListenableBuilder(
        listenable: lab,
        builder: (context, _) => lab.connected ? CamerasScreen(lab: lab) : SetupScreen(lab: lab),
      ),
    );
  }
}

void showMessage(BuildContext context, Object message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('$message'),
        backgroundColor: error ? Palette.danger : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
}

/// Centres page content on wide windows (macOS / iPad).
class Constrained extends StatelessWidget {
  const Constrained({super.key, required this.child, this.maxWidth = 720});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
