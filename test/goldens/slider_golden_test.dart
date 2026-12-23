@Tags(['golden'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

/// Sliders at rest, held with a label, focused, with steps and the
/// labels of the ends, and disabled.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.focus});

  final FocusNode focus;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final caption = neo.typography.caption.copyWith(
      color: neo.colors.onSurfaceMuted,
    );
    Widget cell(String label, Widget slider) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(label, style: caption)),
          SizedBox(width: 300, child: slider),
        ],
      ),
    );
    void none(double _) {}
    return ColoredBox(
      color: neo.colors.background,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            cell('start', NeoSlider(value: 0, onChanged: none)),
            cell('a third', NeoSlider(value: 0.33, onChanged: none)),
            cell('end', NeoSlider(value: 1, onChanged: none)),
            cell(
              'pressed',
              NeoSlider(
                key: const Key('held'),
                value: 0.6,
                label: '60',
                onChanged: none,
              ),
            ),
            cell(
              'focused',
              NeoSlider(value: 0.5, focusNode: focus, onChanged: none),
            ),
            cell(
              'divisions',
              NeoSlider(
                value: 0.4,
                divisions: 5,
                minLabel: '0',
                maxLabel: '5',
                onChanged: none,
              ),
            ),
            cell('disabled', const NeoSlider(value: 0.4, onChanged: null)),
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
    testWidgets('sliders $name', (tester) async {
      tester.view
        ..physicalSize = const Size(440, 540)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: NeoTheme(
              data: theme,
              child: _Sheet(focus: focus),
            ),
          ),
        ),
      );
      // Held on the thumb: it presses without moving.
      final held = tester.getRect(find.byKey(const Key('held')));
      final finger = await tester.startGesture(
        Offset(held.left + 16 + 0.6 * (held.width - 36), held.center.dy),
      );
      await tester.pump(const Duration(milliseconds: 200));
      // Then keyboard mode, so the focus shows.
      await tester.sendKeyEvent(LogicalKeyboardKey.shift);
      focus.requestFocus();
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(_Sheet),
        matchesGoldenFile('goldens/sliders_$name.png'),
      );
      await finger.up();
      await tester.pump(const Duration(milliseconds: 200));
    });
  }
}
