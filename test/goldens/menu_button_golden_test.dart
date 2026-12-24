@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('menu button $name', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 320)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        navigatorApp(
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: NeoTopBar(
                title: 'Order #1042',
                onBack: () {},
                actions: [
                  NeoMenuButton<String>(
                    semanticLabel: 'More',
                    onSelected: (_) {},
                    items: const [
                      NeoMenuItem(
                        value: 'edit',
                        label: 'Edit',
                        icon: NeoIcons.edit,
                      ),
                      NeoMenuItem(
                        value: 'share',
                        label: 'Share',
                        icon: NeoIcons.share,
                      ),
                      NeoMenuItem(
                        value: 'archive',
                        label: 'Archive',
                        icon: NeoIcons.archive,
                        enabled: false,
                      ),
                      NeoMenuItem(
                        value: 'delete',
                        label: 'Delete',
                        icon: NeoIcons.delete,
                        destructive: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          theme: theme,
        ),
      );
      await tester.tap(find.byType(NeoIconButton).last);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/menu_button_$name.png'),
      );
    });
  }
}
