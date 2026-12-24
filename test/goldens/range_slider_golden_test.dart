@Tags(['golden'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

/// Range sliders: focused on the start thumb, held on the end one with a
/// label, met, with steps and the labels of the ends, and disabled.
class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final caption = neo.typography.caption.copyWith(
      color: neo.colors.onSurfaceMuted,
    );
    Widget cell(String label, Widget slider) => Padding(
      padding: const EdgeInsets.only(bottom: 36),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(label, style: caption)),
          SizedBox(width: 300, child: slider),
        ],
      ),
    );
    void none(NeoRangeValues _) {}
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          cell(
            'focused',
            NeoRangeSlider(
              values: const NeoRangeValues(0.2, 0.7),
              onChanged: none,
            ),
          ),
          cell(
            'pressed',
            NeoRangeSlider(
              key: const Key('held'),
              values: const NeoRangeValues(0.3, 0.6),
              startLabel: r'$30',
              endLabel: r'$60',
              onChanged: none,
            ),
          ),
          cell(
            'met',
            NeoRangeSlider(
              values: const NeoRangeValues(0.5, 0.5),
              onChanged: none,
            ),
          ),
          cell(
            'divisions',
            NeoRangeSlider(
              values: const NeoRangeValues(0.2, 0.8),
              divisions: 5,
              minLabel: '0',
              maxLabel: '5',
              onChanged: none,
            ),
          ),
          cell(
            'disabled',
            const NeoRangeSlider(
              values: NeoRangeValues(0.2, 0.6),
              onChanged: null,
            ),
          ),
        ],
      ),
    );
  }
}

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('range sliders $name', (tester) async {
      tester.view
        ..physicalSize = const Size(440, 480)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(navigatorApp(const _Sheet(), theme: theme));
      // Held on the end thumb: it presses without moving.
      final held = tester.getRect(find.byKey(const Key('held')));
      final finger = await tester.startGesture(
        Offset(held.left + 16 + 0.6 * (held.width - 36), held.center.dy),
      );
      await tester.pump(const Duration(milliseconds: 200));
      // Then the keyboard, to the first slider's start thumb.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/range_sliders_$name.png'),
      );
      await finger.up();
      await tester.pump(const Duration(milliseconds: 200));
    });
  }
}
