import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

const List<NeoTimelineItem> _items = [
  NeoTimelineItem(
    title: 'Wheel',
    subtitle: 'March 2',
    state: NeoTimelineState.done,
  ),
  NeoTimelineItem(title: 'Goals', state: NeoTimelineState.current),
  NeoTimelineItem(title: 'Week'),
];

void main() {
  testWidgets('a marker for each state, the upcoming title muted', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const NeoTimeline(items: _items)));
    expect(find.byIcon(NeoIcons.check), findsOneWidget);
    expect(find.byIcon(NeoIcons.arrowForward), findsOneWidget);
    expect(find.text('March 2'), findsOneWidget);
    final c = NeoThemeData.light().colors;
    expect(
      tester.widget<Text>(find.text('Week')).style?.color,
      c.onSurfaceMuted,
    );
    expect(
      tester.widget<Text>(find.text('Goals')).style?.color,
      c.onBackground,
    );
    // A line from each step but the last: solid from the done one.
    final lines = tester
        .widgetList<ColoredBox>(
          find.descendant(
            of: find.byType(NeoTimeline),
            matching: find.byType(ColoredBox),
          ),
        )
        .where((b) => tester.getSize(find.byWidget(b)).width == 3)
        .map((b) => b.color)
        .toList();
    expect(lines, hasLength(2));
    expect(lines.first, c.border);
    expect(lines.last, isNot(c.border));
  });

  testWidgets('the texts line up, beside the markers', (tester) async {
    await tester.pumpWidget(testApp(const NeoTimeline(items: _items)));
    final xs = [
      for (final t in ['Wheel', 'Goals', 'Week'])
        tester.getTopLeft(find.text(t)).dx,
    ];
    expect(xs.toSet(), hasLength(1));
    expect(
      tester.getTopLeft(find.text('Goals')).dy,
      greaterThan(tester.getBottomLeft(find.text('March 2')).dy),
    );
  });

  testWidgets('right to left: the arrow points left', (tester) async {
    await tester.pumpWidget(
      testApp(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: NeoTimeline(items: _items),
        ),
      ),
    );
    expect(find.byIcon(NeoIcons.arrowBack), findsOneWidget);
  });

  testWidgets('each step is read with its state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      testApp(
        const NeoTimeline(
          items: _items,
          stateLabels: {
            NeoTimelineState.done: 'готово',
            NeoTimelineState.current: 'сейчас',
            NeoTimelineState.upcoming: 'далее',
          },
        ),
      ),
    );
    final wheel = tester.getSemantics(find.text('Wheel'));
    expect(wheel.label, 'Wheel\nMarch 2');
    expect(wheel.value, 'готово');
    expect(tester.getSemantics(find.text('Goals')).value, 'сейчас');
    handle.dispose();
  });
}
