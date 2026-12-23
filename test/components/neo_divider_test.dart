import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

Iterable<Rect> _lines(WidgetTester tester) => find
    .descendant(of: find.byType(NeoDivider), matching: find.byType(ColoredBox))
    .evaluate()
    .map((e) => tester.getRect(find.byElementPredicate((x) => x == e)));

void main() {
  final light = NeoThemeData.light();

  Widget column(Widget divider) => SizedBox(
    width: 200,
    child: Column(mainAxisSize: MainAxisSize.min, children: [divider]),
  );

  testWidgets('a thick line in the border color, centred in its space', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(column(const NeoDivider())));
    expect(tester.getSize(find.byType(NeoDivider)), const Size(200, 16));
    final line = _lines(tester).single;
    expect(line.size, const Size(200, 3));
    expect(line.center, tester.getCenter(find.byType(NeoDivider)));
    expect(
      tester.widget<ColoredBox>(find.byType(ColoredBox)).color,
      light.colors.border,
    );
  });

  testWidgets('a label sits between two lines, upper case, read as is', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(testApp(column(const NeoDivider(label: 'or'))));
    expect(find.text('OR'), findsOneWidget);
    expect(find.bySemanticsLabel('or'), findsOneWidget);
    final lines = _lines(tester).toList();
    expect(lines, hasLength(2));
    final label = tester.getRect(find.text('OR'));
    expect(lines.first.right, lessThan(label.left));
    expect(lines.last.left, greaterThan(label.right));
    handle.dispose();
  });

  testWidgets('vertical fills the height in a row', (tester) async {
    await tester.pumpWidget(
      testApp(
        const SizedBox(
          height: 40,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [Text('A'), NeoDivider.vertical(), Text('B')],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(NeoDivider)), const Size(16, 40));
    expect(_lines(tester).single.size, const Size(3, 40));
  });

  testWidgets('the widget style beats the theme', (tester) async {
    await tester.pumpWidget(
      testApp(
        column(
          const NeoDivider(style: NeoDividerStyle(color: Color(0xFFFF0000))),
        ),
        theme: NeoThemeData.light().copyWith(
          divider: const NeoDividerStyle(thickness: 1, space: 9),
        ),
      ),
    );
    expect(tester.getSize(find.byType(NeoDivider)).height, 9);
    expect(_lines(tester).single.height, 1);
    expect(
      tester.widget<ColoredBox>(find.byType(ColoredBox)).color,
      const Color(0xFFFF0000),
    );
  });
}
