import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoToastStyle();
  const b = NeoToastStyle(
    backgroundColor: Color(0xFF000001),
    foregroundColor: Color(0xFF000002),
    borderColor: Color(0xFF000003),
    shadowColor: Color(0xFF000004),
    shadowOffset: Offset(6, 6),
    borderWidth: 7,
    radius: 8,
    padding: EdgeInsets.all(9),
    margin: EdgeInsets.all(10),
    maxWidth: 11,
    gap: 12,
    iconSize: 13,
    textStyle: TextStyle(fontSize: 14),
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
      margin: b.margin,
      maxWidth: b.maxWidth,
      gap: b.gap,
      iconSize: b.iconSize,
      textStyle: b.textStyle,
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
      'margin': () => a.copyWith(margin: b.margin),
      'maxWidth': () => a.copyWith(maxWidth: b.maxWidth),
      'gap': () => a.copyWith(gap: b.gap),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
    },
    lerp: (a, b, t) => NeoToastStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoToastStyle.lerp(null, null, 0.5), isNull);
    expect(NeoToastStyle.lerp(b, a, 0.4), b);
    expect(NeoToastStyle.lerp(b, a, 0.6), a);
  });
}
