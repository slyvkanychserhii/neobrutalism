import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoCardTileStyle();
  const b = NeoCardTileStyle(
    leadingWidth: 1,
    leadingColor: Color(0xFF000002),
    leadingForegroundColor: Color(0xFF000003),
    leadingTextStyle: TextStyle(fontSize: 4),
    titleColor: Color(0xFF000005),
    titleStyle: TextStyle(fontSize: 6),
    subtitleColor: Color(0xFF000007),
    subtitleStyle: TextStyle(fontSize: 8),
    padding: EdgeInsets.all(9),
    dividerColor: Color(0xFF00000A),
    dividerWidth: 11,
    trailingWidth: 12,
    arrowColor: Color(0xFF00000D),
    arrowSize: 14,
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      leadingWidth: b.leadingWidth,
      leadingColor: b.leadingColor,
      leadingForegroundColor: b.leadingForegroundColor,
      leadingTextStyle: b.leadingTextStyle,
      titleColor: b.titleColor,
      titleStyle: b.titleStyle,
      subtitleColor: b.subtitleColor,
      subtitleStyle: b.subtitleStyle,
      padding: b.padding,
      dividerColor: b.dividerColor,
      dividerWidth: b.dividerWidth,
      trailingWidth: b.trailingWidth,
      arrowColor: b.arrowColor,
      arrowSize: b.arrowSize,
    ),
    withField: {
      'leadingWidth': () => a.copyWith(leadingWidth: b.leadingWidth),
      'leadingColor': () => a.copyWith(leadingColor: b.leadingColor),
      'leadingForegroundColor': () =>
          a.copyWith(leadingForegroundColor: b.leadingForegroundColor),
      'leadingTextStyle': () =>
          a.copyWith(leadingTextStyle: b.leadingTextStyle),
      'titleColor': () => a.copyWith(titleColor: b.titleColor),
      'titleStyle': () => a.copyWith(titleStyle: b.titleStyle),
      'subtitleColor': () => a.copyWith(subtitleColor: b.subtitleColor),
      'subtitleStyle': () => a.copyWith(subtitleStyle: b.subtitleStyle),
      'padding': () => a.copyWith(padding: b.padding),
      'dividerColor': () => a.copyWith(dividerColor: b.dividerColor),
      'dividerWidth': () => a.copyWith(dividerWidth: b.dividerWidth),
      'trailingWidth': () => a.copyWith(trailingWidth: b.trailingWidth),
      'arrowColor': () => a.copyWith(arrowColor: b.arrowColor),
      'arrowSize': () => a.copyWith(arrowSize: b.arrowSize),
    },
    lerp: (a, b, t) => NeoCardTileStyle.lerp(a, b, t)!,
  );

  test('merge fills nulls from the other style', () {
    expect(a.merge(b), b);
    expect(b.merge(a), b);
    expect(a.merge(null), a);
  });

  test('lerp keeps a one-sided value until the midpoint', () {
    expect(NeoCardTileStyle.lerp(null, null, 0.5), isNull);
    expect(NeoCardTileStyle.lerp(b, a, 0.4), b);
    expect(NeoCardTileStyle.lerp(b, a, 0.6), a);
  });
}
