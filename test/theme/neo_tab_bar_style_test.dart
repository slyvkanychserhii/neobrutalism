import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoTabBarStyle();
  const b = NeoTabBarStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF000001)),
    foregroundColor: WidgetStatePropertyAll(Color(0xFF000002)),
    focusColor: WidgetStatePropertyAll(Color(0xFF000003)),
    indicatorColor: WidgetStatePropertyAll(Color(0xFF000004)),
    dividerColor: Color(0xFF000005),
    indicatorHeight: 6,
    dividerHeight: 7,
    padding: EdgeInsets.all(8),
    minHeight: 9,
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
      focusColor: b.focusColor,
      indicatorColor: b.indicatorColor,
      dividerColor: b.dividerColor,
      indicatorHeight: b.indicatorHeight,
      dividerHeight: b.dividerHeight,
      padding: b.padding,
      minHeight: b.minHeight,
      iconSize: b.iconSize,
      gap: b.gap,
      textStyle: b.textStyle,
      uppercase: b.uppercase,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'foregroundColor': () => a.copyWith(foregroundColor: b.foregroundColor),
      'focusColor': () => a.copyWith(focusColor: b.focusColor),
      'indicatorColor': () => a.copyWith(indicatorColor: b.indicatorColor),
      'dividerColor': () => a.copyWith(dividerColor: b.dividerColor),
      'indicatorHeight': () => a.copyWith(indicatorHeight: b.indicatorHeight),
      'dividerHeight': () => a.copyWith(dividerHeight: b.dividerHeight),
      'padding': () => a.copyWith(padding: b.padding),
      'minHeight': () => a.copyWith(minHeight: b.minHeight),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'gap': () => a.copyWith(gap: b.gap),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
      'uppercase': () => a.copyWith(uppercase: b.uppercase),
    },
    lerp: (a, b, t) => NeoTabBarStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoTabBarStyle.lerp(null, null, 0.5), isNull);
    expect(NeoTabBarStyle.lerp(b, a, 0.4), b);
    expect(NeoTabBarStyle.lerp(b, a, 0.6), a);
  });
}
