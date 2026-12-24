@Tags(['golden'])
library;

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
    testWidgets('steppers $name', (tester) async {
      tester.view
        ..physicalSize = const Size(560, 420)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      void none(double _) {}
      await tester.pumpWidget(
        navigatorApp(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                // The + one focused.
                NeoStepper(
                  label: 'Minutes',
                  value: 25,
                  step: 5,
                  min: 5,
                  onChanged: none,
                ),
                // At its least: − disabled.
                NeoStepper(
                  label: 'Guests',
                  value: 1,
                  min: 1,
                  max: 8,
                  format: (v) => '${v.round()} guest',
                  onChanged: none,
                ),
                const NeoStepper(label: 'Disabled', value: 3, onChanged: null),
                Row(
                  spacing: 16,
                  children: [
                    NeoStepper.compact(value: 3, min: 0, onChanged: none),
                    NeoStepper.compact(value: 0, min: 0, onChanged: none),
                    const NeoStepper.compact(value: 12, onChanged: null),
                  ],
                ),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/steppers_$name.png'),
      );
    });
  }
}
