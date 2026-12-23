import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoTextFieldStyle();
  const b = NeoTextFieldStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF000001)),
    foregroundColor: WidgetStatePropertyAll(Color(0xFF000002)),
    hintColor: WidgetStatePropertyAll(Color(0xFF000003)),
    borderColor: WidgetStatePropertyAll(Color(0xFF000004)),
    shadowColor: WidgetStatePropertyAll(Color(0xFF000005)),
    shadowOffset: WidgetStatePropertyAll(Offset(6, 6)),
    iconColor: WidgetStatePropertyAll(Color(0xFF000007)),
    labelColor: WidgetStatePropertyAll(Color(0xFF000008)),
    helperColor: WidgetStatePropertyAll(Color(0xFF000009)),
    cursorColor: Color(0xFF00000A),
    selectionColor: Color(0xFF00000B),
    handleColor: Color(0xFF00000C),
    borderWidth: 13,
    radius: 14,
    padding: EdgeInsets.all(15),
    minHeight: 16,
    gap: 17,
    iconSize: 18,
    textStyle: TextStyle(fontSize: 19),
    labelStyle: TextStyle(fontSize: 20),
    helperStyle: TextStyle(fontSize: 21),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      backgroundColor: b.backgroundColor,
      foregroundColor: b.foregroundColor,
      hintColor: b.hintColor,
      borderColor: b.borderColor,
      shadowColor: b.shadowColor,
      shadowOffset: b.shadowOffset,
      iconColor: b.iconColor,
      labelColor: b.labelColor,
      helperColor: b.helperColor,
      cursorColor: b.cursorColor,
      selectionColor: b.selectionColor,
      handleColor: b.handleColor,
      borderWidth: b.borderWidth,
      radius: b.radius,
      padding: b.padding,
      minHeight: b.minHeight,
      gap: b.gap,
      iconSize: b.iconSize,
      textStyle: b.textStyle,
      labelStyle: b.labelStyle,
      helperStyle: b.helperStyle,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'foregroundColor': () => a.copyWith(foregroundColor: b.foregroundColor),
      'hintColor': () => a.copyWith(hintColor: b.hintColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'iconColor': () => a.copyWith(iconColor: b.iconColor),
      'labelColor': () => a.copyWith(labelColor: b.labelColor),
      'helperColor': () => a.copyWith(helperColor: b.helperColor),
      'cursorColor': () => a.copyWith(cursorColor: b.cursorColor),
      'selectionColor': () => a.copyWith(selectionColor: b.selectionColor),
      'handleColor': () => a.copyWith(handleColor: b.handleColor),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'padding': () => a.copyWith(padding: b.padding),
      'minHeight': () => a.copyWith(minHeight: b.minHeight),
      'gap': () => a.copyWith(gap: b.gap),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
      'labelStyle': () => a.copyWith(labelStyle: b.labelStyle),
      'helperStyle': () => a.copyWith(helperStyle: b.helperStyle),
    },
    lerp: (a, b, t) => NeoTextFieldStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoTextFieldStyle.lerp(null, null, 0.5), isNull);
    expect(NeoTextFieldStyle.lerp(b, a, 0.4), b);
    expect(NeoTextFieldStyle.lerp(b, a, 0.6), a);
  });
}
