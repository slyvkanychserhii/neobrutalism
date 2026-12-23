import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoSliderStyle();
  const b = NeoSliderStyle(
    trackColor: WidgetStatePropertyAll(Color(0xFF000001)),
    activeTrackColor: WidgetStatePropertyAll(Color(0xFF000002)),
    tickColor: WidgetStatePropertyAll(Color(0xFF000003)),
    activeTickColor: WidgetStatePropertyAll(Color(0xFF000004)),
    thumbColor: WidgetStatePropertyAll(Color(0xFF000005)),
    borderColor: WidgetStatePropertyAll(Color(0xFF000006)),
    shadowColor: WidgetStatePropertyAll(Color(0xFF000007)),
    shadowOffset: WidgetStatePropertyAll(Offset(8, 8)),
    valueIndicatorColor: Color(0xFF000009),
    valueIndicatorTextColor: Color(0xFF00000A),
    borderWidth: 11,
    radius: 12,
    trackHeight: 13,
    thumbSize: 14,
    valueIndicatorTextStyle: TextStyle(fontSize: 15),
    rangeLabelColor: WidgetStatePropertyAll(Color(0xFF000016)),
    rangeLabelTextStyle: TextStyle(fontSize: 17),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      trackColor: b.trackColor,
      activeTrackColor: b.activeTrackColor,
      tickColor: b.tickColor,
      activeTickColor: b.activeTickColor,
      thumbColor: b.thumbColor,
      borderColor: b.borderColor,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      valueIndicatorColor: b.valueIndicatorColor,
      valueIndicatorTextColor: b.valueIndicatorTextColor,
      borderWidth: b.borderWidth,
      radius: b.radius,
      trackHeight: b.trackHeight,
      thumbSize: b.thumbSize,
      valueIndicatorTextStyle: b.valueIndicatorTextStyle,
      rangeLabelColor: b.rangeLabelColor,
      rangeLabelTextStyle: b.rangeLabelTextStyle,
    ),
    withField: {
      'trackColor': () => a.copyWith(trackColor: b.trackColor),
      'activeTrackColor': () =>
          a.copyWith(activeTrackColor: b.activeTrackColor),
      'tickColor': () => a.copyWith(tickColor: b.tickColor),
      'activeTickColor': () => a.copyWith(activeTickColor: b.activeTickColor),
      'thumbColor': () => a.copyWith(thumbColor: b.thumbColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'valueIndicatorColor': () =>
          a.copyWith(valueIndicatorColor: b.valueIndicatorColor),
      'valueIndicatorTextColor': () =>
          a.copyWith(valueIndicatorTextColor: b.valueIndicatorTextColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'trackHeight': () => a.copyWith(trackHeight: b.trackHeight),
      'thumbSize': () => a.copyWith(thumbSize: b.thumbSize),
      'valueIndicatorTextStyle': () =>
          a.copyWith(valueIndicatorTextStyle: b.valueIndicatorTextStyle),
      'rangeLabelColor': () => a.copyWith(rangeLabelColor: b.rangeLabelColor),
      'rangeLabelTextStyle': () =>
          a.copyWith(rangeLabelTextStyle: b.rangeLabelTextStyle),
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
