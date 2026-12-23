@Tags(['golden'])
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

const _star = IconData(0x2605);

/// Segmented controls: plain, with icons, stretched, hovered and pressed
/// segments, a disabled segment, and disabled.
class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    void none(String _) {}
    const periods = [
      NeoSegment(value: 'day', label: 'Day'),
      NeoSegment(value: 'week', label: 'Week'),
      NeoSegment(value: 'month', label: 'Month'),
    ];
    Widget gap() => const SizedBox(height: 20);
    return ColoredBox(
      color: neo.colors.background,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NeoSegmentedControl<String>(
              segments: periods,
              value: 'week',
              onChanged: none,
            ),
            gap(),
            NeoSegmentedControl<String>(
              segments: const [
                NeoSegment(value: 'list', icon: _star, semanticLabel: 'List'),
                NeoSegment(value: 'grid', icon: _star, label: 'Grid'),
                NeoSegment(value: 'map', label: 'Map', enabled: false),
              ],
              value: 'list',
              onChanged: none,
            ),
            gap(),
            SizedBox(
              width: 400,
              child: NeoSegmentedControl<String>(
                segments: periods,
                value: null,
                onChanged: none,
              ),
            ),
            gap(),
            const NeoSegmentedControl<String>(
              segments: periods,
              value: 'day',
              onChanged: null,
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('segmented $name', (tester) async {
      tester.view
        ..physicalSize = const Size(460, 300)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: NeoTheme(data: theme, child: const _Sheet()),
          ),
        ),
      );
      // A finger held on one segment of the stretched control, then a
      // mouse over another (a mouse puts the app back in the mode where
      // hover shows).
      final finger = await tester.startGesture(
        tester.getCenter(find.text('MONTH').at(1)),
      );
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('DAY').at(1)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await expectLater(
        find.byType(_Sheet),
        matchesGoldenFile('goldens/segmented_$name.png'),
      );
      await finger.up();
      await mouse.removePointer();
      await tester.pump(const Duration(milliseconds: 200));
    });
  }
}
