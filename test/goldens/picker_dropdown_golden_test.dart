@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

const NeoPickerPresentation _dropdown = NeoPickerPresentation.dropdown;

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    for (final (kind, label) in [('date', 'Deadline'), ('time', 'Timer')]) {
      testWidgets('picker dropdown $kind $name', (tester) async {
        tester.view
          ..physicalSize = const Size(400, 560)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          navigatorApp(
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (kind == 'date')
                    NeoDateField(
                      label: label,
                      presentation: _dropdown,
                      value: DateTime(2026, 3, 18),
                      onChanged: (_) {},
                    )
                  else
                    NeoDurationField(
                      label: label,
                      presentation: _dropdown,
                      value: const Duration(minutes: 25),
                      units: const {NeoTimeUnit.minutes, NeoTimeUnit.seconds},
                      onChanged: (_) {},
                    ),
                  const SizedBox(height: 16),
                  const NeoTextField(label: 'Notes'),
                ],
              ),
            ),
            theme: theme,
          ),
        );
        await tester.tap(find.byType(NeoPickerField));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(WidgetsApp),
          matchesGoldenFile('goldens/picker_dropdown_${kind}_$name.png'),
        );
      });
    }
  }
}
