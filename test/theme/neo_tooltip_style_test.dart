import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoTooltipStyle();
  const b = NeoTooltipStyle(
    backgroundColor: Color(0xFF000001),
    foregroundColor: Color(0xFF000002),
    borderColor: Color(0xFF000003),
    shadowColor: Color(0xFF000004),
    shadowOffset: Offset(5, 5),
    borderWidth: 6,
    radius: 7,
    padding: EdgeInsets.all(8),
    gap: 9,
    margin: 10,
    maxWidth: 11,
    textStyle: TextStyle(fontSize: 12),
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
      gap: b.gap,
      margin: b.margin,
      maxWidth: b.maxWidth,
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
      'gap': () => a.copyWith(gap: b.gap),
      'margin': () => a.copyWith(margin: b.margin),
      'maxWidth': () => a.copyWith(maxWidth: b.maxWidth),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
    },
    lerp: (a, b, t) => NeoTooltipStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoTooltipStyle.lerp(null, null, 0.5), isNull);
    expect(NeoTooltipStyle.lerp(b, a, 0.4), b);
    expect(NeoTooltipStyle.lerp(b, a, 0.6), a);
  });
}
