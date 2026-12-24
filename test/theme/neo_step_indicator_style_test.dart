import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoStepIndicatorStyle();
  const b = NeoStepIndicatorStyle(
    markerSize: 1,
    doneColor: WidgetStatePropertyAll(Color(0xFF000002)),
    onDoneColor: Color(0xFF000003),
    currentColor: Color(0xFF000004),
    onCurrentColor: Color(0xFF000005),
    upcomingColor: Color(0xFF000006),
    onUpcomingColor: Color(0xFF000007),
    upcomingBorderColor: Color(0xFF000008),
    borderColor: Color(0xFF000009),
    borderWidth: 10,
    shadowColor: Color(0xFF00000B),
    shadowOffset: Offset(12, 12),
    lineColor: Color(0xFF00000D),
    doneLineColor: Color(0xFF00000E),
    lineWidth: 15,
    numberStyle: TextStyle(fontSize: 16),
    titleColor: Color(0xFF000011),
    upcomingTitleColor: Color(0xFF000012),
    titleStyle: TextStyle(fontSize: 19),
    titleGap: 20,
    focusColor: Color(0xFF000015),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      markerSize: b.markerSize,
      doneColor: b.doneColor,
      onDoneColor: b.onDoneColor,
      currentColor: b.currentColor,
      onCurrentColor: b.onCurrentColor,
      upcomingColor: b.upcomingColor,
      onUpcomingColor: b.onUpcomingColor,
      upcomingBorderColor: b.upcomingBorderColor,
      borderColor: b.borderColor,
      borderWidth: b.borderWidth,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      lineColor: b.lineColor,
      doneLineColor: b.doneLineColor,
      lineWidth: b.lineWidth,
      numberStyle: b.numberStyle,
      titleColor: b.titleColor,
      upcomingTitleColor: b.upcomingTitleColor,
      titleStyle: b.titleStyle,
      titleGap: b.titleGap,
      focusColor: b.focusColor,
    ),
    withField: {
      'markerSize': () => a.copyWith(markerSize: b.markerSize),
      'doneColor': () => a.copyWith(doneColor: b.doneColor),
      'onDoneColor': () => a.copyWith(onDoneColor: b.onDoneColor),
      'currentColor': () => a.copyWith(currentColor: b.currentColor),
      'onCurrentColor': () => a.copyWith(onCurrentColor: b.onCurrentColor),
      'upcomingColor': () => a.copyWith(upcomingColor: b.upcomingColor),
      'onUpcomingColor': () => a.copyWith(onUpcomingColor: b.onUpcomingColor),
      'upcomingBorderColor': () =>
          a.copyWith(upcomingBorderColor: b.upcomingBorderColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'lineColor': () => a.copyWith(lineColor: b.lineColor),
      'doneLineColor': () => a.copyWith(doneLineColor: b.doneLineColor),
      'lineWidth': () => a.copyWith(lineWidth: b.lineWidth),
      'numberStyle': () => a.copyWith(numberStyle: b.numberStyle),
      'titleColor': () => a.copyWith(titleColor: b.titleColor),
      'upcomingTitleColor': () =>
          a.copyWith(upcomingTitleColor: b.upcomingTitleColor),
      'titleStyle': () => a.copyWith(titleStyle: b.titleStyle),
      'titleGap': () => a.copyWith(titleGap: b.titleGap),
      'focusColor': () => a.copyWith(focusColor: b.focusColor),
    },
    lerp: (a, b, t) => NeoStepIndicatorStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoStepIndicatorStyle.lerp(null, null, 0.5), isNull);
    expect(NeoStepIndicatorStyle.lerp(b, a, 0.4), b);
    expect(NeoStepIndicatorStyle.lerp(b, a, 0.6), a);
  });
}
