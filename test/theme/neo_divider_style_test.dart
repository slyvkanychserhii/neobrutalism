import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoDividerStyle();
  const b = NeoDividerStyle(
    color: Color(0xFF000001),
    thickness: 2,
    space: 3,
    labelStyle: TextStyle(fontSize: 4),
    gap: 5,
    uppercase: false,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      color: b.color,
      thickness: b.thickness,
      space: b.space,
      labelStyle: b.labelStyle,
      gap: b.gap,
      uppercase: b.uppercase,
    ),
    withField: {
      'color': () => a.copyWith(color: b.color),
      'thickness': () => a.copyWith(thickness: b.thickness),
      'space': () => a.copyWith(space: b.space),
      'labelStyle': () => a.copyWith(labelStyle: b.labelStyle),
      'gap': () => a.copyWith(gap: b.gap),
      'uppercase': () => a.copyWith(uppercase: b.uppercase),
    },
    lerp: (a, b, t) => NeoDividerStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoDividerStyle.lerp(null, null, 0.5), isNull);
    expect(NeoDividerStyle.lerp(b, a, 0.4), b);
    expect(NeoDividerStyle.lerp(b, a, 0.6), a);
  });
}
