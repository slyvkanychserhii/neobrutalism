import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoListTileStyle();
  const b = NeoListTileStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF000001)),
    titleColor: WidgetStatePropertyAll(Color(0xFF000002)),
    subtitleColor: WidgetStatePropertyAll(Color(0xFF000003)),
    iconColor: WidgetStatePropertyAll(Color(0xFF000004)),
    valueColor: WidgetStatePropertyAll(Color(0xFF000005)),
    focusColor: WidgetStatePropertyAll(Color(0xFF000006)),
    padding: EdgeInsets.all(7),
    minHeight: 8,
    gap: 9,
    iconSize: 10,
    titleStyle: TextStyle(fontSize: 11),
    subtitleStyle: TextStyle(fontSize: 12),
    valueStyle: TextStyle(fontSize: 13),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      backgroundColor: b.backgroundColor,
      titleColor: b.titleColor,
      subtitleColor: b.subtitleColor,
      iconColor: b.iconColor,
      valueColor: b.valueColor,
      focusColor: b.focusColor,
      padding: b.padding,
      minHeight: b.minHeight,
      gap: b.gap,
      iconSize: b.iconSize,
      titleStyle: b.titleStyle,
      subtitleStyle: b.subtitleStyle,
      valueStyle: b.valueStyle,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'titleColor': () => a.copyWith(titleColor: b.titleColor),
      'subtitleColor': () => a.copyWith(subtitleColor: b.subtitleColor),
      'iconColor': () => a.copyWith(iconColor: b.iconColor),
      'valueColor': () => a.copyWith(valueColor: b.valueColor),
      'focusColor': () => a.copyWith(focusColor: b.focusColor),
      'padding': () => a.copyWith(padding: b.padding),
      'minHeight': () => a.copyWith(minHeight: b.minHeight),
      'gap': () => a.copyWith(gap: b.gap),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'titleStyle': () => a.copyWith(titleStyle: b.titleStyle),
      'subtitleStyle': () => a.copyWith(subtitleStyle: b.subtitleStyle),
      'valueStyle': () => a.copyWith(valueStyle: b.valueStyle),
    },
    lerp: (a, b, t) => NeoListTileStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoListTileStyle.lerp(null, null, 0.5), isNull);
    expect(NeoListTileStyle.lerp(b, a, 0.4), b);
    expect(NeoListTileStyle.lerp(b, a, 0.6), a);
  });
}
