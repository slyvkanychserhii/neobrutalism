import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  final a = NeoColors.light();
  // Distinct colors that differ from every default.
  const b = NeoColors(
    brightness: Brightness.dark,
    background: Color(0xFF010101),
    onBackground: Color(0xFF010102),
    surface: Color(0xFF010103),
    onSurface: Color(0xFF010104),
    surfaceMuted: Color(0xFF010105),
    onSurfaceMuted: Color(0xFF010106),
    border: Color(0xFF010107),
    shadow: Color(0xFF010108),
    primary: Color(0xFF010109),
    onPrimary: Color(0xFF01010A),
    accent: Color(0xFF01010B),
    onAccent: Color(0xFF01010C),
    danger: Color(0xFF01010D),
    onDanger: Color(0xFF01010E),
    success: Color(0xFF01010F),
    onSuccess: Color(0xFF010110),
    warning: Color(0xFF010111),
    onWarning: Color(0xFF010112),
    inverse: Color(0xFF010113),
    onInverse: Color(0xFF010114),
    disabled: Color(0xFF010115),
    onDisabled: Color(0xFF010116),
    focus: Color(0xFF010117),
    hairline: Color(0xFF010118),
    scrim: Color(0xFF010119),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      brightness: b.brightness,
      background: b.background,
      onBackground: b.onBackground,
      surface: b.surface,
      onSurface: b.onSurface,
      surfaceMuted: b.surfaceMuted,
      onSurfaceMuted: b.onSurfaceMuted,
      border: b.border,
      shadow: b.shadow,
      primary: b.primary,
      onPrimary: b.onPrimary,
      accent: b.accent,
      onAccent: b.onAccent,
      danger: b.danger,
      onDanger: b.onDanger,
      success: b.success,
      onSuccess: b.onSuccess,
      warning: b.warning,
      onWarning: b.onWarning,
      inverse: b.inverse,
      onInverse: b.onInverse,
      disabled: b.disabled,
      onDisabled: b.onDisabled,
      focus: b.focus,
      hairline: b.hairline,
      scrim: b.scrim,
    ),
    withField: {
      'brightness': () => a.copyWith(brightness: b.brightness),
      'background': () => a.copyWith(background: b.background),
      'onBackground': () => a.copyWith(onBackground: b.onBackground),
      'surface': () => a.copyWith(surface: b.surface),
      'onSurface': () => a.copyWith(onSurface: b.onSurface),
      'surfaceMuted': () => a.copyWith(surfaceMuted: b.surfaceMuted),
      'onSurfaceMuted': () => a.copyWith(onSurfaceMuted: b.onSurfaceMuted),
      'border': () => a.copyWith(border: b.border),
      'shadow': () => a.copyWith(shadow: b.shadow),
      'primary': () => a.copyWith(primary: b.primary),
      'onPrimary': () => a.copyWith(onPrimary: b.onPrimary),
      'accent': () => a.copyWith(accent: b.accent),
      'onAccent': () => a.copyWith(onAccent: b.onAccent),
      'danger': () => a.copyWith(danger: b.danger),
      'onDanger': () => a.copyWith(onDanger: b.onDanger),
      'success': () => a.copyWith(success: b.success),
      'onSuccess': () => a.copyWith(onSuccess: b.onSuccess),
      'warning': () => a.copyWith(warning: b.warning),
      'onWarning': () => a.copyWith(onWarning: b.onWarning),
      'inverse': () => a.copyWith(inverse: b.inverse),
      'onInverse': () => a.copyWith(onInverse: b.onInverse),
      'disabled': () => a.copyWith(disabled: b.disabled),
      'onDisabled': () => a.copyWith(onDisabled: b.onDisabled),
      'focus': () => a.copyWith(focus: b.focus),
      'hairline': () => a.copyWith(hairline: b.hairline),
      'scrim': () => a.copyWith(scrim: b.scrim),
    },
    lerp: NeoColors.lerp,
  );

  group('contrast (WCAG AA)', () {
    double ratio(Color x, Color y) {
      final lx = x.computeLuminance();
      final ly = y.computeLuminance();
      return (lx > ly ? lx + 0.05 : ly + 0.05) /
          (lx > ly ? ly + 0.05 : lx + 0.05);
    }

    for (final scheme in [NeoColors.light(), NeoColors.dark()]) {
      final name = scheme.brightness.name;
      final textPairs = {
        'onBackground / background': (scheme.onBackground, scheme.background),
        'onSurface / surface': (scheme.onSurface, scheme.surface),
        'onSurfaceMuted / background': (
          scheme.onSurfaceMuted,
          scheme.background,
        ),
        'onSurfaceMuted / surface': (scheme.onSurfaceMuted, scheme.surface),
        'onSurfaceMuted / surfaceMuted': (
          scheme.onSurfaceMuted,
          scheme.surfaceMuted,
        ),
        'onPrimary / primary': (scheme.onPrimary, scheme.primary),
        'onAccent / accent': (scheme.onAccent, scheme.accent),
        'onDanger / danger': (scheme.onDanger, scheme.danger),
        'onSuccess / success': (scheme.onSuccess, scheme.success),
        'onWarning / warning': (scheme.onWarning, scheme.warning),
        'onInverse / inverse': (scheme.onInverse, scheme.inverse),
      };
      for (final MapEntry(key: pair, value: (fg, bg)) in textPairs.entries) {
        test('$name: $pair reaches 4.5:1', () {
          expect(ratio(fg, bg), greaterThanOrEqualTo(4.5));
        });
      }

      final uiPairs = {
        'focus / background': (scheme.focus, scheme.background),
        'focus / surface': (scheme.focus, scheme.surface),
        'border / background': (scheme.border, scheme.background),
        'border / surface': (scheme.border, scheme.surface),
      };
      for (final MapEntry(key: pair, value: (fg, bg)) in uiPairs.entries) {
        test('$name: $pair reaches 3:1', () {
          expect(ratio(fg, bg), greaterThanOrEqualTo(3));
        });
      }
    }
  });

  test('light and dark report their brightness', () {
    expect(NeoColors.light().isDark, isFalse);
    expect(NeoColors.dark().isDark, isTrue);
  });

  test('schemes follow a custom palette', () {
    const palette = NeoPalette(primary: Color(0xFF6200EE));
    expect(NeoColors.light(palette).primary, palette.primary);
    expect(NeoColors.dark(palette).primary, palette.primary);
  });

  test('lerp switches brightness at the midpoint', () {
    final light = NeoColors.light();
    final dark = NeoColors.dark();
    expect(NeoColors.lerp(light, dark, 0.49).brightness, Brightness.light);
    expect(NeoColors.lerp(light, dark, 0.5).brightness, Brightness.dark);
  });
}
