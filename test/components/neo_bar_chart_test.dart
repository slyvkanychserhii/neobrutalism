import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

Widget _chart({double? maxValue, String Function(double)? format}) => testApp(
  SizedBox(
    width: 300,
    child: NeoBarChart(
      semanticLabel: 'Tasks done',
      maxValue: maxValue,
      format: format,
      bars: const [
        NeoBar(label: 'Mo', value: 2),
        NeoBar(label: 'Tu', value: 4, highlight: true),
        NeoBar(label: 'We', value: 0),
        NeoBar(label: 'Th', value: 1.5),
      ],
    ),
  ),
);

List<Container> _bars(WidgetTester tester) => tester
    .widgetList<Container>(
      find.descendant(
        of: find.byType(NeoBarChart),
        matching: find.byType(Container),
      ),
    )
    .where((c) => c.decoration != null)
    .toList();

double _height(WidgetTester tester, int i) => tester
    .getSize(
      find
          .descendant(
            of: find.byType(NeoBarChart),
            matching: find.byWidget(_bars(tester)[i]),
          )
          .first,
    )
    .height;

void main() {
  testWidgets('bars in proportion; the greatest fills the room', (
    tester,
  ) async {
    await tester.pumpWidget(_chart());
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1.5'), findsOneWidget);
    expect(find.text('Tu'), findsOneWidget);
    final tu = _height(tester, 1);
    expect(_height(tester, 0), moreOrLessEquals(tu / 2));
    expect(_height(tester, 3), moreOrLessEquals(tu * 0.375));
    // Zero still shows as a thin bar.
    expect(_height(tester, 2), 3);
    // The chart is its height.
    expect(tester.getSize(find.byType(NeoBarChart)).height, 180);
  });

  testWidgets('maxValue sets the top', (tester) async {
    await tester.pumpWidget(_chart());
    final full = _height(tester, 1);
    await tester.pumpWidget(_chart(maxValue: 8));
    expect(_height(tester, 1), moreOrLessEquals(full / 2));
  });

  testWidgets('the highlighted bar is in the accent', (tester) async {
    await tester.pumpWidget(_chart());
    final c = NeoThemeData.light().colors;
    final colors = [
      for (final bar in _bars(tester)) (bar.decoration! as BoxDecoration).color,
    ];
    expect(colors, [c.primary, c.accent, c.primary, c.primary]);
  });

  testWidgets('a format of its own', (tester) async {
    await tester.pumpWidget(_chart(format: (v) => '${v}h'));
    expect(find.text('4.0h'), findsOneWidget);
  });

  testWidgets('read as the chart, then each bar with its value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_chart());
    expect(find.bySemanticsLabel('Tasks done'), findsOneWidget);
    expect(find.bySemanticsLabel('Mo: 2'), findsOneWidget);
    expect(find.bySemanticsLabel('Th: 1.5'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('no overflow at any height or text scale', (tester) async {
    for (final scale in [1.0, 1.15, 1.3, 2.0]) {
      for (final height in [60.0, 97.3, 155.0, 180.0, 233.7]) {
        await tester.pumpWidget(
          testApp(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SizedBox(
                width: 263,
                child: NeoBarChart(
                  height: height,
                  bars: const [
                    NeoBar(label: 'Mo', value: 3),
                    NeoBar(label: 'Tu', value: 6, highlight: true),
                    NeoBar(label: 'We', value: 0),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: '$scale $height');
      }
    }
  });
}
