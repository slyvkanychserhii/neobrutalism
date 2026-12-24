@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('time picker $name', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        navigatorApp(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                NeoTimeField(
                  label: 'Wake up',
                  value: const NeoTimeOfDay(hour: 7, minute: 30),
                  onChanged: (_) {},
                ),
                const SizedBox(height: 16),
                NeoDurationField(
                  label: 'Timer',
                  value: const Duration(minutes: 25),
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      await tester.tap(find.byType(NeoPickerField).last);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/time_picker_$name.png'),
      );
    });
  }
}
