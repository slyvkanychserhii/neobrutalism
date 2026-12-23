import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoProgressStyle();
  const b = NeoProgressStyle(
    trackColor: Color(0xFF000001),
    fillColor: Color(0xFF000002),
    doneColor: Color(0xFF000003),
    activeColor: Color(0xFF000004),
    borderColor: Color(0xFF000005),
    borderWidth: 6,
    thinBorderWidth: 7,
    radius: 8,
    height: 9,
    stepHeight: 10,
    gap: 11,
    spinnerSize: 12,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      trackColor: b.trackColor,
      fillColor: b.fillColor,
      doneColor: b.doneColor,
      activeColor: b.activeColor,
      borderColor: b.borderColor,
      borderWidth: b.borderWidth,
      thinBorderWidth: b.thinBorderWidth,
      radius: b.radius,
      height: b.height,
      stepHeight: b.stepHeight,
      gap: b.gap,
      spinnerSize: b.spinnerSize,
    ),
    withField: {
      'trackColor': () => a.copyWith(trackColor: b.trackColor),
      'fillColor': () => a.copyWith(fillColor: b.fillColor),
      'doneColor': () => a.copyWith(doneColor: b.doneColor),
      'activeColor': () => a.copyWith(activeColor: b.activeColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'thinBorderWidth': () => a.copyWith(thinBorderWidth: b.thinBorderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'height': () => a.copyWith(height: b.height),
      'stepHeight': () => a.copyWith(stepHeight: b.stepHeight),
      'gap': () => a.copyWith(gap: b.gap),
      'spinnerSize': () => a.copyWith(spinnerSize: b.spinnerSize),
    },
    lerp: (a, b, t) => NeoProgressStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoProgressStyle.lerp(null, null, 0.5), isNull);
    expect(NeoProgressStyle.lerp(b, a, 0.4), b);
    expect(NeoProgressStyle.lerp(b, a, 0.6), a);
  });
}
