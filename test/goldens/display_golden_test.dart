@Tags(['golden'])
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

/// Data display: a list group, avatars, progress, accordions and a
/// tooltip.
Widget _sheet(NeoThemeData theme) {
  void none() {}
  return ColoredBox(
    color: theme.colors.background,
    child: SizedBox.expand(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NeoListGroup(
                    title: 'Account',
                    children: [
                      const NeoListTile(
                        leading: NeoAvatar(
                          semanticLabel: 'Ann Lee',
                          initials: 'AL',
                          size: NeoAvatarSize.small,
                        ),
                        title: 'Ann Lee',
                        subtitle: 'ann@example.com',
                      ),
                      NeoListTile(
                        icon: NeoIcons.notifications,
                        title: 'Reminders',
                        value: '07:00',
                        onTap: none,
                      ),
                      NeoListTile(
                        icon: NeoIcons.delete,
                        title: 'Delete account',
                        destructive: true,
                        onTap: none,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Row(
                    children: [
                      NeoAvatar(
                        semanticLabel: 'A',
                        initials: 'A',
                        size: NeoAvatarSize.small,
                      ),
                      SizedBox(width: 12),
                      NeoAvatar(semanticLabel: 'BK', initials: 'BK'),
                      SizedBox(width: 12),
                      NeoAvatar(
                        semanticLabel: 'Guest',
                        size: NeoAvatarSize.large,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const NeoProgressBar(value: 0.6, semanticLabel: 'Upload'),
                  const SizedBox(height: 12),
                  const NeoStepsProgress(
                    total: 5,
                    current: 2,
                    semanticLabel: 'Setup',
                  ),
                  const SizedBox(height: 12),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: NeoSpinner(semanticLabel: 'Loading'),
                  ),
                  const SizedBox(height: 20),
                  const NeoAccordion(
                    title: 'Shipping',
                    subtitle: 'Two to five days',
                    initiallyExpanded: true,
                    child: Text('Free over 50 euros.'),
                  ),
                  const SizedBox(height: 12),
                  const NeoAccordion(
                    title: 'Returns',
                    child: Text('Within 30 days.'),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: NeoTooltip(
                      message: 'Copy the link',
                      child: NeoIconButton(
                        icon: const Icon(NeoIcons.share),
                        semanticLabel: 'Share',
                        onPressed: none,
                      ),
                    ),
                  ),
                ],
              ),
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
    testWidgets('display $name', (tester) async {
      tester.view
        ..physicalSize = const Size(640, 520)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        overlayApp(_sheet(theme), theme: theme, alignment: Alignment.topLeft),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(NeoIconButton)));
      await tester.pump(const Duration(milliseconds: 600));
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/display_$name.png'),
      );
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox());
    });
  }
}
