import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoRadioStyle();
  const b = NeoRadioStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF000001)),
    foregroundColor: WidgetStatePropertyAll(Color(0xFF000002)),
    borderColor: WidgetStatePropertyAll(Color(0xFF000003)),
    shadowColor: WidgetStatePropertyAll(Color(0xFF000004)),
    shadowOffset: WidgetStatePropertyAll(Offset(5, 5)),
    labelColor: WidgetStatePropertyAll(Color(0xFF000006)),
    borderWidth: 7,
    size: 8,
    dotSize: 9,
    gap: 10,
    textStyle: TextStyle(fontSize: 11),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      backgroundColor: b.backgroundColor,
      foregroundColor: b.foregroundColor,
      borderColor: b.borderColor,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      labelColor: b.labelColor,
      borderWidth: b.borderWidth,
      size: b.size,
      dotSize: b.dotSize,
      gap: b.gap,
      textStyle: b.textStyle,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'foregroundColor': () => a.copyWith(foregroundColor: b.foregroundColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'labelColor': () => a.copyWith(labelColor: b.labelColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'size': () => a.copyWith(size: b.size),
      'dotSize': () => a.copyWith(dotSize: b.dotSize),
      'gap': () => a.copyWith(gap: b.gap),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
    },
    lerp: (a, b, t) => NeoRadioStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoRadioStyle.lerp(null, null, 0.5), isNull);
    expect(NeoRadioStyle.lerp(b, a, 0.4), b);
    expect(NeoRadioStyle.lerp(b, a, 0.6), a);
  });
}
