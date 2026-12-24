import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoTableStyle();
  const b = NeoTableStyle(
    headerColor: WidgetStatePropertyAll(Color(0xFF000001)),
    headerTextColor: WidgetStatePropertyAll(Color(0xFF000002)),
    headerTextStyle: TextStyle(fontSize: 3),
    rowColor: Color(0xFF000004),
    alternateRowColor: Color(0xFF000005),
    textColor: Color(0xFF000006),
    textStyle: TextStyle(fontSize: 7),
    firstColumnTextStyle: TextStyle(fontSize: 8),
    borderColor: Color(0xFF000009),
    borderWidth: 10,
    dividerColor: Color(0xFF00000B),
    dividerWidth: 12,
    shadowColor: Color(0xFF00000D),
    shadowOffset: Offset(14, 14),
    radius: 15,
    cellPadding: EdgeInsets.all(16),
    minRowHeight: 17,
    sortIconSize: 18,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      headerColor: b.headerColor,
      headerTextColor: b.headerTextColor,
      headerTextStyle: b.headerTextStyle,
      rowColor: b.rowColor,
      alternateRowColor: b.alternateRowColor,
      textColor: b.textColor,
      textStyle: b.textStyle,
      firstColumnTextStyle: b.firstColumnTextStyle,
      borderColor: b.borderColor,
      borderWidth: b.borderWidth,
      dividerColor: b.dividerColor,
      dividerWidth: b.dividerWidth,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      radius: b.radius,
      cellPadding: b.cellPadding,
      minRowHeight: b.minRowHeight,
      sortIconSize: b.sortIconSize,
    ),
    withField: {
      'headerColor': () => a.copyWith(headerColor: b.headerColor),
      'headerTextColor': () => a.copyWith(headerTextColor: b.headerTextColor),
      'headerTextStyle': () => a.copyWith(headerTextStyle: b.headerTextStyle),
      'rowColor': () => a.copyWith(rowColor: b.rowColor),
      'alternateRowColor': () =>
          a.copyWith(alternateRowColor: b.alternateRowColor),
      'textColor': () => a.copyWith(textColor: b.textColor),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
      'firstColumnTextStyle': () =>
          a.copyWith(firstColumnTextStyle: b.firstColumnTextStyle),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'dividerColor': () => a.copyWith(dividerColor: b.dividerColor),
      'dividerWidth': () => a.copyWith(dividerWidth: b.dividerWidth),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'radius': () => a.copyWith(radius: b.radius),
      'cellPadding': () => a.copyWith(cellPadding: b.cellPadding),
      'minRowHeight': () => a.copyWith(minRowHeight: b.minRowHeight),
      'sortIconSize': () => a.copyWith(sortIconSize: b.sortIconSize),
    },
    lerp: (a, b, t) => NeoTableStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoTableStyle.lerp(null, null, 0.5), isNull);
    expect(NeoTableStyle.lerp(b, a, 0.4), b);
    expect(NeoTableStyle.lerp(b, a, 0.6), a);
  });
}
