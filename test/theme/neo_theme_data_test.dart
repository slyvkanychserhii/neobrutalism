import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  final a = NeoThemeData.light();
  final b = NeoThemeData.raw(
    colors: NeoColors.dark(),
    metrics: const NeoMetrics(radius: 8),
    spacing: NeoSpacing.defaults.scale(2),
    typography: NeoTypography.standard(package: null),
    motion: const NeoMotion(standard: Duration(seconds: 1)),
    button: const NeoButtonThemeData(style: NeoButtonStyle(radius: 4)),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      colors: b.colors,
      metrics: b.metrics,
      spacing: b.spacing,
      typography: b.typography,
      motion: b.motion,
      button: b.button,
    ),
    withField: {
      'colors': () => a.copyWith(colors: b.colors),
      'metrics': () => a.copyWith(metrics: b.metrics),
      'spacing': () => a.copyWith(spacing: b.spacing),
      'typography': () => a.copyWith(typography: b.typography),
      'motion': () => a.copyWith(motion: b.motion),
      'button': () => a.copyWith(button: b.button),
    },
    lerp: NeoThemeData.lerp,
  );

  group('factories', () {
    test('light and dark build the matching color scheme', () {
      expect(NeoThemeData.light().colors, NeoColors.light());
      expect(NeoThemeData.dark().colors, NeoColors.dark());
      expect(NeoThemeData.dark().isDark, isTrue);
      expect(NeoThemeData.light().brightness, Brightness.light);
    });

    test('equal arguments give equal themes', () {
      expect(NeoThemeData.light(), NeoThemeData.light());
      expect(NeoThemeData.light().hashCode, NeoThemeData.light().hashCode);
    });

    test('palette, metrics and typography are passed through', () {
      const palette = NeoPalette(accent: Color(0xFFFF00AA));
      const metrics = NeoMetrics(radius: 6);
      final theme = NeoThemeData.dark(palette: palette, metrics: metrics);
      expect(theme.colors.accent, palette.accent);
      expect(theme.metrics, metrics);
    });

    test('explicit colors win over palette and brightness', () {
      final colors = NeoColors.dark();
      expect(NeoThemeData(colors: colors).colors, colors);
    });
  });
}
