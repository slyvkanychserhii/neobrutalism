import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/main.dart';

void main() {
  testWidgets('the gallery opens every page and switches theme', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1000, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    expect(find.text('COLORS'), findsOneWidget);

    await tester.tap(find.text('PRIMITIVES'));
    await tester.pumpAndSettle();
    expect(find.text('NEOINTERACTION'), findsOneWidget);

    await tester.tap(find.text('SURFACE').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.textContaining('Taps: 1'), findsOneWidget);

    await tester.tap(find.text('BUTTONS'));
    await tester.pumpAndSettle();
    expect(find.text('VARIANTS'), findsOneWidget);
    await tester.tap(find.text('ACCENT').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Last pressed: Accent'), findsOneWidget);

    await tester.tap(find.text('CONTENT'));
    await tester.pumpAndSettle();
    expect(find.text('CARDS'), findsOneWidget);
    await tester.tap(find.textContaining('MUSIC'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Filters: Design, Music'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Remove Kyiv'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.bySemanticsLabel('Remove Kyiv'), findsNothing);

    await tester.tap(find.text('TOGGLES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Olives'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Yearly'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Plan: Yearly'), findsOneWidget);

    await tester.tap(find.text('DARK'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('LIGHT'));
    expect(NeoTheme.of(context).isDark, isTrue);
  });
}
