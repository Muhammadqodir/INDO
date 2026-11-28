import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/preferences.dart';

final localeControllerProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

/// App language. Uzbek is the default; the choice is remembered on device.
class LocaleController extends Notifier<Locale> {
  static const _key = 'indo.locale';
  static const supported = [Locale('uz'), Locale('ru'), Locale('en')];

  @override
  Locale build() {
    final saved = ref.read(sharedPreferencesProvider).getString(_key);
    return supported.firstWhere(
      (l) => l.languageCode == saved,
      orElse: () => supported.first,
    );
  }

  Future<void> set(Locale locale) async {
    state = locale;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_key, locale.languageCode);
  }
}
