import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoChipStyle();
  const b = NeoChipStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF000001)),
    foregroundColor: WidgetStatePropertyAll(Color(0xFF000002)),
    borderColor: WidgetStatePropertyAll(Color(0xFF000003)),
    shadowColor: WidgetStatePropertyAll(Color(0xFF000004)),
    shadowOffset: WidgetStatePropertyAll(Offset(5, 5)),
    borderWidth: 6,
    radius: 7,
    padding: EdgeInsets.all(8),
    height: 9,
    iconSize: 10,
    gap: 11,
    textStyle: TextStyle(fontSize: 12),
    uppercase: false,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      backgroundColor: b.backgroundColor,
      foregroundColor: b.foregroundColor,
      borderColor: b.borderColor,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      borderWidth: b.borderWidth,
      radius: b.radius,
      padding: b.padding,
      height: b.height,
      iconSize: b.iconSize,
      gap: b.gap,
      textStyle: b.textStyle,
      uppercase: b.uppercase,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'foregroundColor': () => a.copyWith(foregroundColor: b.foregroundColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'padding': () => a.copyWith(padding: b.padding),
      'height': () => a.copyWith(height: b.height),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'gap': () => a.copyWith(gap: b.gap),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
      'uppercase': () => a.copyWith(uppercase: b.uppercase),
    },
    lerp: (a, b, t) => NeoChipStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoChipStyle.lerp(null, null, 0.5), isNull);
    expect(NeoChipStyle.lerp(b, a, 0.4), b);
    expect(NeoChipStyle.lerp(b, a, 0.6), a);
  });
}
