import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoMotion.defaults;
  const b = NeoMotion(
    press: Duration(milliseconds: 50),
    pressHold: Duration(milliseconds: 100),
    standard: Duration(milliseconds: 150),
    slow: Duration(milliseconds: 400),
    curve: Curves.linear,
    emphasizedCurve: Curves.easeInOut,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      press: b.press,
      pressHold: b.pressHold,
      standard: b.standard,
      slow: b.slow,
      curve: b.curve,
      emphasizedCurve: b.emphasizedCurve,
    ),
    withField: {
      'press': () => a.copyWith(press: b.press),
      'pressHold': () => a.copyWith(pressHold: b.pressHold),
      'standard': () => a.copyWith(standard: b.standard),
      'slow': () => a.copyWith(slow: b.slow),
      'curve': () => a.copyWith(curve: b.curve),
      'emphasizedCurve': () => a.copyWith(emphasizedCurve: b.emphasizedCurve),
    },
    lerp: NeoMotion.lerp,
  );

  test('lerp interpolates durations and switches curves at the midpoint', () {
    final early = NeoMotion.lerp(a, b, 0.25);
    expect(early.slow, const Duration(milliseconds: 340));
    expect(early.curve, a.curve);
    expect(NeoMotion.lerp(a, b, 0.5).curve, b.curve);
  });
}
