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
    testWidgets('notices $name', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 960)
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
              spacing: 12,
              children: [
                NeoCardTile(
                  title: 'Morning run',
                  subtitle: '5 km · Health',
                  leading: const Text('01'),
                  onPressed: () {},
                ),
                NeoCardTile(
                  title: 'Read',
                  subtitle: '30 min',
                  leading: const Icon(NeoIcons.menuBook),
                  leadingColor: theme.colors.accent,
                  leadingForegroundColor: theme.colors.onAccent,
                ),
                const NeoNotice(
                  title: 'New version',
                  message: 'Restart the app to update it.',
                ),
                NeoNotice(
                  kind: NeoNoticeKind.tip,
                  title: 'Tip',
                  message: 'Hold a step button to change the value faster.',
                  onClose: () {},
                ),
                const NeoNotice(
                  kind: NeoNoticeKind.success,
                  title: 'Saved',
                  message: 'Your changes are saved.',
                ),
                NeoNotice(
                  kind: NeoNoticeKind.warning,
                  title: 'Storage almost full',
                  message: 'Free some room to keep syncing.',
                  action: NeoLinkButton(label: 'Manage', onPressed: () {}),
                ),
                const NeoNotice(
                  kind: NeoNoticeKind.danger,
                  message: 'No connection. Changes are kept on the device.',
                ),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      // The first tile hovered, the close button focused.
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('MORNING RUN')));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/notices_$name.png'),
      );
    });
  }
}
