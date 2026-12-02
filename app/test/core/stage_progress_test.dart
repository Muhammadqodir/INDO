import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indo/core/l10n/l10n.dart';
import 'package:indo/core/ui/app_theme.dart';
import 'package:indo/features/projects/domain/project.dart';
import 'package:indo/features/projects/presentation/project_widgets.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('stage bars fill up to the current stage', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: StageProgress(status: ProjectStatus.construction),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fills = tester
        .widgetList<FractionallySizedBox>(find.byType(FractionallySizedBox))
        .map((b) => b.widthFactor)
        .toList();
    // Design, approval, construction done; finishing, ready not yet.
    expect(fills, [1, 1, 1, 0, 0]);

    final first = tester.getSize(find.byType(FractionallySizedBox).first);
    expect(first.height, 4);
    expect(first.width, greaterThan(0));
  });
}
