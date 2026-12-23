@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

/// Checkboxes, radios and switches in their states.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.states});

  final WidgetStatesController Function(Set<WidgetState>) states;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final caption = neo.typography.caption.copyWith(
      color: neo.colors.onSurfaceMuted,
    );
    const columns = [
      'off',
      'on',
      'hovered',
      'pressed',
      'focused',
      'disabled',
      'disabled on',
    ];

    Widget row(String name, Widget Function(int column) build) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(name, style: caption)),
          for (var i = 0; i < columns.length; i++)
            SizedBox(
              width: 96,
              child: Align(alignment: Alignment.centerLeft, child: build(i)),
            ),
        ],
      ),
    );

    Set<WidgetState> stateOf(int i) => switch (i) {
      2 => {WidgetState.hovered},
      3 => {WidgetState.pressed},
      4 => {WidgetState.focused},
      _ => {},
    };
    bool on(int i) => i == 1 || i == 6 || i == 3;
    bool enabled(int i) => i < 5;

    return ColoredBox(
      color: neo.colors.background,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SizedBox(width: 80),
                for (final c in columns)
                  SizedBox(width: 96, child: Text(c, style: caption)),
              ],
            ),
            const SizedBox(height: 8),
            row(
              'checkbox',
              (i) => NeoCheckbox(
                value: on(i),
                semanticLabel: 'c',
                statesController: states(stateOf(i)),
                onChanged: enabled(i) ? (_) {} : null,
              ),
            ),
            row(
              'partly',
              (i) => NeoCheckbox(
                value: i == 0 ? false : null,
                tristate: true,
                semanticLabel: 'p',
                statesController: states(stateOf(i)),
                onChanged: enabled(i) ? (_) {} : null,
              ),
            ),
            row(
              'radio',
              (i) => NeoRadio<int>(
                value: 1,
                groupValue: on(i) ? 1 : 0,
                semanticLabel: 'r',
                statesController: states(stateOf(i)),
                onChanged: enabled(i) ? (_) {} : null,
              ),
            ),
            row(
              'switch',
              (i) => NeoSwitch(
                value: on(i),
                semanticLabel: 's',
                statesController: states(stateOf(i)),
                onChanged: enabled(i) ? (_) {} : null,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 300,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NeoCheckbox(
                    value: true,
                    label: 'Remember me',
                    onChanged: (_) {},
                  ),
                  NeoRadio<int>(
                    value: 1,
                    groupValue: 1,
                    label: 'A label long enough to wrap onto a second line',
                    onChanged: (_) {},
                  ),
                  NeoSwitch(
                    value: false,
                    label: 'Notifications',
                    onChanged: (_) {},
                  ),
                ],
              ),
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
    testWidgets('toggles $name', (tester) async {
      tester.view
        ..physicalSize = const Size(820, 460)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controllers = <WidgetStatesController>[];
      addTearDown(() {
        for (final c in controllers) {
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
              child: _Sheet(
                states: (s) {
                  final c = WidgetStatesController(s);
                  controllers.add(c);
                  return c;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await expectLater(
        find.byType(_Sheet),
        matchesGoldenFile('goldens/toggles_$name.png'),
      );
    });
  }
}
