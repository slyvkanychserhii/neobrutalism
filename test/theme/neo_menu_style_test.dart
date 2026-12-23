import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoMenuStyle();
  const b = NeoMenuStyle(
    backgroundColor: Color(0xFF000001),
    borderColor: Color(0xFF000002),
    shadowColor: Color(0xFF000003),
    shadowOffset: Offset(4, 4),
    itemColor: WidgetStatePropertyAll(Color(0xFF000005)),
    itemForegroundColor: WidgetStatePropertyAll(Color(0xFF000006)),
    borderWidth: 7,
    radius: 8,
    itemPadding: EdgeInsets.all(9),
    itemMinHeight: 10,
    maxHeight: 11,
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
      borderColor: b.borderColor,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      itemColor: b.itemColor,
      itemForegroundColor: b.itemForegroundColor,
      borderWidth: b.borderWidth,
      radius: b.radius,
      itemPadding: b.itemPadding,
      itemMinHeight: b.itemMinHeight,
      maxHeight: b.maxHeight,
      gap: b.gap,
      iconSize: b.iconSize,
      textStyle: b.textStyle,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'itemColor': () => a.copyWith(itemColor: b.itemColor),
      'itemForegroundColor': () =>
          a.copyWith(itemForegroundColor: b.itemForegroundColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'itemPadding': () => a.copyWith(itemPadding: b.itemPadding),
      'itemMinHeight': () => a.copyWith(itemMinHeight: b.itemMinHeight),
      'maxHeight': () => a.copyWith(maxHeight: b.maxHeight),
      'gap': () => a.copyWith(gap: b.gap),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
    },
    lerp: (a, b, t) => NeoMenuStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoMenuStyle.lerp(null, null, 0.5), isNull);
    expect(NeoMenuStyle.lerp(b, a, 0.4), b);
    expect(NeoMenuStyle.lerp(b, a, 0.6), a);
  });
}
