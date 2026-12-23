import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoListGroupStyle();
  const b = NeoListGroupStyle(
    backgroundColor: Color(0xFF000001),
    borderColor: Color(0xFF000002),
    dividerColor: Color(0xFF000003),
    shadowColor: Color(0xFF000004),
    titleColor: Color(0xFF000005),
    shadowOffset: Offset(6, 6),
    borderWidth: 7,
    dividerWidth: 8,
    radius: 9,
    titleGap: 10,
    titleStyle: TextStyle(fontSize: 11),
    uppercase: false,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      backgroundColor: b.backgroundColor,
      borderColor: b.borderColor,
      dividerColor: b.dividerColor,
      shadowColor: b.shadowColor,
      titleColor: b.titleColor,
      shadowOffset: b.shadowOffset,
      borderWidth: b.borderWidth,
      dividerWidth: b.dividerWidth,
      radius: b.radius,
      titleGap: b.titleGap,
      titleStyle: b.titleStyle,
      uppercase: b.uppercase,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'dividerColor': () => a.copyWith(dividerColor: b.dividerColor),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'titleColor': () => a.copyWith(titleColor: b.titleColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'dividerWidth': () => a.copyWith(dividerWidth: b.dividerWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'titleGap': () => a.copyWith(titleGap: b.titleGap),
      'titleStyle': () => a.copyWith(titleStyle: b.titleStyle),
      'uppercase': () => a.copyWith(uppercase: b.uppercase),
    },
    lerp: (a, b, t) => NeoListGroupStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoListGroupStyle.lerp(null, null, 0.5), isNull);
    expect(NeoListGroupStyle.lerp(b, a, 0.4), b);
    expect(NeoListGroupStyle.lerp(b, a, 0.6), a);
  });
}
