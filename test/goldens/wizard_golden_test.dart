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
    testWidgets('wizard $name', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 560)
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NeoWizard(
                  currentStep: 2,
                  onStepChanged: (_) {},
                  steps: const [
                    NeoWizardStep(title: 'Account', content: Text('1')),
                    NeoWizardStep(title: 'Address', content: Text('2')),
                    NeoWizardStep(
                      title: 'Payment',
                      content: NeoTextField(label: 'Card number'),
                    ),
                    NeoWizardStep(title: 'Review', content: Text('4')),
                  ],
                ),
                const SizedBox(height: 32),
                const NeoStepIndicator(
                  titles: ['Cart', 'Delivery details', 'Pay'],
                  currentStep: 0,
                ),
                const SizedBox(height: 32),
                const NeoStepIndicator(
                  titles: ['', '', '', '', ''],
                  currentStep: 5,
                ),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      // The first done marker focused.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/wizard_$name.png'),
      );
    });
  }
}
