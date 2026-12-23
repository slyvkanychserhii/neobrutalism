@Tags(['golden'])
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

/// Navigation bars: one with a badge, a hovered and a focused destination
/// over a phone's home indicator inset; a disabled one with a disabled
/// destination.
Widget _sheet(NeoThemeData theme) {
  void none(int _) {}
  return ColoredBox(
    color: theme.colors.background,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        const NeoNavigationBar(
          destinations: [
            NeoNavigationDestination(icon: NeoIcons.home, label: 'Home'),
            NeoNavigationDestination(icon: NeoIcons.search, label: 'Search'),
            NeoNavigationDestination(
              icon: NeoIcons.person,
              label: 'Admin',
              enabled: false,
            ),
          ],
          selectedIndex: 0,
          onChanged: null,
        ),
        const SizedBox(height: 24),
        MediaQuery(
          data: const MediaQueryData(padding: EdgeInsets.only(bottom: 20)),
          child: NeoNavigationBar(
            destinations: const [
              NeoNavigationDestination(icon: NeoIcons.home, label: 'Home'),
              NeoNavigationDestination(
                icon: NeoIcons.notifications,
                label: 'Alerts',
                badge: NeoBadge.danger(count: 3),
              ),
              NeoNavigationDestination(icon: NeoIcons.search, label: 'Search'),
              NeoNavigationDestination(icon: NeoIcons.person, label: 'Profile'),
            ],
            selectedIndex: 0,
            onChanged: none,
          ),
        ),
      ],
    ),
  );
}

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('navigation bar $name', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 260)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: NeoTheme(data: theme, child: _sheet(theme)),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('SEARCH').last));
      await tester.pump();
      Focus.of(tester.element(find.text('PROFILE'))).requestFocus();
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(ColoredBox).first,
        matchesGoldenFile('goldens/navigation_bar_$name.png'),
      );
      await mouse.removePointer();
    });
  }
}
