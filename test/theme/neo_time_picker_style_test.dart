import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoTimePickerStyle();
  const b = NeoTimePickerStyle(
    textColor: Color(0xFF000001),
    selectedTextColor: Color(0xFF000002),
    textStyle: TextStyle(fontSize: 3),
    selectionColor: Color(0xFF000004),
    selectionBorderColor: Color(0xFF000005),
    selectionBorderWidth: 6,
    focusColor: Color(0xFF000007),
    labelColor: Color(0xFF000008),
    labelStyle: TextStyle(fontSize: 9),
    itemExtent: 10,
    labelGap: 11,
    wheelGap: 12,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      textColor: b.textColor,
      selectedTextColor: b.selectedTextColor,
      textStyle: b.textStyle,
      selectionColor: b.selectionColor,
      selectionBorderColor: b.selectionBorderColor,
      selectionBorderWidth: b.selectionBorderWidth,
      focusColor: b.focusColor,
      labelColor: b.labelColor,
      labelStyle: b.labelStyle,
      itemExtent: b.itemExtent,
      labelGap: b.labelGap,
      wheelGap: b.wheelGap,
    ),
    withField: {
      'textColor': () => a.copyWith(textColor: b.textColor),
      'selectedTextColor': () =>
          a.copyWith(selectedTextColor: b.selectedTextColor),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
      'selectionColor': () => a.copyWith(selectionColor: b.selectionColor),
      'selectionBorderColor': () =>
          a.copyWith(selectionBorderColor: b.selectionBorderColor),
      'selectionBorderWidth': () =>
          a.copyWith(selectionBorderWidth: b.selectionBorderWidth),
      'focusColor': () => a.copyWith(focusColor: b.focusColor),
      'labelColor': () => a.copyWith(labelColor: b.labelColor),
      'labelStyle': () => a.copyWith(labelStyle: b.labelStyle),
      'itemExtent': () => a.copyWith(itemExtent: b.itemExtent),
      'labelGap': () => a.copyWith(labelGap: b.labelGap),
      'wheelGap': () => a.copyWith(wheelGap: b.wheelGap),
    },
    lerp: (a, b, t) => NeoTimePickerStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoTimePickerStyle.lerp(null, null, 0.5), isNull);
    expect(NeoTimePickerStyle.lerp(b, a, 0.4), b);
    expect(NeoTimePickerStyle.lerp(b, a, 0.6), a);
  });
}
