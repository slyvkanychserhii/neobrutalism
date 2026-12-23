import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoNavigationBarStyle();
  const b = NeoNavigationBarStyle(
    backgroundColor: Color(0xFF000001),
    borderColor: Color(0xFF000002),
    borderWidth: 3,
    itemColor: WidgetStatePropertyAll(Color(0xFF000004)),
    itemBorderColor: WidgetStatePropertyAll(Color(0xFF000005)),
    foregroundColor: WidgetStatePropertyAll(Color(0xFF000006)),
    focusColor: WidgetStatePropertyAll(Color(0xFF000007)),
    itemBorderWidth: 8,
    radius: 9,
    padding: EdgeInsets.all(10),
    itemSpacing: 11,
    itemPadding: EdgeInsets.all(12),
    itemMinHeight: 13,
    iconSize: 14,
    gap: 15,
    badgeInset: 16,
    textStyle: TextStyle(fontSize: 17),
    uppercase: false,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      backgroundColor: b.backgroundColor,
      borderColor: b.borderColor,
      borderWidth: b.borderWidth,
      itemColor: b.itemColor,
      itemBorderColor: b.itemBorderColor,
      foregroundColor: b.foregroundColor,
      focusColor: b.focusColor,
      itemBorderWidth: b.itemBorderWidth,
      radius: b.radius,
      padding: b.padding,
      itemSpacing: b.itemSpacing,
      itemPadding: b.itemPadding,
      itemMinHeight: b.itemMinHeight,
      iconSize: b.iconSize,
      gap: b.gap,
      badgeInset: b.badgeInset,
      textStyle: b.textStyle,
      uppercase: b.uppercase,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'itemColor': () => a.copyWith(itemColor: b.itemColor),
      'itemBorderColor': () => a.copyWith(itemBorderColor: b.itemBorderColor),
      'foregroundColor': () => a.copyWith(foregroundColor: b.foregroundColor),
      'focusColor': () => a.copyWith(focusColor: b.focusColor),
      'itemBorderWidth': () => a.copyWith(itemBorderWidth: b.itemBorderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'padding': () => a.copyWith(padding: b.padding),
      'itemSpacing': () => a.copyWith(itemSpacing: b.itemSpacing),
      'itemPadding': () => a.copyWith(itemPadding: b.itemPadding),
      'itemMinHeight': () => a.copyWith(itemMinHeight: b.itemMinHeight),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'gap': () => a.copyWith(gap: b.gap),
      'badgeInset': () => a.copyWith(badgeInset: b.badgeInset),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
      'uppercase': () => a.copyWith(uppercase: b.uppercase),
    },
    lerp: (a, b, t) => NeoNavigationBarStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoNavigationBarStyle.lerp(null, null, 0.5), isNull);
    expect(NeoNavigationBarStyle.lerp(b, a, 0.4), b);
    expect(NeoNavigationBarStyle.lerp(b, a, 0.6), a);
  });
}
