@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

/// Top bars: a title alone; back, title and actions; a long title that
/// shrinks to fit and wraps.
Widget _sheet(NeoThemeData theme) {
  void none() {}
  return ColoredBox(
    color: theme.colors.background,
    child: SizedBox.expand(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const NeoTopBar(title: 'Today'),
            const SizedBox(height: 12),
            NeoTopBar(
              title: 'Order #1042',
              onBack: none,
              actions: [
                NeoIconButton(
                  icon: const Icon(NeoIcons.share),
                  semanticLabel: 'Share',
                  onPressed: none,
                ),
                NeoIconButton(
                  icon: const Icon(NeoIcons.moreVert),
                  semanticLabel: 'More',
                  onPressed: none,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 220,
              child: NeoTopBar(
                title: 'Notifications and preferences',
                onBack: none,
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
    testWidgets('top bar $name', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 270)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: NeoTheme(data: theme, child: _sheet(theme)),
          ),
        ),
      );
      await expectLater(
        find.byType(ColoredBox).first,
        matchesGoldenFile('goldens/top_bar_$name.png'),
      );
    });
  }
}
