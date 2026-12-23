import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoButtonThemeData();
  const b = NeoButtonThemeData(
    style: NeoButtonStyle(radius: 1),
    primary: NeoButtonStyle(radius: 2),
    secondary: NeoButtonStyle(radius: 3),
    accent: NeoButtonStyle(radius: 4),
    danger: NeoButtonStyle(radius: 5),
    icon: NeoButtonStyle(radius: 6),
    link: NeoButtonStyle(radius: 7),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      style: b.style,
      primary: b.primary,
      secondary: b.secondary,
      accent: b.accent,
      danger: b.danger,
      icon: b.icon,
      link: b.link,
    ),
    withField: {
      'style': () => a.copyWith(style: b.style),
      'primary': () => a.copyWith(primary: b.primary),
      'secondary': () => a.copyWith(secondary: b.secondary),
      'accent': () => a.copyWith(accent: b.accent),
      'danger': () => a.copyWith(danger: b.danger),
      'icon': () => a.copyWith(icon: b.icon),
      'link': () => a.copyWith(link: b.link),
    },
    lerp: NeoButtonThemeData.lerp,
  );

  group('NeoButtonTheme', () {
    NeoButtonThemeData? seen;
    final probe = Builder(
      builder: (context) {
        seen = NeoButtonTheme.of(context);
        return const SizedBox();
      },
    );

    testWidgets('falls back to NeoThemeData.button', (tester) async {
      await tester.pumpWidget(
        NeoTheme(
          data: NeoThemeData.light(button: b),
          child: probe,
        ),
      );
      expect(seen, b);
    });

    testWidgets('a NeoButtonTheme overrides it for a subtree', (tester) async {
      const local = NeoButtonThemeData(style: NeoButtonStyle(gap: 9));
      await tester.pumpWidget(
        NeoTheme(
          data: NeoThemeData.light(button: b),
          child: NeoButtonTheme(data: local, child: probe),
        ),
      );
      expect(seen, local);
    });

    testWidgets('InheritedTheme.capture carries it', (tester) async {
      const local = NeoButtonThemeData(style: NeoButtonStyle(gap: 9));
      late CapturedThemes captured;
      await tester.pumpWidget(
        NeoButtonTheme(
          data: local,
          child: Builder(
            builder: (context) {
              captured = InheritedTheme.capture(from: context, to: null);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpWidget(captured.wrap(probe));
      expect(seen, local);
    });
  });
}
