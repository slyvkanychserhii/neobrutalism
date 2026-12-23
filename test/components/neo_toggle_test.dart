import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

RenderNeoSurface _surface(WidgetTester tester) =>
    tester.renderObject<RenderNeoSurface>(find.byType(NeoSurfaceBox));

List<RenderNeoSurface> _surfaces(WidgetTester tester) => tester
    .renderObjectList<RenderNeoSurface>(find.byType(NeoSurfaceBox))
    .toList();

NeoGlyphShape? _mark(WidgetTester tester) {
  final glyphs = find.byType(NeoGlyph);
  if (glyphs.evaluate().isEmpty) return null;
  return tester.widget<NeoGlyph>(glyphs).shape;
}

void main() {
  final light = NeoThemeData.light();
  final c = light.colors;
  final m = light.metrics;

  group('NeoCheckbox', () {
    testWidgets('asks for the next value: off → on → off', (tester) async {
      final values = <bool?>[];
      await tester.pumpWidget(
        testApp(NeoCheckbox(value: false, onChanged: values.add)),
      );
      await tester.tap(find.byType(NeoCheckbox));
      await tester.pumpWidget(
        testApp(NeoCheckbox(value: true, onChanged: values.add)),
      );
      await tester.tap(find.byType(NeoCheckbox));
      expect(values, [true, false]);
    });

    testWidgets('tristate cycles on → partly → off', (tester) async {
      final values = <bool?>[];
      for (final value in [true, null]) {
        await tester.pumpWidget(
          testApp(
            NeoCheckbox(value: value, tristate: true, onChanged: values.add),
          ),
        );
        await tester.tap(find.byType(NeoCheckbox));
      }
      expect(values, [null, false]);
    });

    testWidgets('off: surface, no mark; on: primary with a check; '
        'partly: primary with a dash', (tester) async {
      await tester.pumpWidget(
        testApp(NeoCheckbox(value: false, onChanged: (_) {})),
      );
      expect(_surface(tester).color, c.surface);
      expect(_mark(tester), isNull);

      await tester.pumpWidget(
        testApp(NeoCheckbox(value: true, onChanged: (_) {})),
      );
      expect(_surface(tester).color, c.accent);
      expect(_mark(tester), NeoGlyphShape.check);
      expect(tester.widget<NeoGlyph>(find.byType(NeoGlyph)).color, c.onAccent);

      await tester.pumpWidget(
        testApp(NeoCheckbox(value: null, tristate: true, onChanged: (_) {})),
      );
      expect(_surface(tester).color, c.accent);
      expect(_mark(tester), NeoGlyphShape.dash);
    });

    testWidgets('is read as a checkbox, checked or partly', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(
          NeoCheckbox(value: true, semanticLabel: 'Agree', onChanged: (_) {}),
        ),
      );
      expect(
        tester.getSemantics(find.byType(NeoCheckbox)),
        matchesSemantics(
          label: 'Agree',
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.pumpWidget(
        testApp(
          NeoCheckbox(
            value: null,
            tristate: true,
            semanticLabel: 'All',
            onChanged: (_) {},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(NeoCheckbox)),
        matchesSemantics(
          label: 'All',
          hasCheckedState: true,
          isCheckStateMixed: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('disabled: no calls, disabled colors', (tester) async {
      await tester.pumpWidget(
        testApp(const NeoCheckbox(value: true, onChanged: null, label: 'A')),
      );
      expect(_surface(tester).color, c.disabled);
      expect(_surface(tester).shadowOffset, Offset.zero);
      final text = tester.widget<Text>(find.text('A'));
      expect(text.style!.color, c.onDisabled);
    });

    testWidgets('Space toggles a focused checkbox', (tester) async {
      final values = <bool?>[];
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        testApp(
          NeoCheckbox(value: false, focusNode: focus, onChanged: values.add),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump(light.motion.pressHold);
      expect(values, [true]);
    });

    test('only a tristate value can be null', () {
      expect(
        () => NeoCheckbox(value: null, onChanged: (_) {}),
        throwsAssertionError,
      );
    });
  });

  group('label and size', () {
    testWidgets('alone: a 32 px box in a 44 px tap target', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(NeoCheckbox(value: false, onChanged: (_) => taps++)),
      );
      expect(_surface(tester).boxRect.size, const Size.square(32));
      expect(
        tester.getSize(find.byType(NeoCheckbox)),
        Size.square(m.minTapTarget),
      );
      await tester.tapAt(
        tester.getTopLeft(find.byType(NeoCheckbox)) + const Offset(2, 2),
      );
      expect(taps, 1);
    });

    testWidgets('with a label the whole row toggles', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          NeoCheckbox(
            value: false,
            label: 'Remember me',
            onChanged: (_) => taps++,
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(NeoCheckbox)).height,
        greaterThanOrEqualTo(m.minTapTarget),
      );
      await tester.tap(find.text('Remember me'));
      expect(taps, 1);
      final box = tester.getRect(find.byType(NeoSurfaceBox));
      final label = tester.getRect(find.text('Remember me'));
      expect(label.left - box.right, closeTo(light.spacing.sm, 0.01));
    });

    testWidgets('a long label wraps in narrow width', (tester) async {
      await tester.pumpWidget(
        testApp(
          SizedBox(
            width: 160,
            child: NeoCheckbox(
              value: true,
              label: 'A very long label that needs several lines',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final text = tester.getSize(
        find.text('A very long label that needs several lines'),
      );
      expect(text.width, lessThanOrEqualTo(160 - 30 - light.spacing.sm));
      expect(text.height, greaterThan(40));
    });

    testWidgets('works in unbounded width and right to left', (tester) async {
      await tester.pumpWidget(
        testApp(
          Directionality(
            textDirection: TextDirection.rtl,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: NeoSwitch(value: true, label: 'Wi-Fi', onChanged: (_) {}),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final track = tester.getRect(find.byType(NeoSurfaceBox));
      final label = tester.getRect(find.text('Wi-Fi'));
      expect(track.left, greaterThan(label.right));
    });
  });

  group('NeoRadio', () {
    Widget radio(
      String value,
      String? group,
      ValueChanged<String?> onChanged, {
      bool toggleable = false,
    }) => testApp(
      NeoRadio<String>(
        value: value,
        groupValue: group,
        toggleable: toggleable,
        semanticLabel: value,
        onChanged: onChanged,
      ),
    );

    testWidgets('chooses its value; a selected one stays', (tester) async {
      final values = <String?>[];
      await tester.pumpWidget(radio('a', 'b', values.add));
      await tester.tap(find.byType(NeoRadio<String>));
      await tester.pumpWidget(radio('a', 'a', values.add));
      await tester.tap(find.byType(NeoRadio<String>));
      expect(values, ['a']);
    });

    testWidgets('toggleable clears the choice', (tester) async {
      final values = <String?>[];
      await tester.pumpWidget(radio('a', 'a', values.add, toggleable: true));
      await tester.tap(find.byType(NeoRadio<String>));
      expect(values, [null]);
    });

    testWidgets('a circle, with a dot when selected', (tester) async {
      await tester.pumpWidget(radio('a', 'b', (_) {}));
      expect(_surface(tester).radius, 16);
      expect(_surface(tester).color, c.surface);
      expect(find.byType(DecoratedBox), findsNothing);
      await tester.pumpWidget(radio('a', 'a', (_) {}));
      expect(_surface(tester).color, c.accent);
      final dot = tester.widget<DecoratedBox>(find.byType(DecoratedBox));
      expect((dot.decoration as BoxDecoration).shape, BoxShape.circle);
      expect(tester.getSize(find.byType(DecoratedBox)), const Size.square(12));
    });

    testWidgets('is read as a choice of a group', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(radio('a', 'a', (_) {}));
      expect(
        tester.getSemantics(find.byType(NeoRadio<String>)),
        matchesSemantics(
          label: 'a',
          hasCheckedState: true,
          isChecked: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('NeoSwitch', () {
    Rect thumb(WidgetTester tester) =>
        tester.getRect(find.byType(DecoratedBox));

    testWidgets('asks for the opposite value', (tester) async {
      final values = <bool>[];
      await tester.pumpWidget(
        testApp(NeoSwitch(value: false, onChanged: values.add)),
      );
      await tester.tap(find.byType(NeoSwitch));
      expect(values, [true]);
    });

    testWidgets('the thumb jumps from start to end', (tester) async {
      BoxDecoration thumbBox() =>
          tester.widget<DecoratedBox>(find.byType(DecoratedBox)).decoration
              as BoxDecoration;
      await tester.pumpWidget(
        testApp(NeoSwitch(value: false, onChanged: (_) {})),
      );
      final track = _surface(
        tester,
      ).boxRect.shift(tester.getTopLeft(find.byType(NeoSurfaceBox)));
      // A square as high as the track, over its border at the start.
      expect(track.size, const Size(60, 32));
      expect(thumb(tester), Rect.fromLTWH(track.left, track.top, 32, 32));
      expect(thumbBox().color, c.surface);
      expect(_mark(tester), NeoGlyphShape.close);
      expect(_surface(tester).color, c.surface);

      await tester.pumpWidget(
        testApp(NeoSwitch(value: true, onChanged: (_) {})),
      );
      expect(tester.hasRunningAnimations, isFalse);
      expect(thumb(tester), Rect.fromLTWH(track.right - 32, track.top, 32, 32));
      expect(thumbBox().color, c.accent);
      expect(_mark(tester), NeoGlyphShape.check);
      expect(tester.widget<NeoGlyph>(find.byType(NeoGlyph)).color, c.onAccent);
      expect(_surface(tester).color, c.primary);
    });

    testWidgets('an on thumb matches a checked box', (tester) async {
      await tester.pumpWidget(
        testApp(
          Column(
            children: [
              NeoCheckbox(value: true, onChanged: (_) {}),
              NeoSwitch(value: true, onChanged: (_) {}),
            ],
          ),
        ),
      );
      final sizes = tester
          .widgetList<NeoGlyph>(find.byType(NeoGlyph))
          .map((g) => g.size)
          .toSet();
      expect(sizes, {20});
      final box = _surfaces(tester).first;
      final thumbRect = thumb(tester);
      expect(box.boxRect.size, thumbRect.size);
      final marks = tester.widgetList(find.byType(NeoGlyph)).toList();
      final markRects = [
        for (final m in marks) tester.getRect(find.byWidget(m)),
      ];
      final boxRect = box.boxRect.shift(
        tester.getTopLeft(find.byType(NeoSurfaceBox).first),
      );
      // The mark sits at the same place in both squares.
      expect(
        markRects[0].topLeft - boxRect.topLeft,
        markRects[1].topLeft - thumbRect.topLeft,
      );
    });

    testWidgets('right to left: off at the right', (tester) async {
      await tester.pumpWidget(
        testApp(
          Directionality(
            textDirection: TextDirection.rtl,
            child: NeoSwitch(value: false, onChanged: (_) {}),
          ),
        ),
      );
      final track = _surface(
        tester,
      ).boxRect.shift(tester.getTopLeft(find.byType(NeoSurfaceBox)));
      expect(thumb(tester).right, track.right);
    });

    testWidgets('is read as a switch, on or off', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(NeoSwitch(value: true, label: 'Wi-Fi', onChanged: (_) {})),
      );
      expect(
        tester.getSemantics(find.byType(NeoSwitch)),
        matchesSemantics(
          label: 'Wi-Fi',
          hasToggledState: true,
          isToggled: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });

  testWidgets('style beats theme, theme beats defaults', (tester) async {
    await tester.pumpWidget(
      testApp(
        NeoCheckbox(
          value: true,
          style: const NeoCheckboxStyle(radius: 6),
          onChanged: (_) {},
        ),
        theme: NeoThemeData.light().copyWith(
          checkbox: const NeoCheckboxStyle(size: 32, radius: 2),
        ),
      ),
    );
    expect(_surface(tester).radius, 6);
    expect(_surface(tester).boxRect.size, const Size.square(32));
  });
}
