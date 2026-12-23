import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoAvatarStyle();
  const b = NeoAvatarStyle(
    backgroundColor: Color(0xFF000001),
    foregroundColor: Color(0xFF000002),
    borderColor: Color(0xFF000003),
    borderWidth: 4,
    radius: 5,
    textStyle: TextStyle(fontSize: 6),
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
      textStyle: b.textStyle,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'foregroundColor': () => a.copyWith(foregroundColor: b.foregroundColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
    },
    lerp: (a, b, t) => NeoAvatarStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoAvatarStyle.lerp(null, null, 0.5), isNull);
    expect(NeoAvatarStyle.lerp(b, a, 0.4), b);
    expect(NeoAvatarStyle.lerp(b, a, 0.6), a);
  });
}
