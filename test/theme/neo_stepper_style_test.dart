import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoStepperStyle();
  const b = NeoStepperStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF000001)),
    borderColor: WidgetStatePropertyAll(Color(0xFF000002)),
    borderWidth: 3,
    radius: 4,
    padding: EdgeInsets.all(5),
    compactPadding: EdgeInsets.all(6),
    labelColor: WidgetStatePropertyAll(Color(0xFF000007)),
    labelStyle: TextStyle(fontSize: 8),
    valueColor: WidgetStatePropertyAll(Color(0xFF000009)),
    valueStyle: TextStyle(fontSize: 10),
    compactValueStyle: TextStyle(fontSize: 11),
    compactValueWidth: 12,
    gap: 13,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      backgroundColor: b.backgroundColor,
      borderColor: b.borderColor,
      borderWidth: b.borderWidth,
      radius: b.radius,
      padding: b.padding,
      compactPadding: b.compactPadding,
      labelColor: b.labelColor,
      labelStyle: b.labelStyle,
      valueColor: b.valueColor,
      valueStyle: b.valueStyle,
      compactValueStyle: b.compactValueStyle,
      compactValueWidth: b.compactValueWidth,
      gap: b.gap,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'padding': () => a.copyWith(padding: b.padding),
      'compactPadding': () => a.copyWith(compactPadding: b.compactPadding),
      'labelColor': () => a.copyWith(labelColor: b.labelColor),
      'labelStyle': () => a.copyWith(labelStyle: b.labelStyle),
      'valueColor': () => a.copyWith(valueColor: b.valueColor),
      'valueStyle': () => a.copyWith(valueStyle: b.valueStyle),
      'compactValueStyle': () =>
          a.copyWith(compactValueStyle: b.compactValueStyle),
      'compactValueWidth': () =>
          a.copyWith(compactValueWidth: b.compactValueWidth),
      'gap': () => a.copyWith(gap: b.gap),
    },
    lerp: (a, b, t) => NeoStepperStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoStepperStyle.lerp(null, null, 0.5), isNull);
    expect(NeoStepperStyle.lerp(b, a, 0.4), b);
    expect(NeoStepperStyle.lerp(b, a, 0.6), a);
  });
}
