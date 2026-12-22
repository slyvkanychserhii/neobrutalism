import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

/// Records the theme it sees and how often it builds.
class _Probe extends StatelessWidget {
  const _Probe();

  static int builds = 0;
  static NeoThemeData? seen;

  @override
  Widget build(BuildContext context) {
    builds++;
    seen = context.neo;
    return const SizedBox();
  }
}

void main() {
  setUp(() {
    _Probe.builds = 0;
    _Probe.seen = null;
  });

  testWidgets('falls back to the light theme without an ancestor', (
    tester,
  ) async {
    await tester.pumpWidget(const _Probe());
    expect(_Probe.seen, NeoThemeData.light());
  });

  testWidgets('maybeOf is null without an ancestor', (tester) async {
    late NeoThemeData? found;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          found = NeoTheme.maybeOf(context);
          return const SizedBox();
        },
      ),
    );
    expect(found, isNull);
  });

  testWidgets('the nearest theme wins', (tester) async {
    final dark = NeoThemeData.dark();
    await tester.pumpWidget(
      NeoTheme(
        data: NeoThemeData.light(),
        child: NeoTheme(data: dark, child: const _Probe()),
      ),
    );
    expect(_Probe.seen, dark);
  });

  testWidgets('an equal theme does not rebuild dependents', (tester) async {
    // One instance for every pump: with --track-widget-creation, `const`
    // calls at different lines create different objects.
    const probe = _Probe();
    await tester.pumpWidget(NeoTheme(data: NeoThemeData.light(), child: probe));
    expect(_Probe.builds, 1);

    // A new but equal instance, as after rebuilding the app.
    await tester.pumpWidget(NeoTheme(data: NeoThemeData.light(), child: probe));
    expect(_Probe.builds, 1);

    await tester.pumpWidget(NeoTheme(data: NeoThemeData.dark(), child: probe));
    expect(_Probe.builds, 2);
    expect(_Probe.seen, NeoThemeData.dark());
  });

  testWidgets('InheritedTheme.capture carries the theme', (tester) async {
    final dark = NeoThemeData.dark();
    late CapturedThemes captured;
    await tester.pumpWidget(
      NeoTheme(
        data: dark,
        child: Builder(
          builder: (context) {
            captured = InheritedTheme.capture(from: context, to: null);
            return const SizedBox();
          },
        ),
      ),
    );

    // Build elsewhere, as an overlay or route would.
    await tester.pumpWidget(captured.wrap(const _Probe()));
    expect(_Probe.seen, dark);
  });

  group('AnimatedNeoTheme', () {
    testWidgets('animates to a new theme', (tester) async {
      final light = NeoThemeData.light();
      final dark = NeoThemeData.dark();
      Widget app(NeoThemeData data) =>
          AnimatedNeoTheme(data: data, child: const _Probe());

      await tester.pumpWidget(app(light));
      expect(_Probe.seen, light);

      await tester.pumpWidget(app(dark));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        _Probe.seen!.colors.background,
        Color.lerp(light.colors.background, dark.colors.background, 0.5),
      );

      await tester.pumpAndSettle();
      expect(_Probe.seen, dark);
    });

    testWidgets('provides the theme without animating at first', (
      tester,
    ) async {
      final dark = NeoThemeData.dark();
      await tester.pumpWidget(
        AnimatedNeoTheme(data: dark, child: const _Probe()),
      );
      expect(_Probe.seen, dark);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
