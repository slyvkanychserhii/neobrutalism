import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

const _red = Color(0xFFFF0000);
const _star = IconData(0x2605);

RenderNeoSurface _surface(WidgetTester tester, [Finder? within]) =>
    tester.renderObject<RenderNeoSurface>(
      find.descendant(
        of: within ?? find.byWidgetPredicate((w) => w is NeoButton),
        matching: find.byType(NeoSurfaceBox),
      ),
    );

Color? _textColor(WidgetTester tester, String text) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style
    ?.color;

void main() {
  final light = NeoThemeData.light();
  final c = light.colors;

  group('NeoButton', () {
    testWidgets('shows the label in upper case and reads it as written', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(NeoButton(label: 'Save', onPressed: () {})),
      );
      expect(find.text('SAVE'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(NeoButton)),
        matchesSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a tap calls onPressed', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(NeoButton(label: 'Go', onPressed: () => taps++)),
      );
      await tester.tap(find.text('GO'));
      expect(taps, 1);
    });

    group('variants', () {
      for (final (name, build, bg, fg) in [
        (
          'primary',
          (VoidCallback f) => NeoButton(label: 'A', onPressed: f),
          c.primary,
          c.onPrimary,
        ),
        (
          'secondary',
          (VoidCallback f) => NeoButton.secondary(label: 'A', onPressed: f),
          c.surface,
          c.onSurface,
        ),
        (
          'accent',
          (VoidCallback f) => NeoButton.accent(label: 'A', onPressed: f),
          c.accent,
          c.onAccent,
        ),
        (
          'danger',
          (VoidCallback f) => NeoButton.danger(label: 'A', onPressed: f),
          c.danger,
          c.onDanger,
        ),
      ]) {
        testWidgets('$name colors', (tester) async {
          await tester.pumpWidget(testApp(build(() {})));
          final surface = _surface(tester);
          expect(surface.color, bg);
          expect(surface.borderColor, c.border);
          expect(surface.shadowColor, c.shadow);
          expect(surface.shadowOffset, light.metrics.shadowOffset);
          expect(_textColor(tester, 'A'), fg);
        });
      }
    });

    testWidgets('disabled: muted colors, no shadow, no taps', (tester) async {
      await tester.pumpWidget(
        testApp(const NeoButton(label: 'Off', onPressed: null)),
      );
      final surface = _surface(tester);
      expect(surface.color, c.disabled);
      expect(surface.borderColor, c.onDisabled);
      expect(surface.shadowOffset, Offset.zero);
      expect(_textColor(tester, 'OFF'), c.onDisabled);
    });

    testWidgets('long press alone enables it', (tester) async {
      var longPresses = 0;
      await tester.pumpWidget(
        testApp(
          NeoButton(
            label: 'Hold',
            onPressed: null,
            onLongPress: () => longPresses++,
          ),
        ),
      );
      expect(_surface(tester).color, c.primary);
      await tester.longPress(find.text('HOLD'));
      expect(longPresses, 1);
    });

    testWidgets('hover lifts the button 2 px further', (tester) async {
      final states = WidgetStatesController();
      addTearDown(states.dispose);
      await tester.pumpWidget(
        testApp(
          NeoButton(label: 'Up', onPressed: () {}, statesController: states),
        ),
      );
      states.update(WidgetState.hovered, true);
      await tester.pump();
      expect(_surface(tester).shadowOffset, const Offset(8, 8));
    });

    testWidgets('focus shows the ring', (tester) async {
      final states = WidgetStatesController();
      addTearDown(states.dispose);
      await tester.pumpWidget(
        testApp(
          NeoButton(label: 'F', onPressed: () {}, statesController: states),
        ),
      );
      expect(_surface(tester).focusColor, isNull);
      states.update(WidgetState.focused, true);
      await tester.pump();
      expect(_surface(tester).focusColor, c.focus);
    });

    group('size', () {
      for (final (size, height) in [
        (NeoButtonSize.small, 44.0),
        (NeoButtonSize.medium, 52.0),
        (NeoButtonSize.large, 64.0),
      ]) {
        testWidgets('${size.name} is a $height px box plus its shadow', (
          tester,
        ) async {
          await tester.pumpWidget(
            testApp(NeoButton(label: 'A', size: size, onPressed: () {})),
          );
          final surface = _surface(tester);
          expect(surface.boxRect.height, height);
          expect(
            tester.getSize(find.byType(NeoButton)).height,
            height + surface.shadowOffset.dy,
          );
        });
      }

      testWidgets('small uses the small shadow', (tester) async {
        await tester.pumpWidget(
          testApp(
            NeoButton(label: 'A', size: NeoButtonSize.small, onPressed: () {}),
          ),
        );
        expect(_surface(tester).shadowOffset, light.metrics.shadowOffsetSmall);
      });

      testWidgets('never smaller than the tap target', (tester) async {
        await tester.pumpWidget(
          testApp(
            NeoButton(
              label: 'A',
              style: const NeoButtonStyle(
                minimumSize: Size(10, 10),
                padding: EdgeInsets.zero,
              ),
              onPressed: () {},
            ),
          ),
        );
        final size = tester.getSize(find.byType(NeoButton));
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      });

      testWidgets('follows a larger minTapTarget', (tester) async {
        await tester.pumpWidget(
          testApp(
            NeoButton(label: 'A', size: NeoButtonSize.small, onPressed: () {}),
            theme: NeoThemeData.light(
              metrics: const NeoMetrics(minTapTarget: 48),
            ),
          ),
        );
        expect(_surface(tester).boxRect.height, 48);
      });

      testWidgets('hover, press and disabling never change the size', (
        tester,
      ) async {
        final controller = WidgetStatesController();
        addTearDown(controller.dispose);
        Widget button({required bool enabled}) => testApp(
          NeoButton(
            label: 'A',
            statesController: controller,
            onPressed: enabled ? () {} : null,
          ),
        );
        await tester.pumpWidget(button(enabled: true));
        final rest = tester.getSize(find.byType(NeoButton));
        for (final states in [
          {WidgetState.hovered},
          {WidgetState.pressed},
          {WidgetState.hovered, WidgetState.pressed},
        ]) {
          controller.value = states;
          await tester.pump();
          expect(
            tester.getSize(find.byType(NeoButton)),
            rest,
            reason: '$states',
          );
        }
        controller.value = {};
        await tester.pumpWidget(button(enabled: false));
        expect(tester.getSize(find.byType(NeoButton)), rest);
      });

      testWidgets('hover lengthens the shadow; a press lands in its room', (
        tester,
      ) async {
        final controller = WidgetStatesController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          testApp(
            NeoButton(
              label: 'A',
              statesController: controller,
              onPressed: () {},
            ),
          ),
        );
        final surface = _surface(tester);
        final rest = light.metrics.shadowOffset;
        expect(surface.shadowSpace, rest);
        controller.value = {WidgetState.hovered};
        await tester.pump();
        expect(surface.shadowOffset, rest + const Offset(2, 2));
        controller.value = {WidgetState.hovered, WidgetState.pressed};
        await tester.pump();
        expect(surface.shadowOffset, rest);
      });

      testWidgets('a tap on the shadow presses the button', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          testApp(NeoButton(label: 'A', onPressed: () => taps++)),
        );
        final bottomRight = tester.getBottomRight(find.byType(NeoButton));
        await tester.tapAt(bottomRight - const Offset(2, 2));
        expect(taps, 1);
      });
    });

    group('layout', () {
      testWidgets('fills tight constraints and centers the label', (
        tester,
      ) async {
        await tester.pumpWidget(
          testApp(
            SizedBox(
              width: 300,
              child: NeoButton(label: 'Wide', onPressed: () {}),
            ),
          ),
        );
        final button = tester.getRect(find.byType(NeoButton));
        final box = _surface(
          tester,
        ).boxRect.shift(tester.getTopLeft(find.byType(NeoSurfaceBox)));
        final label = tester.getRect(find.text('WIDE'));
        expect(button.width, 300);
        expect(box.width, 300 - light.metrics.shadowOffset.dx);
        expect(label.center.dx, closeTo(box.center.dx, 0.5));
        expect(label.center.dy, closeTo(box.center.dy, 0.5));
      });

      testWidgets('works inside a Row, with icons', (tester) async {
        await tester.pumpWidget(
          testApp(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeoButton(
                  label: 'In a row',
                  icon: const Icon(_star),
                  trailingIcon: const Icon(_star),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('a long label wraps instead of overflowing', (tester) async {
        await tester.pumpWidget(
          testApp(
            SizedBox(
              width: 140,
              child: NeoButton(
                label: 'A very long label that must wrap',
                icon: const Icon(_star),
                onPressed: () {},
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(NeoButton)).height, greaterThan(52));
      });
    });

    testWidgets('icons get the foreground color and icon size', (tester) async {
      await tester.pumpWidget(
        testApp(
          NeoButton(
            label: 'Star',
            icon: const Icon(_star),
            trailingIcon: const Icon(_star, key: ValueKey('trailing')),
            onPressed: () {},
          ),
        ),
      );
      final icon = tester.element(find.byType(Icon).first);
      expect(IconTheme.of(icon).color, c.onPrimary);
      expect(IconTheme.of(icon).size, 20);
      expect(
        tester.getCenter(find.byType(Icon).first).dx,
        lessThan(tester.getCenter(find.byKey(const ValueKey('trailing'))).dx),
      );
    });

    testWidgets('a child gets the text style and color', (tester) async {
      await tester.pumpWidget(
        testApp(NeoButton(onPressed: () {}, child: const Text('custom'))),
      );
      final style = tester
          .widget<RichText>(
            find.descendant(
              of: find.text('custom'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(style.color, c.onPrimary);
      expect(style.fontFamily, light.typography.button.fontFamily);
    });

    testWidgets('uppercase: false keeps the label as written', (tester) async {
      await tester.pumpWidget(
        testApp(
          NeoButton(
            label: 'Save',
            style: const NeoButtonStyle(uppercase: false),
            onPressed: () {},
          ),
        ),
      );
      expect(find.text('Save'), findsOneWidget);
    });

    test('needs exactly one of label and child', () {
      expect(
        () => NeoButton(label: 'a', onPressed: null, child: const Text('b')),
        throwsAssertionError,
      );
      expect(() => NeoButton(onPressed: null), throwsAssertionError);
    });

    group('style sources', () {
      Future<double> radius(
        WidgetTester tester, {
        NeoButtonStyle? widget,
        NeoButtonThemeData theme = const NeoButtonThemeData(),
      }) async {
        await tester.pumpWidget(
          testApp(
            NeoButton(label: 'A', style: widget, onPressed: () {}),
            theme: NeoThemeData.light(button: theme),
          ),
        );
        return _surface(tester).radius;
      }

      testWidgets('widget style > variant theme > theme style > defaults', (
        tester,
      ) async {
        expect(await radius(tester), 0);
        expect(
          await radius(
            tester,
            theme: const NeoButtonThemeData(style: NeoButtonStyle(radius: 2)),
          ),
          2,
        );
        expect(
          await radius(
            tester,
            theme: const NeoButtonThemeData(
              style: NeoButtonStyle(radius: 2),
              primary: NeoButtonStyle(radius: 3),
            ),
          ),
          3,
        );
        expect(
          await radius(
            tester,
            widget: const NeoButtonStyle(radius: 4),
            theme: const NeoButtonThemeData(
              style: NeoButtonStyle(radius: 2),
              primary: NeoButtonStyle(radius: 3),
            ),
          ),
          4,
        );
      });

      testWidgets("another variant's theme style does not apply", (
        tester,
      ) async {
        expect(
          await radius(
            tester,
            theme: const NeoButtonThemeData(danger: NeoButtonStyle(radius: 9)),
          ),
          0,
        );
      });

      testWidgets('states fall through per state', (tester) async {
        Widget button(VoidCallback? onPressed) => NeoButton(
          label: 'A',
          style: NeoButtonStyle.from(backgroundColor: _red),
          onPressed: onPressed,
        );
        await tester.pumpWidget(testApp(button(() {})));
        expect(_surface(tester).color, _red);
        await tester.pumpWidget(testApp(button(null)));
        expect(_surface(tester).color, c.disabled);
      });

      testWidgets('NeoButtonTheme restyles a subtree', (tester) async {
        await tester.pumpWidget(
          testApp(
            NeoButtonTheme(
              data: NeoButtonThemeData(
                primary: NeoButtonStyle.from(backgroundColor: _red),
              ),
              child: NeoButton(label: 'A', onPressed: () {}),
            ),
          ),
        );
        expect(_surface(tester).color, _red);
      });

      testWidgets('the dark theme gives dark defaults', (tester) async {
        final dark = NeoThemeData.dark();
        await tester.pumpWidget(
          testApp(
            NeoButton.secondary(label: 'A', onPressed: () {}),
            theme: dark,
          ),
        );
        expect(_surface(tester).color, dark.colors.surface);
        expect(_surface(tester).borderColor, dark.colors.border);
      });
    });
  });

  group('NeoIconButton', () {
    testWidgets('is a 44 px secondary square read by its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          NeoIconButton(
            icon: const Icon(_star, semanticLabel: 'star glyph'),
            semanticLabel: 'Favorite',
            onPressed: () => taps++,
          ),
        ),
      );
      final surface = _surface(tester, find.byType(NeoIconButton));
      expect(surface.boxRect.size, const Size(44, 44));
      expect(tester.getSize(find.byType(NeoIconButton)), const Size(48, 48));
      expect(surface.color, c.surface);
      expect(surface.shadowOffset, light.metrics.shadowOffsetSmall);
      expect(
        tester.getSemantics(find.byType(NeoIconButton)),
        matchesSemantics(
          label: 'Favorite',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.tap(find.byType(NeoIconButton));
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('centers the icon and sizes it', (tester) async {
      await tester.pumpWidget(
        testApp(
          NeoIconButton.primary(
            icon: const Icon(_star),
            semanticLabel: 'Star',
            size: NeoButtonSize.large,
            onPressed: () {},
          ),
        ),
      );
      final surface = _surface(tester, find.byType(NeoIconButton));
      final box = surface.boxRect.shift(
        tester.getTopLeft(find.byType(NeoIconButton)),
      );
      expect(box.size, const Size(64, 64));
      expect(tester.getCenter(find.byType(Icon)), box.center);
      final icon = tester.element(find.byType(Icon));
      expect(IconTheme.of(icon).size, 26);
      expect(IconTheme.of(icon).color, c.onPrimary);
    });

    testWidgets('the icon theme style comes before the variant', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          NeoIconButton(
            icon: const Icon(_star),
            semanticLabel: 'Star',
            onPressed: () {},
          ),
          theme: NeoThemeData.light(
            button: const NeoButtonThemeData(
              secondary: NeoButtonStyle(radius: 3),
              icon: NeoButtonStyle(radius: 22),
            ),
          ),
        ),
      );
      expect(_surface(tester, find.byType(NeoIconButton)).radius, 22);
    });
  });

  group('NeoLinkButton', () {
    Finder visible() => find.descendant(
      of: find.byType(NeoLinkButton),
      matching: find.byType(NeoSurfaceBox),
    );

    testWidgets('the tap area is at least minTapTarget around the text', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(NeoLinkButton(label: 'See all', onPressed: () => taps++)),
      );
      expect(find.text('SEE ALL'), findsOneWidget);
      expect(tester.getSize(find.byType(NeoLinkButton)).height, 44);
      expect(tester.getSize(visible()).height, lessThan(44));

      // Below the text but inside the tap area.
      final area = tester.getRect(find.byType(NeoLinkButton));
      await tester.tapAt(Offset(area.center.dx, area.bottom - 2));
      expect(taps, 1);
    });

    testWidgets('has a thick underline in the text color', (tester) async {
      await tester.pumpWidget(
        testApp(NeoLinkButton(label: 'Link', onPressed: () {})),
      );
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(NeoLinkButton),
          matching: find.byType(DecoratedBox),
        ),
      );
      final border = (box.decoration as BoxDecoration).border! as Border;
      expect(border.bottom.width, light.metrics.borderWidth);
      expect(border.bottom.color, c.onBackground);
      expect(_textColor(tester, 'LINK'), c.onBackground);
    });

    testWidgets('hover highlights it with the accent', (tester) async {
      final states = WidgetStatesController();
      addTearDown(states.dispose);
      await tester.pumpWidget(
        testApp(
          NeoLinkButton(
            label: 'Link',
            onPressed: () {},
            statesController: states,
          ),
        ),
      );
      final surface = tester.renderObject<RenderNeoSurface>(visible());
      expect(surface.color.a, 0);
      states.update(WidgetState.hovered, true);
      await tester.pump();
      expect(surface.color, c.accent);
      expect(_textColor(tester, 'LINK'), c.onAccent);
    });

    testWidgets('disabled is muted', (tester) async {
      await tester.pumpWidget(
        testApp(const NeoLinkButton(label: 'Link', onPressed: null)),
      );
      expect(_textColor(tester, 'LINK'), c.onDisabled);
    });

    testWidgets('focus shows the ring', (tester) async {
      final states = WidgetStatesController();
      addTearDown(states.dispose);
      await tester.pumpWidget(
        testApp(
          NeoLinkButton(
            label: 'Link',
            onPressed: () {},
            statesController: states,
          ),
        ),
      );
      states.update(WidgetState.focused, true);
      await tester.pump();
      expect(
        tester.renderObject<RenderNeoSurface>(visible()).focusColor,
        c.focus,
      );
    });

    testWidgets('only the link theme style applies', (tester) async {
      await tester.pumpWidget(
        testApp(
          NeoLinkButton(label: 'Link', onPressed: () {}),
          theme: NeoThemeData.light(
            button: NeoButtonThemeData(
              style: NeoButtonStyle.from(foregroundColor: _red),
              link: NeoButtonStyle.from(
                foregroundColor: const Color(0xFF00FF00),
              ),
            ),
          ),
        ),
      );
      expect(_textColor(tester, 'LINK'), const Color(0xFF00FF00));
    });
  });
}
