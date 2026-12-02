import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Web: opening a project or file updates the address bar, so reload,
  // back/forward and shared links land on the same page.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  // Draw behind the Android status and navigation bars, like iOS does.
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      // Errors are shown with an explicit "Try again" instead of silent retries.
      retry: (_, _) => null,
      child: const IndoApp(),
    ),
  );
}
