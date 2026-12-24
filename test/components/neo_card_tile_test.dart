import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

Widget _tile({
  VoidCallback? onPressed,
  Widget? trailing,
  String? semanticLabel,
  TextDirection direction = TextDirection.ltr,
}) => navigatorApp(
  Directionality(
    textDirection: direction,
    child: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: 320,
        child: NeoCardTile(
          title: 'Morning run',
          subtitle: '5 km',
          leading: const Text('01'),
          trailing: trailing,
          onPressed: onPressed,
          semanticLabel: semanticLabel,
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('leading block, title in capitals, subtitle', (tester) async {
    await tester.pumpWidget(_tile());
    expect(find.text('01'), findsOneWidget);
    expect(find.text('MORNING RUN'), findsOneWidget);
    expect(find.text('5 km'), findsOneWidget);
    final code = tester.getRect(find.text('01'));
    final title = tester.getRect(find.text('MORNING RUN'));
    expect(code.right, lessThan(title.left));
    final c = NeoThemeData.light().colors;
    expect(tester.widget<Text>(find.text('01')).style, isNull);
    expect(
      DefaultTextStyle.of(tester.element(find.text('01'))).style.color,
      c.onPrimary,
    );
  });

  testWidgets('flat with no shadow and no arrow unless pressable', (
    tester,
  ) async {
    await tester.pumpWidget(_tile());
    expect(find.byIcon(NeoIcons.arrowForward), findsNothing);
    expect(
      tester.widget<NeoSurface>(find.byType(NeoSurface)).shadowOffset,
      Offset.zero,
    );
    await tester.pumpWidget(_tile(onPressed: () {}));
    expect(find.byIcon(NeoIcons.arrowForward), findsOneWidget);
    expect(
      tester.widget<NeoSurface>(find.byType(NeoSurface)).shadowOffset,
      NeoThemeData.light().metrics.shadowOffset,
    );
  });

  testWidgets('the whole tile is a button, from the keyboard too', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(_tile(onPressed: () => taps++));
    await tester.tap(find.text('5 km'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 200));
    expect(taps, 2);
  });

  testWidgets("trailing takes the arrow's place", (tester) async {
    await tester.pumpWidget(
      _tile(onPressed: () {}, trailing: const Text('NEW')),
    );
    expect(find.byIcon(NeoIcons.arrowForward), findsNothing);
    expect(find.text('NEW'), findsOneWidget);
  });

  testWidgets('right to left: blocks swap and the arrow turns', (tester) async {
    await tester.pumpWidget(
      _tile(onPressed: () {}, direction: TextDirection.rtl),
    );
    expect(find.byIcon(NeoIcons.arrowBack), findsOneWidget);
    expect(
      tester.getRect(find.text('01')).left,
      greaterThan(tester.getRect(find.text('MORNING RUN')).right),
    );
  });

  testWidgets('read as one button with its texts, or its label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_tile(onPressed: () {}));
    final data = tester
        .getSemantics(find.text('MORNING RUN'))
        .getSemanticsData();
    expect(data.label, contains('MORNING RUN'));
    expect(data.label, contains('5 km'));
    expect(data.flagsCollection.isButton, isTrue);
    await tester.pumpWidget(
      _tile(onPressed: () {}, semanticLabel: 'Morning run, 5 km'),
    );
    expect(find.bySemanticsLabel('Morning run, 5 km'), findsOneWidget);
    handle.dispose();
  });
}
