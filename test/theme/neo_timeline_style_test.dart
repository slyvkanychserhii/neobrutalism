import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoTimelineStyle();
  const b = NeoTimelineStyle(
    markerSize: 1,
    doneColor: Color(0xFF000002),
    onDoneColor: Color(0xFF000003),
    currentColor: Color(0xFF000004),
    onCurrentColor: Color(0xFF000005),
    upcomingColor: Color(0xFF000006),
    upcomingBorderColor: Color(0xFF000007),
    borderColor: Color(0xFF000008),
    borderWidth: 9,
    shadowColor: Color(0xFF00000A),
    shadowOffset: Offset(11, 11),
    lineColor: Color(0xFF00000C),
    doneLineColor: Color(0xFF00000D),
    lineWidth: 14,
    titleColor: Color(0xFF00000F),
    upcomingTitleColor: Color(0xFF000010),
    titleStyle: TextStyle(fontSize: 17),
    subtitleColor: Color(0xFF000012),
    subtitleStyle: TextStyle(fontSize: 19),
    gap: 20,
    spacing: 21,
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
      upcomingBorderColor: b.upcomingBorderColor,
      borderColor: b.borderColor,
      borderWidth: b.borderWidth,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      lineColor: b.lineColor,
      doneLineColor: b.doneLineColor,
      lineWidth: b.lineWidth,
      titleColor: b.titleColor,
      upcomingTitleColor: b.upcomingTitleColor,
      titleStyle: b.titleStyle,
      subtitleColor: b.subtitleColor,
      subtitleStyle: b.subtitleStyle,
      gap: b.gap,
      spacing: b.spacing,
    ),
    withField: {
      'markerSize': () => a.copyWith(markerSize: b.markerSize),
      'doneColor': () => a.copyWith(doneColor: b.doneColor),
      'onDoneColor': () => a.copyWith(onDoneColor: b.onDoneColor),
      'currentColor': () => a.copyWith(currentColor: b.currentColor),
      'onCurrentColor': () => a.copyWith(onCurrentColor: b.onCurrentColor),
      'upcomingColor': () => a.copyWith(upcomingColor: b.upcomingColor),
      'upcomingBorderColor': () =>
          a.copyWith(upcomingBorderColor: b.upcomingBorderColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'lineColor': () => a.copyWith(lineColor: b.lineColor),
      'doneLineColor': () => a.copyWith(doneLineColor: b.doneLineColor),
      'lineWidth': () => a.copyWith(lineWidth: b.lineWidth),
      'titleColor': () => a.copyWith(titleColor: b.titleColor),
      'upcomingTitleColor': () =>
          a.copyWith(upcomingTitleColor: b.upcomingTitleColor),
      'titleStyle': () => a.copyWith(titleStyle: b.titleStyle),
      'subtitleColor': () => a.copyWith(subtitleColor: b.subtitleColor),
      'subtitleStyle': () => a.copyWith(subtitleStyle: b.subtitleStyle),
      'gap': () => a.copyWith(gap: b.gap),
      'spacing': () => a.copyWith(spacing: b.spacing),
    },
    lerp: (a, b, t) => NeoTimelineStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoTimelineStyle.lerp(null, null, 0.5), isNull);
    expect(NeoTimelineStyle.lerp(b, a, 0.4), b);
    expect(NeoTimelineStyle.lerp(b, a, 0.6), a);
  });
}
