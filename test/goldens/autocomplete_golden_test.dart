@Tags(['golden'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

const List<String> _countries = [
  'Germany',
  'Ghana',
  'Greece',
  'Grenada',
  'Guatemala',
];

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('autocomplete $name', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        overlayApp(
          ColoredBox(
            color: theme.colors.background,
            child: SizedBox.expand(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: 260,
                    child: NeoAutocomplete<String>(
                      label: 'Country',
                      hint: 'Start typing',
                      helper: 'Pick from the list',
                      focusNode: focus,
                      prefix: const Icon(NeoIcons.search),
                      optionsBuilder: (text) => _countries.where(
                        (c) =>
                            text.isNotEmpty &&
                            c.toLowerCase().startsWith(text.toLowerCase()),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          theme: theme,
          alignment: Alignment.topLeft,
        ),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'G');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/autocomplete_$name.png'),
      );
    });
  }
}
