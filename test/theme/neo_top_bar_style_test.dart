import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoTopBarStyle();
  const b = NeoTopBarStyle(
    titleColor: Color(0xFF000001),
    titleStyle: TextStyle(fontSize: 2),
    padding: EdgeInsets.all(3),
    minHeight: 4,
    gap: 5,
    actionSpacing: 6,
    uppercase: false,
    fitTitle: false,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      titleColor: b.titleColor,
      titleStyle: b.titleStyle,
      padding: b.padding,
      minHeight: b.minHeight,
      gap: b.gap,
      actionSpacing: b.actionSpacing,
      uppercase: b.uppercase,
      fitTitle: b.fitTitle,
    ),
    withField: {
      'titleColor': () => a.copyWith(titleColor: b.titleColor),
      'titleStyle': () => a.copyWith(titleStyle: b.titleStyle),
      'padding': () => a.copyWith(padding: b.padding),
      'minHeight': () => a.copyWith(minHeight: b.minHeight),
      'gap': () => a.copyWith(gap: b.gap),
      'actionSpacing': () => a.copyWith(actionSpacing: b.actionSpacing),
      'uppercase': () => a.copyWith(uppercase: b.uppercase),
      'fitTitle': () => a.copyWith(fitTitle: b.fitTitle),
    },
    lerp: (a, b, t) => NeoTopBarStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoTopBarStyle.lerp(null, null, 0.5), isNull);
    expect(NeoTopBarStyle.lerp(b, a, 0.4), b);
    expect(NeoTopBarStyle.lerp(b, a, 0.6), a);
  });
}
