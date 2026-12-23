import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoSwitchStyle();
  const b = NeoSwitchStyle(
    trackColor: WidgetStatePropertyAll(Color(0xFF000001)),
    thumbColor: WidgetStatePropertyAll(Color(0xFF000002)),
    borderColor: WidgetStatePropertyAll(Color(0xFF000003)),
    shadowColor: WidgetStatePropertyAll(Color(0xFF000004)),
    shadowOffset: WidgetStatePropertyAll(Offset(5, 5)),
    labelColor: WidgetStatePropertyAll(Color(0xFF000006)),
    borderWidth: 7,
    thumbBorderWidth: 8,
    radius: 9,
    width: 10,
    height: 11,
    thumbInset: 12,
    gap: 13,
    textStyle: TextStyle(fontSize: 14),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      trackColor: b.trackColor,
      thumbColor: b.thumbColor,
      borderColor: b.borderColor,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      labelColor: b.labelColor,
      borderWidth: b.borderWidth,
      thumbBorderWidth: b.thumbBorderWidth,
      radius: b.radius,
      width: b.width,
      height: b.height,
      thumbInset: b.thumbInset,
      gap: b.gap,
      textStyle: b.textStyle,
    ),
    withField: {
      'trackColor': () => a.copyWith(trackColor: b.trackColor),
      'thumbColor': () => a.copyWith(thumbColor: b.thumbColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'labelColor': () => a.copyWith(labelColor: b.labelColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'thumbBorderWidth': () =>
          a.copyWith(thumbBorderWidth: b.thumbBorderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'width': () => a.copyWith(width: b.width),
      'height': () => a.copyWith(height: b.height),
      'thumbInset': () => a.copyWith(thumbInset: b.thumbInset),
      'gap': () => a.copyWith(gap: b.gap),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
    },
    lerp: (a, b, t) => NeoSwitchStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoSwitchStyle.lerp(null, null, 0.5), isNull);
    expect(NeoSwitchStyle.lerp(b, a, 0.4), b);
    expect(NeoSwitchStyle.lerp(b, a, 0.6), a);
  });
}
