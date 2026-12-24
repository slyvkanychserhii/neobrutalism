import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoNoticeStyle();
  const b = NeoNoticeStyle(
    backgroundColor: Color(0xFF000001),
    borderColor: Color(0xFF000002),
    borderWidth: 3,
    shadowColor: Color(0xFF000004),
    shadowOffset: Offset(5, 5),
    radius: 6,
    iconWidth: 7,
    iconSize: 8,
    titleColor: Color(0xFF000009),
    titleStyle: TextStyle(fontSize: 10),
    textColor: Color(0xFF00000B),
    textStyle: TextStyle(fontSize: 12),
    padding: EdgeInsets.all(13),
    gap: 14,
    closeColor: WidgetStatePropertyAll(Color(0xFF00000F)),
    focusColor: Color(0xFF000010),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      backgroundColor: b.backgroundColor,
      borderColor: b.borderColor,
      borderWidth: b.borderWidth,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      radius: b.radius,
      iconWidth: b.iconWidth,
      iconSize: b.iconSize,
      titleColor: b.titleColor,
      titleStyle: b.titleStyle,
      textColor: b.textColor,
      textStyle: b.textStyle,
      padding: b.padding,
      gap: b.gap,
      closeColor: b.closeColor,
      focusColor: b.focusColor,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'radius': () => a.copyWith(radius: b.radius),
      'iconWidth': () => a.copyWith(iconWidth: b.iconWidth),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'titleColor': () => a.copyWith(titleColor: b.titleColor),
      'titleStyle': () => a.copyWith(titleStyle: b.titleStyle),
      'textColor': () => a.copyWith(textColor: b.textColor),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
      'padding': () => a.copyWith(padding: b.padding),
      'gap': () => a.copyWith(gap: b.gap),
      'closeColor': () => a.copyWith(closeColor: b.closeColor),
      'focusColor': () => a.copyWith(focusColor: b.focusColor),
    },
    lerp: (a, b, t) => NeoNoticeStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoNoticeStyle.lerp(null, null, 0.5), isNull);
    expect(NeoNoticeStyle.lerp(b, a, 0.4), b);
    expect(NeoNoticeStyle.lerp(b, a, 0.6), a);
  });
}
