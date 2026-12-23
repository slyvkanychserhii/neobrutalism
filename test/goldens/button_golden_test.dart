@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

const _star = IconData(0x2605);
const _arrow = IconData(0x2192);

/// One state per column, applied through a states controller.
enum _Column { rest, hovered, focused, pressed, disabled }

class _Sheet extends StatelessWidget {
  const _Sheet({required this.controllers});

  final Map<String, WidgetStatesController> controllers;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final caption = neo.typography.caption.copyWith(
      color: neo.colors.onSurfaceMuted,
    );

    Widget row(
      String name,
      Widget Function(VoidCallback? onPressed, WidgetStatesController? c, Key k)
      build,
    ) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Row(
          children: [
            SizedBox(width: 90, child: Text(name, style: caption)),
            for (final column in _Column.values)
              SizedBox(
                width: 150,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: build(
                    column == _Column.disabled ? null : () {},
                    controllers['$name/${column.name}'] ??=
                        WidgetStatesController(),
                    ValueKey('$name/${column.name}'),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return ColoredBox(
      color: neo.colors.background,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SizedBox(width: 90),
                for (final column in _Column.values)
                  SizedBox(
                    width: 150,
                    child: Text(column.name, style: caption),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            row(
              'primary',
              (f, c, k) => NeoButton(
                key: k,
                label: 'Save',
                onPressed: f,
                statesController: c,
              ),
            ),
            row(
              'secondary',
              (f, c, k) => NeoButton.secondary(
                key: k,
                label: 'Cancel',
                onPressed: f,
                statesController: c,
              ),
            ),
            row(
              'accent',
              (f, c, k) => NeoButton.accent(
                key: k,
                label: 'Next',
                trailingIcon: const Icon(_arrow),
                onPressed: f,
                statesController: c,
              ),
            ),
            row(
              'danger',
              (f, c, k) => NeoButton.danger(
                key: k,
                label: 'Delete',
                onPressed: f,
                statesController: c,
              ),
            ),
            row(
              'icon',
              (f, c, k) => NeoIconButton(
                key: k,
                icon: const Icon(_star),
                semanticLabel: 'Star',
                onPressed: f,
                statesController: c,
              ),
            ),
            row(
              'link',
              (f, c, k) => NeoLinkButton(
                key: k,
                label: 'See all',
                onPressed: f,
                statesController: c,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                NeoButton(
                  label: 'Small',
                  size: NeoButtonSize.small,
                  onPressed: () {},
                ),
                NeoButton(label: 'Medium', onPressed: () {}),
                NeoButton(
                  label: 'Large',
                  size: NeoButtonSize.large,
                  icon: const Icon(_star),
                  onPressed: () {},
                ),
                NeoIconButton.primary(
                  icon: const Icon(_star),
                  semanticLabel: 'Star',
                  size: NeoButtonSize.large,
                  onPressed: () {},
                ),
                NeoButton.secondary(
                  label: 'Rounded',
                  style: const NeoButtonStyle(radius: 14),
                  onPressed: () {},
                ),
                SizedBox(
                  width: 200,
                  child: NeoButton.accent(
                    label: 'A long label that wraps',
                    onPressed: () {},
                  ),
                ),
              ],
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
    testWidgets('buttons $name', (tester) async {
      tester.view
        ..physicalSize = const Size(880, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controllers = <String, WidgetStatesController>{};
      addTearDown(() {
        for (final c in controllers.values) {
          c.dispose();
        }
      });

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: NeoTheme(
              data: theme,
              child: _Sheet(controllers: controllers),
            ),
          ),
        ),
      );
      for (final MapEntry(:key, value: c) in controllers.entries) {
        if (key.endsWith('/hovered')) c.update(WidgetState.hovered, true);
        if (key.endsWith('/focused')) c.update(WidgetState.focused, true);
      }
      await tester.pump();

      // Hold every "pressed" button down.
      final gestures = <TestGesture>[];
      for (final key in controllers.keys.where((k) => k.endsWith('/pressed'))) {
        gestures.add(
          await tester.startGesture(
            tester.getCenter(find.byKey(ValueKey(key))),
            pointer: gestures.length + 1,
          ),
        );
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await expectLater(
        find.byType(_Sheet),
        matchesGoldenFile('goldens/buttons_$name.png'),
      );
      for (final g in gestures) {
        await g.up();
      }
      await tester.pumpAndSettle();
    });
  }
}
