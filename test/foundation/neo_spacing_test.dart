import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoSpacing.defaults;
  const b = NeoSpacing(
    xxs: 2,
    xs: 6,
    sm: 10,
    md: 14,
    lg: 20,
    xl: 28,
    xxl: 40,
    screen: 16,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      xxs: b.xxs,
      xs: b.xs,
      sm: b.sm,
      md: b.md,
      lg: b.lg,
      xl: b.xl,
      xxl: b.xxl,
      screen: b.screen,
    ),
    withField: {
      'xxs': () => a.copyWith(xxs: b.xxs),
      'xs': () => a.copyWith(xs: b.xs),
      'sm': () => a.copyWith(sm: b.sm),
      'md': () => a.copyWith(md: b.md),
      'lg': () => a.copyWith(lg: b.lg),
      'xl': () => a.copyWith(xl: b.xl),
      'xxl': () => a.copyWith(xxl: b.xxl),
      'screen': () => a.copyWith(screen: b.screen),
    },
    lerp: NeoSpacing.lerp,
  );

  test('scale multiplies every step', () {
    expect(
      a.scale(0.5),
      const NeoSpacing(
        xxs: 2,
        xs: 4,
        sm: 6,
        md: 8,
        lg: 12,
        xl: 16,
        xxl: 24,
        screen: 10,
      ),
    );
  });
}
