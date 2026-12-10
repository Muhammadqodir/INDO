import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo/core/format.dart';
import 'package:indo/core/models.dart';
import 'package:indo/l10n/app_localizations.dart';

void main() {
  test('parses money and quantities as typed', () {
    expect(parseMoney('1 250 000'), 1250000);
    expect(parseQty('6,2'), 6.2);
    expect(qty(320.0), '320');
    expect(qty(6.25), '6,25');
    expect(apiDate(DateTime(2026, 3, 5)), '2026-03-05');
  });

  test('initials', () {
    expect(initialsOf('Aziz Karimov'), 'AK');
    expect(initialsOf('  '), '?');
  });

  testWidgets('formats money in Uzbek', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('uz'),
        supportedLocales: L.supportedLocales,
        localizationsDelegates: L.localizationsDelegates,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(ctx.money(1850000000), '1 850 000 000');
    expect(ctx.moneyU(250000000), '250 000 000 so‘m');
    expect(ctx.short(1850000000), '1,85 mlrd');
    expect(ctx.short(22500000), '22,5 mln');
  });
}
