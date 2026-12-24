import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

Widget _indicator(int current, {List<String>? titles}) => testApp(
  SizedBox(
    width: 360,
    child: NeoStepIndicator(
      titles: titles ?? const ['Cart', 'Delivery', 'Pay', 'Done'],
      currentStep: current,
    ),
  ),
);

void main() {
  testWidgets('done steps checked, the current and next numbered', (
    tester,
  ) async {
    await tester.pumpWidget(_indicator(2));
    expect(find.byIcon(NeoIcons.check), findsNWidgets(2));
    expect(find.text('1'), findsNothing);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.byType(NeoSurface), findsOneWidget);
    final c = NeoThemeData.light().colors;
    expect(
      tester.widget<Text>(find.text('Done')).style?.color,
      c.onSurfaceMuted,
    );
    expect(tester.widget<Text>(find.text('Pay')).style?.color, c.onBackground);
  });

  testWidgets('all done at the length', (tester) async {
    await tester.pumpWidget(_indicator(4));
    expect(find.byIcon(NeoIcons.check), findsNWidgets(4));
  });

  testWidgets('markers and titles centered in equal shares', (tester) async {
    await tester.pumpWidget(_indicator(0));
    final left = tester.getTopLeft(find.byType(NeoStepIndicator)).dx;
    final xs = [
      for (final t in ['Cart', 'Delivery', 'Pay', 'Done'])
        tester.getCenter(find.text(t)).dx - left,
    ];
    expect(xs[0], moreOrLessEquals(45, epsilon: 1));
    expect(xs[1] - xs[0], moreOrLessEquals(90, epsilon: 1));
    expect(xs[3] - xs[2], moreOrLessEquals(90, epsilon: 1));
    // The markers' bodies line up, whatever their shadow.
    final two = tester.getCenter(find.text('2')) - Offset(left, 0);
    expect(two.dx, moreOrLessEquals(xs[1], epsilon: 1));
  });

  testWidgets('read as step N of M, its title and state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_indicator(1));
    final first = tester
        .getSemantics(find.bySemanticsLabel('Step 1 of 4, Cart'))
        .getSemanticsData();
    expect(first.value, 'done');
    final second = tester
        .getSemantics(find.bySemanticsLabel('Step 2 of 4, Delivery'))
        .getSemanticsData();
    expect(second.value, 'current');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Step 2 of 4, Delivery')),
      matchesSemantics(
        label: 'Step 2 of 4, Delivery',
        value: 'current',
        isSelected: true,
        hasSelectedState: true,
      ),
    );
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Step 4 of 4, Done'))
          .getSemanticsData()
          .value,
      'upcoming',
    );
    handle.dispose();
  });

  testWidgets('long titles take two lines and an ellipsis', (tester) async {
    await tester.pumpWidget(
      _indicator(0, titles: const ['A very long title for a step', 'B']),
    );
    final text = tester.widget<Text>(find.text('A very long title for a step'));
    expect(text.maxLines, 2);
    expect(tester.takeException(), isNull);
  });
}
