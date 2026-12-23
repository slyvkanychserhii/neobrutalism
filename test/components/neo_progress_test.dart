import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

final NeoThemeData _light = NeoThemeData.light();
final NeoColors _c = _light.colors;

Widget _wide(Widget child, {bool still = false}) =>
    testApp(SizedBox(width: 206, child: child), disableAnimations: still);

/// The filled part of the bar.
Rect _fill(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find.byType(NeoProgressBar),
        matching: find.byType(ColoredBox),
      )
      .first,
);

List<Color?> _squares(WidgetTester tester, Type of) => [
  for (final c in tester.widgetList<Container>(
    find.descendant(of: find.byType(of), matching: find.byType(Container)),
  ))
    (c.decoration! as BoxDecoration).color,
];

void main() {
  testWidgets('a bar fills from the start by its value', (tester) async {
    await tester.pumpWidget(
      _wide(const NeoProgressBar(value: 0.25, semanticLabel: 'Upload')),
    );
    final bar = tester.getRect(find.byType(NeoProgressBar));
    expect(bar.height, 16);
    // Inside the 3 wide border: a quarter of 200.
    final fill = _fill(tester);
    expect(fill.width, 50);
    expect(fill.left, bar.left + 3);
    final decoration =
        tester
                .widget<Container>(
                  find.descendant(
                    of: find.byType(NeoProgressBar),
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;
    expect(decoration.color, _c.surface);
  });

  testWidgets('values out of range are clamped', (tester) async {
    await tester.pumpWidget(
      _wide(const NeoProgressBar(value: 3, semanticLabel: 'Upload')),
    );
    expect(_fill(tester).width, 200);
  });

  testWidgets('right to left, it fills from the right', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: NeoTheme(
            data: _light,
            child: const Center(
              child: SizedBox(
                width: 206,
                child: NeoProgressBar(value: 0.5, semanticLabel: 'U'),
              ),
            ),
          ),
        ),
      ),
    );
    final bar = tester.getRect(find.byType(NeoProgressBar));
    expect(_fill(tester).right, bar.right - 3);
  });

  testWidgets('indeterminate: a third slides along; still without '
      'animations', (tester) async {
    await tester.pumpWidget(
      _wide(const NeoProgressBar(value: null, semanticLabel: 'Loading')),
    );
    final first = _fill(tester);
    expect(first.width, closeTo(200 / 3, .01));
    await tester.pump(const Duration(milliseconds: 500));
    expect(_fill(tester).left, isNot(first.left));

    await tester.pumpWidget(
      _wide(
        const NeoProgressBar(value: null, semanticLabel: 'Loading'),
        still: true,
      ),
    );
    final rest = _fill(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(_fill(tester), rest);
    // In the middle.
    final bar = tester.getRect(find.byType(NeoProgressBar));
    expect(rest.center.dx, closeTo(bar.center.dx, .01));
  });

  testWidgets('a bar is read with its percentage', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _wide(const NeoProgressBar(value: 0.4, semanticLabel: 'Upload')),
    );
    expect(
      tester.getSemantics(find.byType(NeoProgressBar)),
      matchesSemantics(label: 'Upload', value: '40%'),
    );
    handle.dispose();
  });

  testWidgets('steps: done, current and upcoming', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _wide(
        const NeoStepsProgress(total: 4, current: 1, semanticLabel: 'Setup'),
      ),
    );
    expect(_squares(tester, NeoStepsProgress), [
      _c.inverse,
      _c.primary,
      _c.surface,
      _c.surface,
    ]);
    // Four steps 4 apart share 206.
    final steps = find.descendant(
      of: find.byType(NeoStepsProgress),
      matching: find.byType(Container),
    );
    expect(tester.getSize(steps.first), const Size((206 - 12) / 4, 12));
    expect(
      tester.getSemantics(find.byType(NeoStepsProgress)),
      matchesSemantics(label: 'Setup', value: 'step 2 of 4'),
    );
    handle.dispose();
  });

  testWidgets('a spinner lights its squares in turn; the middle one '
      'without animations', (tester) async {
    await tester.pumpWidget(
      testApp(const NeoSpinner(semanticLabel: 'Loading')),
    );
    expect(_squares(tester, NeoSpinner), [_c.accent, _c.surface, _c.surface]);
    await tester.pump(const Duration(milliseconds: 350));
    expect(_squares(tester, NeoSpinner), [_c.surface, _c.accent, _c.surface]);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_squares(tester, NeoSpinner), [_c.surface, _c.surface, _c.accent]);
    expect(tester.getSize(find.byType(NeoSpinner)), const Size(14 * 3 + 8, 14));

    await tester.pumpWidget(
      testApp(
        const NeoSpinner(semanticLabel: 'Loading'),
        disableAnimations: true,
      ),
    );
    expect(_squares(tester, NeoSpinner), [_c.surface, _c.accent, _c.surface]);
  });

  testWidgets('the style beats the theme', (tester) async {
    await tester.pumpWidget(
      testApp(
        const SizedBox(
          width: 100,
          child: NeoProgressBar(
            value: 0.5,
            semanticLabel: 'U',
            style: NeoProgressStyle(height: 30),
          ),
        ),
        theme: NeoThemeData.light(
          progress: const NeoProgressStyle(
            height: 50,
            fillColor: Color(0xFFFF0000),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(NeoProgressBar)).height, 30);
    expect(
      tester
          .widget<ColoredBox>(
            find
                .descendant(
                  of: find.byType(NeoProgressBar),
                  matching: find.byType(ColoredBox),
                )
                .first,
          )
          .color,
      const Color(0xFFFF0000),
    );
  });
}
