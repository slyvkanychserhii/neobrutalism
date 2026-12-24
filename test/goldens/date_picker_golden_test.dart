@Tags(['golden'])
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('date picker $name', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(
        navigatorApp(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Today framed, the chosen day lime, a hovered day
                // framed, the days past the last one disabled, and a
                // focused day.
                Expanded(
                  child: NeoCalendar(
                    today: DateTime(2026, 3, 10),
                    value: DateTime(2026, 3, 18),
                    lastDate: DateTime(2026, 3, 27),
                    onChanged: (_) {},
                  ),
                ),
                const SizedBox(width: 32),
                Expanded(
                  child: NeoCalendar(
                    today: DateTime(2026, 3, 10),
                    value: null,
                    labels: const NeoCalendarLabels(
                      firstDayOfWeek: DateTime.sunday,
                    ),
                    onChanged: (_) {},
                  ),
                ),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('5').first));
      await tester.pump();
      // The left calendar's back button, then its days: the chosen one.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      // A day back.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/date_picker_$name.png'),
      );
    });
  }
}
