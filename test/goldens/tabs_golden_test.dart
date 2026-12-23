@Tags(['golden'])
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

const _star = IconData(0x2605);

/// Tab bars: shared width with a hovered and a focused tab, icons with a
/// disabled tab, scrolling, and disabled.
Widget _sheet(NeoThemeData theme) {
  void none(int _) {}
  Widget gap() => const SizedBox(height: 24);
  return ColoredBox(
    color: theme.colors.background,
    child: SizedBox.expand(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NeoTabBar(
              tabs: const [
                NeoTab(label: 'Overview'),
                NeoTab(label: 'Specs'),
                NeoTab(label: 'Reviews'),
              ],
              selectedIndex: 0,
              onChanged: none,
            ),
            gap(),
            NeoTabBar(
              tabs: const [
                NeoTab(icon: _star, semanticLabel: 'Starred'),
                NeoTab(icon: _star, label: 'Inbox'),
                NeoTab(icon: _star, label: 'Spam', enabled: false),
              ],
              selectedIndex: 1,
              onChanged: none,
            ),
            gap(),
            NeoTabBar(
              scrollable: true,
              tabs: [for (var i = 1; i <= 8; i++) NeoTab(label: 'Day $i')],
              selectedIndex: 2,
              onChanged: none,
            ),
            gap(),
            const NeoTabBar(
              tabs: [
                NeoTab(label: 'Monthly'),
                NeoTab(label: 'Yearly'),
              ],
              selectedIndex: 1,
              onChanged: null,
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('tabs $name', (tester) async {
      tester.view
        ..physicalSize = const Size(440, 330)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(
        overlayApp(_sheet(theme), theme: theme, alignment: Alignment.topLeft),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('SPECS')));
      await tester.pump();
      // The keyboard focus on the third tab of the first bar.
      Focus.of(tester.element(find.text('REVIEWS'))).requestFocus();
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/tabs_$name.png'),
      );
      await mouse.removePointer();
    });
  }
}
