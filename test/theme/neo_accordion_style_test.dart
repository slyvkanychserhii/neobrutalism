import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoAccordionStyle();
  const b = NeoAccordionStyle(
    headerColor: WidgetStatePropertyAll(Color(0xFF000001)),
    headerForegroundColor: WidgetStatePropertyAll(Color(0xFF000002)),
    subtitleColor: WidgetStatePropertyAll(Color(0xFF000003)),
    focusColor: WidgetStatePropertyAll(Color(0xFF000004)),
    backgroundColor: Color(0xFF000005),
    borderColor: Color(0xFF000006),
    shadowColor: Color(0xFF000007),
    shadowOffset: Offset(8, 8),
    borderWidth: 9,
    radius: 10,
    headerPadding: EdgeInsets.all(11),
    headerMinHeight: 12,
    contentPadding: EdgeInsets.all(13),
    gap: 14,
    iconSize: 15,
    titleStyle: TextStyle(fontSize: 16),
    subtitleStyle: TextStyle(fontSize: 17),
    contentTextStyle: TextStyle(fontSize: 18),
    uppercase: false,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      headerColor: b.headerColor,
      headerForegroundColor: b.headerForegroundColor,
      subtitleColor: b.subtitleColor,
      focusColor: b.focusColor,
      backgroundColor: b.backgroundColor,
      borderColor: b.borderColor,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      borderWidth: b.borderWidth,
      radius: b.radius,
      headerPadding: b.headerPadding,
      headerMinHeight: b.headerMinHeight,
      contentPadding: b.contentPadding,
      gap: b.gap,
      iconSize: b.iconSize,
      titleStyle: b.titleStyle,
      subtitleStyle: b.subtitleStyle,
      contentTextStyle: b.contentTextStyle,
      uppercase: b.uppercase,
    ),
    withField: {
      'headerColor': () => a.copyWith(headerColor: b.headerColor),
      'headerForegroundColor': () =>
          a.copyWith(headerForegroundColor: b.headerForegroundColor),
      'subtitleColor': () => a.copyWith(subtitleColor: b.subtitleColor),
      'focusColor': () => a.copyWith(focusColor: b.focusColor),
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'headerPadding': () => a.copyWith(headerPadding: b.headerPadding),
      'headerMinHeight': () => a.copyWith(headerMinHeight: b.headerMinHeight),
      'contentPadding': () => a.copyWith(contentPadding: b.contentPadding),
      'gap': () => a.copyWith(gap: b.gap),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'titleStyle': () => a.copyWith(titleStyle: b.titleStyle),
      'subtitleStyle': () => a.copyWith(subtitleStyle: b.subtitleStyle),
      'contentTextStyle': () =>
          a.copyWith(contentTextStyle: b.contentTextStyle),
      'uppercase': () => a.copyWith(uppercase: b.uppercase),
    },
    lerp: (a, b, t) => NeoAccordionStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoAccordionStyle.lerp(null, null, 0.5), isNull);
    expect(NeoAccordionStyle.lerp(b, a, 0.4), b);
    expect(NeoAccordionStyle.lerp(b, a, 0.6), a);
  });
}
