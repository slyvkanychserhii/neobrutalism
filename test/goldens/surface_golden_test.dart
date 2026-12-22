@Tags(['golden'])
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

/// Every NeoSurface variant on one sheet.
class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final c = neo.colors;
    Widget cell(String label, Widget surface) => SizedBox(
      width: 180,
      height: 110,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: neo.typography.caption.copyWith(color: c.onSurfaceMuted),
          ),
          const SizedBox(height: 8),
          surface,
        ],
      ),
    );
    Widget content(Color fg) => SizedBox(
      width: 140,
      height: 48,
      child: Center(
        child: Text(
          'SURFACE',
          style: neo.typography.button.copyWith(color: fg),
        ),
      ),
    );

    return ColoredBox(
      color: c.background,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            cell('default', NeoSurface(child: content(c.onSurface))),
            cell(
              'primary',
              NeoSurface(color: c.primary, child: content(c.onPrimary)),
            ),
            cell(
              'accent',
              NeoSurface(color: c.accent, child: content(c.onAccent)),
            ),
            cell(
              'radius 12',
              NeoSurface(radius: 12, child: content(c.onSurface)),
            ),
            cell(
              'press 0.5',
              NeoSurface(press: const _Fixed(0.5), child: content(c.onSurface)),
            ),
            cell(
              'press 1',
              NeoSurface(press: const _Fixed(1), child: content(c.onSurface)),
            ),
            cell(
              'focused',
              NeoSurface(focused: true, child: content(c.onSurface)),
            ),
            cell(
              'focused, radius 12',
              NeoSurface(
                focused: true,
                radius: 12,
                child: content(c.onSurface),
              ),
            ),
            cell(
              'shadow −6, 6',
              NeoSurface(
                shadowOffset: const Offset(-6, 6),
                child: content(c.onSurface),
              ),
            ),
            cell(
              'no shadow',
              NeoSurface(
                shadowOffset: Offset.zero,
                child: content(c.onSurface),
              ),
            ),
            cell(
              'translucent fill',
              NeoSurface(
                color: c.primary.withValues(alpha: 0.3),
                child: content(c.onSurface),
              ),
            ),
            cell(
              'clip, radius 16',
              NeoSurface(
                radius: 16,
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  width: 140,
                  height: 48,
                  child: ColoredBox(color: c.warning),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A press value that never changes.
class _Fixed implements ValueListenable<double> {
  const _Fixed(this.value);

  @override
  final double value;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('NeoSurface $name', (tester) async {
      tester.view
        ..physicalSize = const Size(840, 440)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: NeoTheme(data: theme, child: const _Sheet()),
        ),
      );
      await expectLater(
        find.byType(_Sheet),
        matchesGoldenFile('goldens/surface_$name.png'),
      );
    });
  }
}
