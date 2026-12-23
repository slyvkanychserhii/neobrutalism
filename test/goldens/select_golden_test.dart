@Tags(['golden'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

const List<NeoSelectItem<String>> _items = [
  NeoSelectItem(value: 'ua', label: 'Ukraine'),
  NeoSelectItem(value: 'de', label: 'Germany'),
  NeoSelectItem(value: 'pl', label: 'Poland', enabled: false),
  NeoSelectItem(value: 'fr', label: 'France'),
];

Widget _sheet(NeoThemeData theme) => ColoredBox(
  color: theme.colors.background,
  child: Padding(
    padding: const EdgeInsets.all(20),
    child: Wrap(
      spacing: 24,
      runSpacing: 20,
      children: [
        for (final (label, value, error, enabled) in [
          ('Empty', null, null, true),
          ('Chosen', 'de', null, true),
          ('Error', null, 'Required', true),
          ('Disabled', 'ua', null, false),
        ])
          SizedBox(
            width: 260,
            child: NeoSelect<String>(
              label: label,
              hint: 'Choose a country',
              error: error,
              value: value,
              items: _items,
              onChanged: enabled ? (_) {} : null,
            ),
          ),
      ],
    ),
  ),
);

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('selects $name', (tester) async {
      tester.view
        ..physicalSize = const Size(588, 250)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        overlayApp(_sheet(theme), theme: theme, alignment: Alignment.topLeft),
      );
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/selects_$name.png'),
      );
    });

    testWidgets('select menu $name', (tester) async {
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
      await tester.pumpWidget(
        overlayApp(
          ColoredBox(
            color: theme.colors.background,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: 260,
                child: NeoSelect<String>(
                  label: 'Country',
                  value: 'de',
                  items: _items,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
          theme: theme,
          alignment: Alignment.topLeft,
        ),
      );
      await tester.tap(find.text('Germany'));
      await tester.pumpAndSettle();
      // The keyboard moves to France: the item under it is marked.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/select_menu_$name.png'),
      );
    });
  }
}
