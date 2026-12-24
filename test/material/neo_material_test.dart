// Flutter 3.50 deprecates package:flutter/material.dart for the
// material_ui package; the bridge keeps it while it supports Flutter 3.35.
// ignore_for_file: deprecated_member_use, migrate_design_widgets

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/material.dart';
import 'package:neobrutalism/neobrutalism.dart';

void main() {
  group('NeoMaterialBorder', () {
    const border = NeoMaterialBorder(
      side: BorderSide(width: 3),
      radius: 4,
      shadowOffset: Offset(4, 4),
    );

    test('the border is inside, the shadow outside the size', () {
      expect(border.dimensions, const EdgeInsets.all(3));
      final outer = border.getOuterPath(const Rect.fromLTWH(0, 0, 100, 40));
      expect(outer.getBounds(), const Rect.fromLTWH(0, 0, 100, 40));
      final inner = border.getInnerPath(const Rect.fromLTWH(0, 0, 100, 40));
      expect(inner.getBounds(), const Rect.fromLTWH(3, 3, 94, 34));
    });

    test('copyWith keeps what it is not given, as buttons need', () {
      final copy = border.copyWith(side: const BorderSide(width: 2));
      expect(copy.side.width, 2);
      expect(copy.radius, 4);
      expect(copy.shadowOffset, const Offset(4, 4));
    });

    test('lerp, scale and equality', () {
      const flat = NeoMaterialBorder(side: BorderSide(width: 3), radius: 4);
      final half = ShapeBorder.lerp(flat, border, 0.5)! as NeoMaterialBorder;
      expect(half.shadowOffset, const Offset(2, 2));
      expect(border.scale(2).radius, 8);
      expect(border.scale(2).shadowOffset, const Offset(8, 8));
      expect(
        border,
        const NeoMaterialBorder(
          side: BorderSide(width: 3),
          radius: 4,
          shadowOffset: Offset(4, 4),
        ),
      );
      expect(border.hashCode, border.copyWith().hashCode);
      expect(border, isNot(flat));
    });

    testWidgets('paints its shadow outside the box', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 100,
              height: 40,
              child: Material(shape: border, color: Color(0xFFFFFFFF)),
            ),
          ),
        ),
      );
      expect(
        find.byType(Material),
        paints
          ..path(color: const Color(0xFFFFFFFF))
          ..path(color: const Color(0xFF000000))
          ..drrect(color: const Color(0xFF000000)),
      );
    });
  });

  group('toMaterialTheme', () {
    final neo = NeoThemeData.light();
    final theme = neo.toMaterialTheme();

    test('the colors, the type and the kit\u2019s theme inside', () {
      final c = neo.colors;
      expect(theme.colorScheme.primary, c.primary);
      expect(theme.colorScheme.secondary, c.accent);
      expect(theme.colorScheme.error, c.danger);
      expect(theme.colorScheme.surface, c.surface);
      expect(theme.colorScheme.outline, c.border);
      expect(theme.scaffoldBackgroundColor, c.background);
      expect(theme.splashFactory, NoSplash.splashFactory);
      expect(
        theme.textTheme.bodyMedium?.fontFamily,
        neo.typography.body.fontFamily,
      );
      expect(theme.extension<NeoMaterialThemeExtension>()?.data, neo);
      expect(NeoThemeData.dark().toMaterialTheme().brightness, Brightness.dark);
    });

    test('a button: shadow at rest, more on hover, none pressed or off', () {
      final shape = theme.filledButtonTheme.style!.shape!;
      final m = neo.metrics;
      NeoMaterialBorder at(Set<WidgetState> states) =>
          shape.resolve(states)! as NeoMaterialBorder;
      expect(at({}).shadowOffset, m.shadowOffset);
      expect(
        at({WidgetState.hovered}).shadowOffset,
        m.shadowOffset + const Offset(2, 2),
      );
      expect(
        at({WidgetState.hovered, WidgetState.pressed}).shadowOffset,
        Offset.zero,
      );
      expect(at({WidgetState.disabled}).shadowOffset, Offset.zero);
      expect(at({}).side.width, m.borderWidth);
    });

    test('a text button is flat and underlined', () {
      final style = theme.textButtonTheme.style!;
      expect(
        (style.shape!.resolve({})! as NeoMaterialBorder).shadowOffset,
        Offset.zero,
      );
      expect(
        style.textStyle!.resolve({})!.decoration,
        TextDecoration.underline,
      );
    });

    test('the extension animates the kit\u2019s theme', () {
      final dark = NeoThemeData.dark();
      final half = NeoMaterialThemeExtension(
        neo,
      ).lerp(NeoMaterialThemeExtension(dark), 0.5);
      expect(half.data, NeoThemeData.lerp(neo, dark, 0.5));
      expect(NeoMaterialThemeExtension(neo).lerp(null, 0.5).data, neo);
    });
  });

  group('NeoMaterialBridge', () {
    testWidgets('gives the kit the app\u2019s theme, light or dark', (
      tester,
    ) async {
      NeoThemeData? seen;
      Widget app(ThemeMode mode) => MaterialApp(
        theme: NeoThemeData.light().toMaterialTheme(),
        darkTheme: NeoThemeData.dark().toMaterialTheme(),
        themeMode: mode,
        themeAnimationDuration: Duration.zero,
        builder: NeoMaterialBridge.builder,
        home: Builder(
          builder: (context) {
            seen = context.neo;
            return const SizedBox();
          },
        ),
      );
      await tester.pumpWidget(app(ThemeMode.light));
      expect(seen, NeoThemeData.light());
      await tester.pumpWidget(app(ThemeMode.dark));
      await tester.pumpAndSettle();
      expect(seen, NeoThemeData.dark());
    });

    testWidgets('a plain Material theme: the kit\u2019s after its brightness', (
      tester,
    ) async {
      NeoThemeData? seen;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          builder: NeoMaterialBridge.builder,
          home: Builder(
            builder: (context) {
              seen = context.neo;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(seen, NeoThemeData.dark());
    });

    testWidgets('the kit\u2019s widgets and Material\u2019s side by side', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: NeoThemeData.light().toMaterialTheme(),
          builder: NeoMaterialBridge.builder,
          home: Scaffold(
            body: Column(
              children: [
                NeoButton(label: 'Neo', onPressed: () => taps++),
                FilledButton(onPressed: () => taps++, child: const Text('M')),
                const NeoTextField(label: 'Neo field'),
                const TextField(),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('NEO'));
      await tester.tap(find.text('M'));
      expect(taps, 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('NeoMaterialCalendarLabels', () {
    testWidgets('the calendar in Material\u2019s words', (tester) async {
      late NeoCalendarLabels labels;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              labels = NeoMaterialCalendarLabels.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      // English Material starts the week on Sunday.
      expect(labels.firstDayOfWeek, DateTime.sunday);
      expect(labels.weekdayShortNames, ['M', 'T', 'W', 'T', 'F', 'S', 'S']);
      expect(labels.formatMonthYear(DateTime(2026, 3, 5)), 'March 2026');
      expect(labels.formatDate(DateTime(2026, 3, 5)), 'Thu, Mar 5');
      expect(
        labels.formatFullDate(DateTime(2026, 3, 5)),
        'Thursday, March 5, 2026',
      );
      expect(labels.previousMonth, 'Previous month');
      expect(labels.close, 'Close');
    });

    testWidgets('a calendar with them', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: NeoThemeData.light().toMaterialTheme(),
          builder: NeoMaterialBridge.builder,
          home: Builder(
            builder: (context) => NeoCalendar(
              value: DateTime(2026, 3, 5),
              onChanged: (_) {},
              labels: NeoMaterialCalendarLabels.of(context),
            ),
          ),
        ),
      );
      expect(find.text('MARCH 2026'), findsOneWidget);
    });
  });
}
