import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoBadgeStyle();
  const b = NeoBadgeStyle(
    backgroundColor: Color(0xFF000001),
    foregroundColor: Color(0xFF000002),
    borderColor: Color(0xFF000003),
    borderWidth: 4,
    radius: 5,
    padding: EdgeInsets.all(6),
    size: 7,
    dotSize: 8,
    iconSize: 9,
    gap: 10,
    textStyle: TextStyle(fontSize: 11),
    uppercase: false,
    offset: Offset(13, 13),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      backgroundColor: b.backgroundColor,
      foregroundColor: b.foregroundColor,
      borderColor: b.borderColor,
      borderWidth: b.borderWidth,
      radius: b.radius,
      padding: b.padding,
      size: b.size,
      dotSize: b.dotSize,
      iconSize: b.iconSize,
      gap: b.gap,
      textStyle: b.textStyle,
      uppercase: b.uppercase,
      offset: b.offset,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'foregroundColor': () => a.copyWith(foregroundColor: b.foregroundColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'padding': () => a.copyWith(padding: b.padding),
      'size': () => a.copyWith(size: b.size),
      'dotSize': () => a.copyWith(dotSize: b.dotSize),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'gap': () => a.copyWith(gap: b.gap),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
      'uppercase': () => a.copyWith(uppercase: b.uppercase),
      'offset': () => a.copyWith(offset: b.offset),
    },
    lerp: (a, b, t) => NeoBadgeStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoBadgeStyle.lerp(null, null, 0.5), isNull);
    expect(NeoBadgeStyle.lerp(b, a, 0.4), b);
    expect(NeoBadgeStyle.lerp(b, a, 0.6), a);
  });
}
