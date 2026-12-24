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
    testWidgets('data $name', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 900)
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
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24,
              children: [
                NeoTable(
                  columns: const [
                    NeoTableColumn(label: 'Task', flex: 1.4),
                    NeoTableColumn(label: 'Area'),
                    NeoTableColumn(label: 'Min', numeric: true),
                  ],
                  rows: [
                    NeoTableRow.text(const ['Write the report', 'Work', '90']),
                    NeoTableRow.text(const ['Run', 'Health', '45']),
                    NeoTableRow.text(const ['Call mum', 'Family', '15']),
                  ],
                  sortColumn: 2,
                  sortAscending: false,
                  onSort: (_, {required ascending}) {},
                ),
                const NeoBarChart(
                  semanticLabel: 'Tasks done',
                  bars: [
                    NeoBar(label: 'Mo', value: 3),
                    NeoBar(label: 'Tu', value: 5),
                    NeoBar(label: 'We', value: 2),
                    NeoBar(label: 'Th', value: 6, highlight: true),
                    NeoBar(label: 'Fr', value: 0),
                    NeoBar(label: 'Sa', value: 4.5),
                    NeoBar(label: 'Su', value: 1),
                  ],
                ),
                const NeoTimeline(
                  items: [
                    NeoTimelineItem(
                      title: 'Wheel of life',
                      subtitle: 'March 2',
                      state: NeoTimelineState.done,
                    ),
                    NeoTimelineItem(
                      title: 'Goals for the year',
                      subtitle: 'Three at most',
                      state: NeoTimelineState.current,
                    ),
                    NeoTimelineItem(title: 'Plan the week'),
                    NeoTimelineItem(title: 'Review'),
                  ],
                ),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      // The first header hovered, the second focused.
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('TASK')));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/data_$name.png'),
      );
    });
  }
}
