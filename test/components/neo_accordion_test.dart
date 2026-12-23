import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';
import '../helpers/navigator_app.dart';

final NeoThemeData _light = NeoThemeData.light();
final NeoColors _c = _light.colors;

Widget _app(Widget child, {bool still = false}) =>
    testApp(SizedBox(width: 360, child: child), disableAnimations: still);

Color _header(WidgetTester tester) => tester
    .widget<ColoredBox>(
      find
          .descendant(
            of: find.byType(NeoInteraction),
            matching: find.byType(ColoredBox),
          )
          .first,
    )
    .color;

void main() {
  testWidgets('closed: the header alone, title in capitals', (tester) async {
    await tester.pumpWidget(
      _app(
        const NeoAccordion(
          title: 'Shipping',
          subtitle: 'Two to five days',
          child: Text('We ship worldwide.'),
        ),
      ),
    );
    expect(find.text('SHIPPING'), findsOneWidget);
    expect(find.text('Two to five days'), findsOneWidget);
    expect(find.text('We ship worldwide.'), findsNothing);
    expect(_header(tester), _c.surface);
    expect(
      tester.widget<Text>(find.text('SHIPPING')).style?.color,
      _c.onSurface,
    );
  });

  testWidgets('a tap opens it: the accent header, the content slides out, '
      'the chevron turns', (tester) async {
    final changes = <bool>[];
    await tester.pumpWidget(
      _app(
        NeoAccordion(
          title: 'Shipping',
          onExpansionChanged: changes.add,
          child: const Text('We ship worldwide.'),
        ),
      ),
    );
    final closed = tester.getSize(find.byType(NeoAccordion)).height;
    await tester.tap(find.text('SHIPPING'));
    await tester.pump();
    expect(changes, [true]);
    expect(_header(tester), _c.accent);
    expect(
      tester.widget<Text>(find.text('SHIPPING')).style?.color,
      _c.onAccent,
    );
    // Halfway, it is growing.
    await tester.pump(const Duration(milliseconds: 100));
    final halfway = tester.getSize(find.byType(NeoAccordion)).height;
    expect(halfway, greaterThan(closed));
    await tester.pumpAndSettle();
    expect(find.text('We ship worldwide.'), findsOneWidget);
    expect(
      tester.getSize(find.byType(NeoAccordion)).height,
      greaterThan(halfway),
    );
    expect(
      tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
      0.5,
    );
    await tester.tap(find.text('SHIPPING'));
    await tester.pumpAndSettle();
    expect(changes, [true, false]);
    expect(find.text('We ship worldwide.'), findsNothing);
    expect(tester.getSize(find.byType(NeoAccordion)).height, closed);
  });

  testWidgets('initially expanded; no animation when animations are off', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const NeoAccordion(
          title: 'FAQ',
          initiallyExpanded: true,
          child: Text('Answers'),
        ),
        still: true,
      ),
    );
    expect(find.text('Answers'), findsOneWidget);
    await tester.tap(find.text('FAQ'));
    await tester.pump();
    expect(find.text('Answers'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('disabled: it does not toggle', (tester) async {
    await tester.pumpWidget(
      _app(
        const NeoAccordion(
          title: 'Locked',
          enabled: false,
          child: Text('Secret'),
        ),
      ),
    );
    await tester.tap(find.text('LOCKED'));
    await tester.pumpAndSettle();
    expect(find.text('Secret'), findsNothing);
    expect(_header(tester), _c.disabled);
  });

  testWidgets('the header is read as a button that is expanded or not', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const NeoAccordion(
          title: 'Shipping',
          subtitle: 'Fast',
          child: Text('Body'),
        ),
      ),
    );
    final header = find.byType(NeoInteraction);
    expect(
      tester.getSemantics(header),
      matchesSemantics(
        label: 'Shipping\nFast',
        isButton: true,
        hasExpandedState: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(header),
      matchesSemantics(
        label: 'Shipping\nFast',
        isButton: true,
        hasExpandedState: true,
        isExpanded: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('Tab focuses the header, Space opens it; the ring inside '
      'takes the text color when open', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        const Center(
          child: SizedBox(
            width: 360,
            child: NeoAccordion(title: 'FAQ', child: Text('Answers')),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump();
    Finder ring() => find.descendant(
      of: find.byType(NeoInteraction),
      matching: find.byType(DecoratedBox),
    );
    expect(ring(), findsOneWidget);
    BoxDecoration decoration() =>
        tester.widget<DecoratedBox>(ring()).decoration as BoxDecoration;
    expect((decoration().border! as Border).top.color, _c.focus);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('Answers'), findsOneWidget);
    expect((decoration().border! as Border).top.color, _c.onAccent);
  });

  testWidgets('the style beats the theme', (tester) async {
    await tester.pumpWidget(
      testApp(
        const SizedBox(
          width: 360,
          child: NeoAccordion(
            title: 'A',
            style: NeoAccordionStyle(headerMinHeight: 70),
            child: Text('B'),
          ),
        ),
        theme: NeoThemeData.light(
          accordion: const NeoAccordionStyle(
            headerMinHeight: 90,
            uppercase: false,
          ),
        ),
      ),
    );
    expect(find.text('A'), findsOneWidget);
    // The header and the 3 wide border around it.
    expect(tester.getSize(find.byType(NeoAccordion)).height, 70 + 6);
  });
}
