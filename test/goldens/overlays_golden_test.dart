@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

/// A page under the overlays, so the scrim shows over something.
Widget _page(void Function(BuildContext) open) => Builder(
  builder: (context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Page', style: context.neo.typography.headline),
        const SizedBox(height: 12),
        const NeoCard(child: Text('Some content under the overlay.')),
        const SizedBox(height: 12),
        NeoButton(label: 'Open', onPressed: () => open(context)),
      ],
    ),
  ),
);

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('dialog $name', (tester) async {
      tester.view
        ..physicalSize = const Size(480, 420)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        navigatorApp(
          _page(
            (context) => showNeoDialog<void>(
              context: context,
              builder: (context) => NeoDialog(
                icon: const Icon(NeoIcons.delete),
                title: const Text('Delete the file?'),
                content: const Text(
                  'The file goes for good: it cannot be brought back.',
                ),
                actions: [
                  NeoButton.secondary(label: 'Cancel', onPressed: () {}),
                  NeoButton.danger(label: 'Delete', onPressed: () {}),
                ],
              ),
            ),
          ),
          theme: theme,
        ),
      );
      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/dialog_$name.png'),
      );
    });

    testWidgets('bottom sheet $name', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 480)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        navigatorApp(
          _page(
            (context) => showNeoBottomSheet<void>(
              context: context,
              builder: (context) => NeoBottomSheet(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Share', style: context.neo.typography.title),
                    const SizedBox(height: 8),
                    const Text('Send the link to anyone with the app.'),
                    const SizedBox(height: 16),
                    NeoButton(label: 'Copy link', onPressed: () {}),
                  ],
                ),
              ),
            ),
          ),
          theme: theme,
        ),
      );
      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/bottom_sheet_$name.png'),
      );
    });

    testWidgets('toasts $name', (tester) async {
      tester.view
        ..physicalSize = const Size(440, 400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        navigatorApp(
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                NeoToast(message: 'Settings saved', onClose: () {}),
                const SizedBox(height: 16),
                NeoToast(
                  message: 'Photo uploaded',
                  kind: NeoToastKind.success,
                  onClose: () {},
                ),
                const SizedBox(height: 16),
                const NeoToast(
                  message: 'Battery low',
                  kind: NeoToastKind.warning,
                ),
                const SizedBox(height: 16),
                NeoToast(
                  message: 'Message deleted',
                  kind: NeoToastKind.danger,
                  actionLabel: 'Undo',
                  onAction: () {},
                  onClose: () {},
                ),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/toasts_$name.png'),
      );
    });
  }
}
