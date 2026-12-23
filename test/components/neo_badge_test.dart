import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

RenderNeoSurface _surface(WidgetTester tester) =>
    tester.renderObject<RenderNeoSurface>(
      find.descendant(
        of: find.byType(NeoBadge),
        matching: find.byType(NeoSurfaceBox),
      ),
    );

Rect _badgeRect(WidgetTester tester) => tester.getRect(
  find.descendant(
    of: find.byType(NeoBadge),
    matching: find.byType(NeoSurfaceBox),
  ),
);

const _icon = SizedBox(key: Key('child'), width: 24, height: 24);

void main() {
  final light = NeoThemeData.light();
  final c = light.colors;
  final m = light.metrics;

  group('content', () {
    testWidgets('a label in upper case, read as written', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(testApp(const NeoBadge(label: 'New')));
      expect(find.text('NEW'), findsOneWidget);
      expect(find.bySemanticsLabel('New'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a count, capped at max', (tester) async {
      await tester.pumpWidget(testApp(const NeoBadge(count: 7)));
      expect(find.text('7'), findsOneWidget);
      await tester.pumpWidget(testApp(const NeoBadge(count: 120)));
      expect(find.text('99+'), findsOneWidget);
      await tester.pumpWidget(testApp(const NeoBadge(count: 12, max: 9)));
      expect(find.text('9+'), findsOneWidget);
    });

    testWidgets('a count of 0 or less hides the badge, not the child', (
      tester,
    ) async {
      await tester.pumpWidget(testApp(const NeoBadge(count: 0)));
      expect(find.byType(NeoSurfaceBox), findsNothing);
      await tester.pumpWidget(testApp(const NeoBadge(count: -1, child: _icon)));
      expect(find.byType(NeoSurfaceBox), findsNothing);
      expect(find.byKey(const Key('child')), findsOneWidget);
    });

    testWidgets('without text it is a dot', (tester) async {
      await tester.pumpWidget(testApp(const NeoBadge()));
      expect(_badgeRect(tester).size, const Size.square(12));
    });

    testWidgets('text badges are at least 22 px square', (tester) async {
      await tester.pumpWidget(testApp(const NeoBadge(count: 1)));
      final size = _badgeRect(tester).size;
      expect(size.height, 22);
      expect(size.width, 22);
    });

    testWidgets('semanticLabel replaces the shown text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(const NeoBadge(count: 3, semanticLabel: '3 unread')),
      );
      expect(find.bySemanticsLabel('3 unread'), findsOneWidget);
      expect(find.bySemanticsLabel('3'), findsNothing);
      handle.dispose();
    });

    test('takes label or count, not both', () {
      expect(() => NeoBadge(label: 'A', count: 1), throwsAssertionError);
    });
  });

  group('look', () {
    testWidgets('variants follow the buttons; thin border, no shadow', (
      tester,
    ) async {
      for (final (badge, fill) in [
        (const NeoBadge(label: 'A'), c.primary),
        (const NeoBadge.secondary(label: 'A'), c.surface),
        (const NeoBadge.accent(label: 'A'), c.accent),
        (const NeoBadge.danger(label: 'A'), c.danger),
      ]) {
        await tester.pumpWidget(testApp(badge));
        final surface = _surface(tester);
        expect(surface.color, fill);
        expect(surface.borderWidth, m.borderWidthThin);
        expect(surface.shadowOffset, Offset.zero);
      }
    });

    testWidgets('the theme style applies to every variant; style wins', (
      tester,
    ) async {
      final theme = NeoThemeData.light().copyWith(
        badge: const NeoBadgeStyle(radius: 11, borderWidth: 1),
      );
      await tester.pumpWidget(
        testApp(const NeoBadge.danger(label: 'A'), theme: theme),
      );
      expect(_surface(tester).radius, 11);
      expect(_surface(tester).color, c.danger);
      await tester.pumpWidget(
        testApp(
          const NeoBadge(label: 'A', style: NeoBadgeStyle(radius: 2)),
          theme: theme,
        ),
      );
      expect(_surface(tester).radius, 2);
      expect(_surface(tester).borderWidth, 1);
    });
  });

  group('on a child', () {
    testWidgets(
      'sits centred on the top-end corner; the child keeps its size',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            const NeoBadge(
              count: 3,
              style: NeoBadgeStyle(offset: Offset.zero),
              child: _icon,
            ),
          ),
        );
        final child = tester.getRect(find.byKey(const Key('child')));
        expect(tester.getSize(find.byType(NeoBadge)), child.size);
        expect(_badgeRect(tester).center, child.topRight);
      },
    );

    testWidgets('offset moves it toward the end and down', (tester) async {
      await tester.pumpWidget(
        testApp(
          const NeoBadge(
            count: 3,
            style: NeoBadgeStyle(offset: Offset(-4, 3)),
            child: _icon,
          ),
        ),
      );
      final child = tester.getRect(find.byKey(const Key('child')));
      expect(_badgeRect(tester).center, child.topRight + const Offset(-4, 3));
    });

    testWidgets('right to left: on the top-left corner', (tester) async {
      await tester.pumpWidget(
        testApp(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: NeoBadge(
              count: 3,
              style: NeoBadgeStyle(offset: Offset.zero),
              child: _icon,
            ),
          ),
        ),
      );
      final child = tester.getRect(find.byKey(const Key('child')));
      expect(_badgeRect(tester).center, child.topLeft);
    });
  });
}
