import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoButtonStyle();
  const b = NeoButtonStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF000001)),
    foregroundColor: WidgetStatePropertyAll(Color(0xFF000002)),
    borderColor: WidgetStatePropertyAll(Color(0xFF000003)),
    shadowColor: WidgetStatePropertyAll(Color(0xFF000004)),
    shadowOffset: WidgetStatePropertyAll(Offset(1, 2)),
    borderWidth: 5,
    radius: 6,
    padding: EdgeInsets.all(7),
    minimumSize: Size(8, 9),
    iconSize: 10,
    gap: 11,
    textStyle: TextStyle(fontSize: 12),
    uppercase: false,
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
      borderWidth: b.borderWidth,
      radius: b.radius,
      padding: b.padding,
      minimumSize: b.minimumSize,
      iconSize: b.iconSize,
      gap: b.gap,
      textStyle: b.textStyle,
      uppercase: b.uppercase,
    ),
    withField: {
      'backgroundColor': () => a.copyWith(backgroundColor: b.backgroundColor),
      'foregroundColor': () => a.copyWith(foregroundColor: b.foregroundColor),
      'borderColor': () => a.copyWith(borderColor: b.borderColor),
      'shadowColor': () => a.copyWith(shadowColor: b.shadowColor),
      'shadowOffset': () => a.copyWith(shadowOffset: b.shadowOffset),
      'borderWidth': () => a.copyWith(borderWidth: b.borderWidth),
      'radius': () => a.copyWith(radius: b.radius),
      'padding': () => a.copyWith(padding: b.padding),
      'minimumSize': () => a.copyWith(minimumSize: b.minimumSize),
      'iconSize': () => a.copyWith(iconSize: b.iconSize),
      'gap': () => a.copyWith(gap: b.gap),
      'textStyle': () => a.copyWith(textStyle: b.textStyle),
      'uppercase': () => a.copyWith(uppercase: b.uppercase),
    },
  );

  group('lerp', () {
    test('of two nulls is null', () {
      expect(NeoButtonStyle.lerp(null, null, 0.5), isNull);
    });

    test('interpolates state properties and values', () {
      const from = NeoButtonStyle(
        backgroundColor: WidgetStatePropertyAll(Color(0xFF000000)),
        radius: 0,
      );
      const to = NeoButtonStyle(
        backgroundColor: WidgetStatePropertyAll(Color(0xFFFFFFFF)),
        radius: 10,
      );
      final mid = NeoButtonStyle.lerp(from, to, 0.5)!;
      expect(mid.radius, 5);
      expect(
        mid.backgroundColor!.resolve({}),
        Color.lerp(const Color(0xFF000000), const Color(0xFFFFFFFF), 0.5),
      );
    });

    test('a property set on one side only switches at the midpoint', () {
      const sharp = NeoButtonStyle(
        radius: 8,
        backgroundColor: WidgetStatePropertyAll(Color(0xFFFF0000)),
      );
      const unset = NeoButtonStyle(gap: 1);
      expect(NeoButtonStyle.lerp(sharp, unset, 0.4)!.radius, 8);
      expect(NeoButtonStyle.lerp(sharp, unset, 0.6)!.radius, isNull);
      expect(
        NeoButtonStyle.lerp(sharp, unset, 0.4)!.backgroundColor,
        sharp.backgroundColor,
      );
      expect(NeoButtonStyle.lerp(sharp, null, 0.6), isNull);
      expect(NeoButtonStyle.lerp(null, sharp, 0.6), sharp);
    });

    test('a state that is null on one side switches at the midpoint', () {
      const red = Color(0xFFFF0000);
      const blue = Color(0xFF0000FF);
      final enabledOnly = NeoButtonStyle.from(backgroundColor: red);
      const always = NeoButtonStyle(
        backgroundColor: WidgetStatePropertyAll(blue),
      );
      final early = NeoButtonStyle.lerp(enabledOnly, always, 0.4)!;
      final late = NeoButtonStyle.lerp(enabledOnly, always, 0.6)!;
      const disabled = {WidgetState.disabled};
      expect(early.backgroundColor!.resolve(disabled), isNull);
      expect(late.backgroundColor!.resolve(disabled), blue);
      expect(early.backgroundColor!.resolve({}), Color.lerp(red, blue, 0.4));
    });

    test('ends match the inputs', () {
      expect(NeoButtonStyle.lerp(a, b, 1)!.radius, b.radius);
      expect(NeoButtonStyle.lerp(a, b, 1)!.uppercase, b.uppercase);
      expect(NeoButtonStyle.lerp(a, b, 0)!.uppercase, isNull);
      expect(NeoButtonStyle.lerp(a, b, 1)!.padding, b.padding);
    });
  });

  test('merge keeps own values and fills the rest from other', () {
    const own = NeoButtonStyle(radius: 1, gap: 2);
    final merged = own.merge(b);
    expect(merged.radius, 1);
    expect(merged.gap, 2);
    expect(merged.iconSize, b.iconSize);
    expect(merged.backgroundColor, b.backgroundColor);
    expect(own.merge(null), own);
  });

  group('from', () {
    const red = Color(0xFFFF0000);
    final style = NeoButtonStyle.from(
      backgroundColor: red,
      shadowOffset: const Offset(3, 3),
      radius: 4,
    );

    test('applies plain values to enabled states', () {
      for (final states in [
        <WidgetState>{},
        {WidgetState.hovered},
        {WidgetState.pressed, WidgetState.focused},
      ]) {
        expect(style.backgroundColor!.resolve(states), red);
        expect(style.shadowOffset!.resolve(states), const Offset(3, 3));
      }
      expect(style.radius, 4);
    });

    test('leaves the disabled state to the theme', () {
      expect(style.backgroundColor!.resolve({WidgetState.disabled}), isNull);
    });

    test('leaves unset properties null', () {
      expect(style.foregroundColor, isNull);
      expect(style.padding, isNull);
    });

    test('equal values give equal styles', () {
      expect(
        NeoButtonStyle.from(backgroundColor: red),
        NeoButtonStyle.from(backgroundColor: red),
      );
    });
  });
}
