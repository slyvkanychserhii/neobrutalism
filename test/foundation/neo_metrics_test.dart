import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoMetrics.classic;
  const b = NeoMetrics(
    borderWidth: 4,
    borderWidthThin: 1,
    radius: 12,
    shadowOffset: Offset(-8, 10),
    shadowOffsetSmall: Offset(3, -2),
    minTapTarget: 48,
    iconSize: 20,
    focusRingWidth: 2,
    focusRingGap: 4,
    pressDepth: 1,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      borderWidth: b.borderWidth,
      borderWidthThin: b.borderWidthThin,
      radius: b.radius,
      shadowOffset: b.shadowOffset,
      shadowOffsetSmall: b.shadowOffsetSmall,
      minTapTarget: b.minTapTarget,
      iconSize: b.iconSize,
      focusRingWidth: b.focusRingWidth,
      focusRingGap: b.focusRingGap,
      pressDepth: b.pressDepth,
    ),
    withField: {
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'borderWidthThin': () => a.copyWith(borderWidthThin: b.borderWidthThin),
      'radius': () => a.copyWith(radius: b.radius),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'shadowOffsetSmall': () =>
          a.copyWith(shadowOffsetSmall: b.shadowOffsetSmall),
      'minTapTarget': () => a.copyWith(minTapTarget: b.minTapTarget),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'focusRingWidth': () => a.copyWith(focusRingWidth: b.focusRingWidth),
      'focusRingGap': () => a.copyWith(focusRingGap: b.focusRingGap),
      'pressDepth': () => a.copyWith(pressDepth: b.pressDepth),
    },
    lerp: NeoMetrics.lerp,
  );

  test('lerp interpolates halfway', () {
    final mid = NeoMetrics.lerp(a, b, 0.5);
    expect(mid.borderWidth, 3.5);
    expect(mid.radius, 6);
    expect(mid.shadowOffset, const Offset(-1, 8));
  });

  group('shadowInsets', () {
    test('cover a bottom-right shadow', () {
      expect(a.shadowInsets, const EdgeInsets.only(right: 6, bottom: 6));
    });

    test('follow the direction of the offset', () {
      expect(b.shadowInsets, const EdgeInsets.only(left: 8, bottom: 10));
      expect(
        NeoMetrics.insetsFor(b.shadowOffsetSmall),
        const EdgeInsets.only(top: 2, right: 3),
      );
    });
  });

  test('rejects negative sizes', () {
    expect(() => NeoMetrics(borderWidth: -1), throwsAssertionError);
    expect(() => NeoMetrics(radius: -1), throwsAssertionError);
  });
}
