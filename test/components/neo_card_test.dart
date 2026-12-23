import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

RenderNeoSurface _surface(WidgetTester tester) =>
    tester.renderObject<RenderNeoSurface>(
      find.descendant(
        of: find.byType(NeoCard),
        matching: find.byType(NeoSurfaceBox),
      ),
    );

const _content = SizedBox(width: 100, height: 50, child: Text('Body'));

void main() {
  final light = NeoThemeData.light();
  final c = light.colors;
  final m = light.metrics;

  group('a plain card', () {
    testWidgets('is a bordered surface with padding and room for its shadow', (
      tester,
    ) async {
      await tester.pumpWidget(testApp(const NeoCard(child: _content)));
      final surface = _surface(tester);
      expect(surface.color, c.surface);
      expect(surface.borderColor, c.border);
      expect(surface.shadowOffset, m.shadowOffset);
      // 100 × 50 + 2 × 16 padding + 2 × 3 border, plus the 6 px shadow.
      expect(surface.boxRect.size, const Size(138, 88));
      expect(tester.getSize(find.byType(NeoCard)), const Size(144, 94));
    });

    testWidgets('sets the text style and color of its content', (tester) async {
      await tester.pumpWidget(testApp(const NeoCard(child: _content)));
      final style = DefaultTextStyle.of(
        tester.element(find.text('Body')),
      ).style;
      expect(style.fontFamily, light.typography.body.fontFamily);
      expect(style.fontSize, light.typography.body.fontSize);
      expect(style.color, c.onSurface);
    });

    testWidgets('does not react to input and is not a button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(const NeoCard(semanticLabel: 'Profile', child: _content)),
      );
      expect(find.byType(NeoInteraction), findsNothing);
      expect(
        tester.getSemantics(find.byType(NeoCard)),
        matchesSemantics(label: 'Profile\nBody'),
      );
      handle.dispose();
    });
  });

  group('an interactive card', () {
    testWidgets('is a button that calls onPressed', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        testApp(NeoCard(onPressed: () => taps++, child: _content)),
      );
      await tester.tap(find.byType(NeoCard));
      expect(taps, 1);
      expect(
        tester.getSemantics(find.byType(NeoCard)),
        matchesSemantics(
          label: 'Body',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a tap on its shadow presses it', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(NeoCard(onPressed: () => taps++, child: _content)),
      );
      await tester.tapAt(
        tester.getBottomRight(find.byType(NeoCard)) - const Offset(2, 2),
      );
      expect(taps, 1);
    });

    testWidgets('long press alone makes it interactive', (tester) async {
      var longPresses = 0;
      await tester.pumpWidget(
        testApp(NeoCard(onLongPress: () => longPresses++, child: _content)),
      );
      await tester.longPress(find.byType(NeoCard));
      expect(longPresses, 1);
    });

    testWidgets('hover lifts, press moves; the size never changes', (
      tester,
    ) async {
      final controller = WidgetStatesController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        testApp(
          NeoCard(
            onPressed: () {},
            statesController: controller,
            child: _content,
          ),
        ),
      );
      final rest = tester.getSize(find.byType(NeoCard));
      final surface = _surface(tester);
      expect(surface.shadowSpace, m.shadowOffset);

      controller.value = {WidgetState.hovered};
      await tester.pump();
      expect(surface.shadowOffset, m.shadowOffset + const Offset(2, 2));
      expect(tester.getSize(find.byType(NeoCard)), rest);

      controller.value = {WidgetState.hovered, WidgetState.pressed};
      await tester.pump();
      expect(surface.pressed, isTrue);
      expect(surface.shadowOffset, m.shadowOffset);
      expect(tester.getSize(find.byType(NeoCard)), rest);
    });

    testWidgets('shows the focus ring when focused', (tester) async {
      final controller = WidgetStatesController({WidgetState.focused});
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        testApp(
          NeoCard(
            onPressed: () {},
            statesController: controller,
            child: _content,
          ),
        ),
      );
      expect(_surface(tester).focusColor, c.focus);
    });
  });

  group('style', () {
    testWidgets('the widget style beats the theme, the theme the defaults', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const NeoCard(style: NeoCardStyle(radius: 12), child: _content),
          theme: NeoThemeData.light().copyWith(
            card: const NeoCardStyle(
              radius: 4,
              backgroundColor: WidgetStatePropertyAll(Color(0xFF00FF00)),
            ),
          ),
        ),
      );
      final surface = _surface(tester);
      expect(surface.radius, 12);
      expect(surface.color, const Color(0xFF00FF00));
      expect(surface.borderWidth, m.borderWidth);
    });

    testWidgets('padding and clipBehavior reach the surface', (tester) async {
      await tester.pumpWidget(
        testApp(
          const NeoCard(
            style: NeoCardStyle(padding: EdgeInsets.zero),
            clipBehavior: Clip.antiAlias,
            child: _content,
          ),
        ),
      );
      expect(_surface(tester).clipBehavior, Clip.antiAlias);
      expect(_surface(tester).boxRect.size, const Size(106, 56));
    });
  });
}
