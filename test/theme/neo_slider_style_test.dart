import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoSliderStyle();
  const b = NeoSliderStyle(
    trackColor: WidgetStatePropertyAll(Color(0xFF000001)),
    activeTrackColor: WidgetStatePropertyAll(Color(0xFF000002)),
    thumbColor: WidgetStatePropertyAll(Color(0xFF000003)),
    borderColor: WidgetStatePropertyAll(Color(0xFF000004)),
    shadowColor: WidgetStatePropertyAll(Color(0xFF000005)),
    shadowOffset: WidgetStatePropertyAll(Offset(6, 6)),
    borderWidth: 7,
    radius: 8,
    trackHeight: 9,
    thumbSize: 10,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      trackColor: b.trackColor,
      activeTrackColor: b.activeTrackColor,
      thumbColor: b.thumbColor,
      borderColor: b.borderColor,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      borderWidth: b.borderWidth,
      radius: b.radius,
      trackHeight: b.trackHeight,
      thumbSize: b.thumbSize,
    ),
    withField: {
      'trackColor': () => a.copyWith(trackColor: b.trackColor),
      'activeTrackColor': () =>
          a.copyWith(activeTrackColor: b.activeTrackColor),
      'thumbColor': () => a.copyWith(thumbColor: b.thumbColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'trackHeight': () => a.copyWith(trackHeight: b.trackHeight),
      'thumbSize': () => a.copyWith(thumbSize: b.thumbSize),
    },
    lerp: (a, b, t) => NeoSliderStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoSliderStyle.lerp(null, null, 0.5), isNull);
    expect(NeoSliderStyle.lerp(b, a, 0.4), b);
    expect(NeoSliderStyle.lerp(b, a, 0.6), a);
  });
}
