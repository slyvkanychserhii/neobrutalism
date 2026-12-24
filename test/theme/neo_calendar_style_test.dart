import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoCalendarStyle();
  const b = NeoCalendarStyle(
    dayColor: WidgetStatePropertyAll(Color(0xFF000001)),
    dayForegroundColor: WidgetStatePropertyAll(Color(0xFF000002)),
    dayBorderColor: WidgetStatePropertyAll(Color(0xFF000003)),
    todayBorderColor: Color(0xFF000004),
    dayBorderWidth: 5,
    focusColor: Color(0xFF000006),
    dayTextStyle: TextStyle(fontSize: 7),
    dayMinHeight: 8,
    daySpacing: 9,
    weekdayColor: Color(0xFF00000A),
    weekdayStyle: TextStyle(fontSize: 11),
    headerColor: Color(0xFF00000C),
    headerStyle: TextStyle(fontSize: 13),
    gap: 14,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      dayColor: b.dayColor,
      dayForegroundColor: b.dayForegroundColor,
      dayBorderColor: b.dayBorderColor,
      todayBorderColor: b.todayBorderColor,
      dayBorderWidth: b.dayBorderWidth,
      focusColor: b.focusColor,
      dayTextStyle: b.dayTextStyle,
      dayMinHeight: b.dayMinHeight,
      daySpacing: b.daySpacing,
      weekdayColor: b.weekdayColor,
      weekdayStyle: b.weekdayStyle,
      headerColor: b.headerColor,
      headerStyle: b.headerStyle,
      gap: b.gap,
    ),
    withField: {
      'dayColor': () => a.copyWith(dayColor: b.dayColor),
      'dayForegroundColor': () =>
          a.copyWith(dayForegroundColor: b.dayForegroundColor),
      'dayBorderColor': () => a.copyWith(dayBorderColor: b.dayBorderColor),
      'todayBorderColor': () =>
          a.copyWith(todayBorderColor: b.todayBorderColor),
      'dayBorderWidth': () => a.copyWith(dayBorderWidth: b.dayBorderWidth),
      'focusColor': () => a.copyWith(focusColor: b.focusColor),
      'dayTextStyle': () => a.copyWith(dayTextStyle: b.dayTextStyle),
      'dayMinHeight': () => a.copyWith(dayMinHeight: b.dayMinHeight),
      'daySpacing': () => a.copyWith(daySpacing: b.daySpacing),
      'weekdayColor': () => a.copyWith(weekdayColor: b.weekdayColor),
      'weekdayStyle': () => a.copyWith(weekdayStyle: b.weekdayStyle),
      'headerColor': () => a.copyWith(headerColor: b.headerColor),
      'headerStyle': () => a.copyWith(headerStyle: b.headerStyle),
      'gap': () => a.copyWith(gap: b.gap),
    },
    lerp: (a, b, t) => NeoCalendarStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoCalendarStyle.lerp(null, null, 0.5), isNull);
    expect(NeoCalendarStyle.lerp(b, a, 0.4), b);
    expect(NeoCalendarStyle.lerp(b, a, 0.6), a);
  });
}
