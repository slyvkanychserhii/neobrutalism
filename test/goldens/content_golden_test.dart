@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

const _star = IconData(0x2605);

/// Cards, chips, badges and dividers in their states.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.states});

  /// Returns a controller holding the given states.
  final WidgetStatesController Function(Set<WidgetState>) states;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final caption = neo.typography.caption.copyWith(
      color: neo.colors.onSurfaceMuted,
    );

    Widget cell(String label, Widget child, {double width = 150}) => SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: caption),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );

    Widget row(List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );

    Widget card(Set<WidgetState>? s) => NeoCard(
      onPressed: s == null ? null : () {},
      statesController: s == null ? null : states(s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TITLE', style: neo.typography.title),
          const Text('Body text'),
        ],
      ),
    );

    NeoChip chip(Set<WidgetState> s, {bool selected = false}) => NeoChip(
      label: 'Chip',
      selected: selected,
      statesController: states(s),
      onSelected: (_) {},
    );

    return ColoredBox(
      color: neo.colors.background,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            row([
              cell('card', card(null)),
              cell('interactive', card({})),
              cell('hovered', card({WidgetState.hovered})),
              cell('pressed', card({WidgetState.pressed})),
              cell('focused', card({WidgetState.focused})),
            ]),
            row([
              cell('chip', chip({}), width: 110),
              cell('selected', chip({}, selected: true), width: 130),
              cell('hovered', chip({WidgetState.hovered}), width: 110),
              cell('pressed', chip({WidgetState.pressed}), width: 110),
              cell(
                'icon, delete',
                NeoChip(
                  label: 'Kyiv',
                  icon: const Icon(_star),
                  onSelected: (_) {},
                  onDeleted: () {},
                  deleteLabel: 'Remove',
                ),
                width: 160,
              ),
              cell('disabled', const NeoChip(label: 'Chip'), width: 110),
            ]),
            row([
              cell('primary', const NeoBadge(label: 'New'), width: 90),
              cell(
                'secondary',
                const NeoBadge.secondary(label: 'Draft'),
                width: 90,
              ),
              cell('accent', const NeoBadge.accent(label: 'Pro'), width: 90),
              cell('danger', const NeoBadge.danger(count: 7), width: 90),
              cell('99+', const NeoBadge.danger(count: 120), width: 90),
              cell('dot', const NeoBadge.danger(), width: 90),
              cell(
                'icon',
                const NeoBadge.accent(label: 'Top', icon: Icon(_star)),
                width: 90,
              ),
              cell(
                'on a child',
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: NeoBadge.danger(
                    count: 3,
                    child: NeoSurface(
                      shadowOffset: neo.metrics.shadowOffsetSmall,
                      child: const SizedBox.square(dimension: 36),
                    ),
                  ),
                ),
                width: 100,
              ),
            ]),
            SizedBox(
              width: 760,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('divider', style: caption),
                  const NeoDivider(),
                  Text('with a label', style: caption),
                  const NeoDivider(label: 'or'),
                  Text('vertical', style: caption),
                  const SizedBox(
                    height: 40,
                    child: Row(
                      children: [
                        Text('LEFT'),
                        NeoDivider.vertical(),
                        Text('RIGHT'),
                      ],
                    ),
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
    testWidgets('content $name', (tester) async {
      tester.view
        ..physicalSize = const Size(840, 560)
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
            child: DefaultTextStyle(
              style: theme.typography.body.copyWith(
                color: theme.colors.onBackground,
              ),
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
        ),
      );
      await tester.pump();
      await expectLater(
        find.byType(_Sheet),
        matchesGoldenFile('goldens/content_$name.png'),
      );
    });
  }
}
