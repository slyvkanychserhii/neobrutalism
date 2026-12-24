import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

NeoSurface _surface(WidgetTester tester, [int i = 0]) =>
    tester.widget<NeoSurface>(
      find
          .descendant(
            of: find.byType(NeoPickerField).at(i),
            matching: find.byType(NeoSurface),
          )
          .first,
    );

Widget _fields({
  NeoPickerPresentation presentation = NeoPickerPresentation.sheet,
}) => Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
    children: [
      NeoDateField(
        label: 'Deadline',
        value: DateTime(2026, 3, 5),
        presentation: presentation,
        onChanged: (_) {},
      ),
      NeoTimeField(
        label: 'Wake up',
        value: const NeoTimeOfDay(hour: 7),
        onChanged: (_) {},
      ),
      const NeoDateField(label: 'Disabled', value: null, onChanged: null),
    ],
  ),
);

void main() {
  testWidgets('a tap focuses the box: the ring shows, also after the '
      'picker closes', (tester) async {
    await tester.pumpWidget(navigatorApp(_fields()));
    expect(_surface(tester).focused, isFalse);
    await tester.tap(find.text('March 5, 2026'));
    await tester.pumpAndSettle();
    // Open: the box keeps its ring under the sheet.
    expect(find.byType(NeoCalendar), findsOneWidget);
    expect(_surface(tester).focused, isTrue);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoCalendar), findsNothing);
    expect(_surface(tester).focused, isTrue);
    expect(_surface(tester, 1).focused, isFalse);
  });

  testWidgets('in a dropdown too, and the press does not sink a focused '
      'box', (tester) async {
    await tester.pumpWidget(
      navigatorApp(_fields(presentation: NeoPickerPresentation.dropdown)),
    );
    await tester.tap(find.text('March 5, 2026'));
    await tester.pumpAndSettle();
    expect(_surface(tester).focused, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_surface(tester).focused, isTrue);
    final press = await tester.startGesture(
      tester.getCenter(find.text('March 5, 2026')),
    );
    await tester.pump();
    expect(_surface(tester).pressed, isFalse);
    await press.cancel();
  });

  testWidgets('an unfocused box sinks while pressed', (tester) async {
    await tester.pumpWidget(navigatorApp(_fields()));
    final press = await tester.startGesture(
      tester.getCenter(find.text('07:00')),
    );
    await tester.pump();
    expect(_surface(tester, 1).pressed, isTrue);
    await press.cancel();
  });

  testWidgets('Tab brings the ring; a disabled box takes no focus', (
    tester,
  ) async {
    await tester.pumpWidget(navigatorApp(_fields()));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_surface(tester).focused, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_surface(tester).focused, isFalse);
    expect(_surface(tester, 1).focused, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_surface(tester, 2).focused, isFalse);
    // Enter opens the picker.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(ListWheelScrollView), findsWidgets);
  });

  testWidgets('a focus node of its own can be given', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      navigatorApp(
        Center(
          child: NeoTimeField(
            label: 'Wake up',
            value: const NeoTimeOfDay(hour: 7),
            focusNode: node,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    node.requestFocus();
    await tester.pump();
    expect(_surface(tester).focused, isTrue);
  });
}
