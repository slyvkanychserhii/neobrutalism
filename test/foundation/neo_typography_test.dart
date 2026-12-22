import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  final a = NeoTypography.standard();
  final b = NeoTypography.standard(
    displayFamily: 'Display',
    textFamily: 'Text',
    package: null,
  ).apply(const TextStyle(fontSize: 99));

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      display: b.display,
      headline: b.headline,
      title: b.title,
      body: b.body,
      bodyStrong: b.bodyStrong,
      label: b.label,
      caption: b.caption,
      button: b.button,
    ),
    withField: {
      'display': () => a.copyWith(display: b.display),
      'headline': () => a.copyWith(headline: b.headline),
      'title': () => a.copyWith(title: b.title),
      'body': () => a.copyWith(body: b.body),
      'bodyStrong': () => a.copyWith(bodyStrong: b.bodyStrong),
      'label': () => a.copyWith(label: b.label),
      'caption': () => a.copyWith(caption: b.caption),
      'button': () => a.copyWith(button: b.button),
    },
    lerp: NeoTypography.lerp,
  );

  group('standard', () {
    test('uses the fonts bundled with the package', () {
      expect(a.display.fontFamily, 'packages/neobrutalism/Oswald');
      expect(a.button.fontFamily, 'packages/neobrutalism/Oswald');
      expect(a.body.fontFamily, 'packages/neobrutalism/Manrope');
    });

    test('uses app fonts when package is null', () {
      final app = NeoTypography.standard(textFamily: 'Inter', package: null);
      expect(app.body.fontFamily, 'Inter');
    });

    test('sets the variable weight axis to match the weight', () {
      for (final style in [a.display, a.title, a.body, a.label]) {
        expect(style.fontVariations, [
          FontVariation.weight(style.fontWeight!.value.toDouble()),
        ]);
      }
    });

    test('carries no color', () {
      for (final style in [a.display, a.headline, a.body, a.caption]) {
        expect(style.color, isNull);
      }
    });
  });

  test('apply merges a style into every style', () {
    const red = Color(0xFFFF0000);
    final colored = a.apply(const TextStyle(color: red));
    expect(colored.display.color, red);
    expect(colored.caption.color, red);
    expect(colored.body.fontSize, a.body.fontSize);
  });
}
