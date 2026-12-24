import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoBarChartStyle();
  const b = NeoBarChartStyle(
    barColor: Color(0xFF000001),
    highlightColor: Color(0xFF000002),
    barBorderColor: Color(0xFF000003),
    barBorderWidth: 4,
    valueColor: Color(0xFF000005),
    valueStyle: TextStyle(fontSize: 6),
    labelColor: Color(0xFF000007),
    labelStyle: TextStyle(fontSize: 8),
    baselineColor: Color(0xFF000009),
    baselineWidth: 10,
    barSpacing: 11,
    minBarHeight: 12,
    valueGap: 13,
    labelGap: 14,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      barColor: b.barColor,
      highlightColor: b.highlightColor,
      barBorderColor: b.barBorderColor,
      barBorderWidth: b.barBorderWidth,
      valueColor: b.valueColor,
      valueStyle: b.valueStyle,
      labelColor: b.labelColor,
      labelStyle: b.labelStyle,
      baselineColor: b.baselineColor,
      baselineWidth: b.baselineWidth,
      barSpacing: b.barSpacing,
      minBarHeight: b.minBarHeight,
      valueGap: b.valueGap,
      labelGap: b.labelGap,
    ),
    withField: {
      'barColor': () => a.copyWith(barColor: b.barColor),
      'highlightColor': () => a.copyWith(highlightColor: b.highlightColor),
      'barBorderColor': () => a.copyWith(barBorderColor: b.barBorderColor),
      'barBorderWidth': () => a.copyWith(barBorderWidth: b.barBorderWidth),
      'valueColor': () => a.copyWith(valueColor: b.valueColor),
      'valueStyle': () => a.copyWith(valueStyle: b.valueStyle),
      'labelColor': () => a.copyWith(labelColor: b.labelColor),
      'labelStyle': () => a.copyWith(labelStyle: b.labelStyle),
      'baselineColor': () => a.copyWith(baselineColor: b.baselineColor),
      'baselineWidth': () => a.copyWith(baselineWidth: b.baselineWidth),
      'barSpacing': () => a.copyWith(barSpacing: b.barSpacing),
      'minBarHeight': () => a.copyWith(minBarHeight: b.minBarHeight),
      'valueGap': () => a.copyWith(valueGap: b.valueGap),
      'labelGap': () => a.copyWith(labelGap: b.labelGap),
    },
    lerp: (a, b, t) => NeoBarChartStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoBarChartStyle.lerp(null, null, 0.5), isNull);
    expect(NeoBarChartStyle.lerp(b, a, 0.4), b);
    expect(NeoBarChartStyle.lerp(b, a, 0.6), a);
  });
}
