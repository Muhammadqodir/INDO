import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/locale_controller.dart';
import 'segmented.dart';

/// UZ / RU / EN switch. Language names are shown in their own language.
class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key});

  static const _names = {'uz': 'O‘zbekcha', 'ru': 'Русский', 'en': 'English'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);

    return AppSegmented<String>(
      value: locale.languageCode,
      options: [
        for (final l in LocaleController.supported)
          SegmentOption(l.languageCode, _names[l.languageCode]!),
      ],
      onChanged: (code) => ref
          .read(localeControllerProvider.notifier)
          .set(
            LocaleController.supported.firstWhere(
              (l) => l.languageCode == code,
            ),
          ),
    );
  }
}
