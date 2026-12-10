import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo/ui/pressable.dart';

void main() {
  testWidgets('Pressable shrinks and tints while held, then springs back, no ink', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: Pressable(onTap: () => taps++, radius: 16, child: const SizedBox(width: 200, height: 80)),
        ),
      ),
    );
    AnimatedScale scale() => tester.widget(find.byType(AnimatedScale));
    Color? tint() => ((tester.widget(find.byType(AnimatedContainer)) as AnimatedContainer).foregroundDecoration as BoxDecoration?)?.color;

    expect(scale().scale, 1);
    final g = await tester.startGesture(tester.getCenter(find.byType(Pressable)));
    await tester.pump(const Duration(milliseconds: 150));
    expect(scale().scale, 0.97);
    expect(tint()?.a, greaterThan(0));
    expect(find.byType(InkWell), findsNothing);

    await g.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(scale().scale, 1);
    expect(tint()?.a, 0);
  });
}
