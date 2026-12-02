import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indo/core/l10n/l10n.dart';
import 'package:indo/core/ui/app_colors.dart';
import 'package:indo/core/ui/app_theme.dart';
import 'package:indo/features/projects/domain/project.dart';
import 'package:indo/features/projects/presentation/project_widgets.dart';

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.light(),
  locale: const Locale('uz'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('stage marks fill from empty to solid', () {
    expect(
      [for (final s in ProjectStatus.values) s.fill],
      [0, 0.25, 0.5, 0.75, 1],
    );
    expect(ProjectStatus.approval.onPaper, isTrue);
    expect(ProjectStatus.construction.onPaper, isFalse);
  });

  testWidgets('pipeline: past in ink, current in hi-vis, future in grey', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const StagePipeline(status: ProjectStatus.construction)),
    );
    await tester.pumpAndSettle();

    const c = AppColors.light;
    final marks = tester.widgetList<StageMark>(find.byType(StageMark)).toList();
    expect(
      [for (final m in marks) m.color],
      [c.foreground, c.foreground, c.signal, c.input, c.input],
    );
    expect([for (final m in marks) m.progress], [1, 1, 1, 1, 1]);
    expect(find.text('Qurilish'), findsOneWidget);
  });

  testWidgets('overview selects a stage and clears it on second tap', (
    tester,
  ) async {
    ProjectStatus? selected;
    Future<void> pump() => tester.pumpWidget(
      _app(
        StageOverview(
          counts: const {
            ProjectStatus.design: 1,
            ProjectStatus.approval: 0,
            ProjectStatus.construction: 4,
            ProjectStatus.finishing: 2,
            ProjectStatus.ready: 3,
          },
          selected: selected,
          onSelect: (s) => selected = s,
        ),
      ),
    );
    await pump();
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.text('Qurilish'));
    expect(selected, ProjectStatus.construction);

    await pump();
    await tester.tap(find.text('Qurilish'));
    expect(selected, isNull);
  });
}
