import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

RenderNeoSurface _surface(WidgetTester tester) =>
    tester.renderObject<RenderNeoSurface>(
      find.descendant(
        of: find.byType(NeoChip),
        matching: find.byType(NeoSurfaceBox),
      ),
    );

/// The paragraph showing [visible], as drawn (not as read aloud).
Finder _shown(String visible) => find.byWidgetPredicate(
  (w) =>
      w is RichText &&
      w.text.toPlainText(includeSemanticsLabels: false).contains(visible),
);

Color? _textColor(WidgetTester tester, String visible) =>
    tester.widget<RichText>(_shown(visible)).text.style?.color;

void main() {
  final light = NeoThemeData.light();
  final c = light.colors;
  final m = light.metrics;

  group('toggle', () {
    testWidgets('a tap asks for the opposite value', (tester) async {
      final values = <bool>[];
      await tester.pumpWidget(
        testApp(NeoChip(label: 'Kyiv', onSelected: values.add)),
      );
      await tester.tap(find.byType(NeoChip));
      await tester.pumpWidget(
        testApp(NeoChip(label: 'Kyiv', selected: true, onSelected: values.add)),
      );
      await tester.tap(find.byType(NeoChip));
      expect(values, [true, false]);
    });

    testWidgets('unselected: surface colors, small shadow, no check', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(NeoChip(label: 'Kyiv', onSelected: (_) {})),
      );
      final surface = _surface(tester);
      expect(surface.color, c.surface);
      expect(surface.borderWidth, m.borderWidthThin);
      expect(surface.shadowOffset, m.shadowOffsetSmall);
      expect(_textColor(tester, 'KYIV'), c.onSurface);
      expect(find.byType(NeoGlyph), findsNothing);
    });

    testWidgets('selected: inverted with a check mark, not color alone', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          NeoChip(
            label: 'Kyiv',
            selected: true,
            icon: const SizedBox(key: Key('icon')),
            onSelected: (_) {},
          ),
        ),
      );
      expect(_surface(tester).color, c.inverse);
      expect(_textColor(tester, 'KYIV'), c.onInverse);
      final check = tester.widget<NeoGlyph>(find.byType(NeoGlyph));
      expect(check.shape, NeoGlyphShape.check);
      expect(find.byKey(const Key('icon')), findsNothing);
    });

    testWidgets('screen readers get the label, selected state and tap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(NeoChip(label: 'Kyiv', selected: true, onSelected: (_) {})),
      );
      expect(
        tester.getSemantics(find.byType(NeoChip)),
        matchesSemantics(
          label: 'Kyiv',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasSelectedState: true,
          isSelected: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('Space toggles a focused chip', (tester) async {
      final values = <bool>[];
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        testApp(
          NeoChip(label: 'Kyiv', focusNode: focus, onSelected: values.add),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump(light.motion.pressHold);
      expect(values, [true]);
    });
  });

  group('size', () {
    testWidgets('a 40 px box plus its 4 px shadow: the tap target', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(NeoChip(label: 'Kyiv', onSelected: (_) {})),
      );
      expect(_surface(tester).boxRect.height, 40);
      expect(tester.getSize(find.byType(NeoChip)).height, m.minTapTarget);
    });

    testWidgets('selecting and hovering never change the height', (
      tester,
    ) async {
      final controller = WidgetStatesController();
      addTearDown(controller.dispose);
      Widget chip({required bool selected}) => testApp(
        NeoChip(
          label: 'Kyiv',
          selected: selected,
          statesController: controller,
          onSelected: (_) {},
        ),
      );
      await tester.pumpWidget(chip(selected: false));
      final height = tester.getSize(find.byType(NeoChip)).height;
      controller.value = {WidgetState.hovered};
      await tester.pumpWidget(chip(selected: true));
      expect(tester.getSize(find.byType(NeoChip)).height, height);
      expect(_surface(tester).shadowSpace, m.shadowOffsetSmall);
    });
  });

  group('delete', () {
    testWidgets('the cross calls onDeleted, not onSelected', (tester) async {
      var deletes = 0;
      var toggles = 0;
      await tester.pumpWidget(
        testApp(
          NeoChip(
            label: 'Kyiv',
            onSelected: (_) => toggles++,
            onDeleted: () => deletes++,
            deleteLabel: 'Remove Kyiv',
          ),
        ),
      );
      final cross = find.byWidgetPredicate(
        (w) => w is NeoGlyph && w.shape == NeoGlyphShape.close,
      );
      await tester.tap(cross);
      expect(deletes, 1);
      expect(toggles, 0);
      await tester.tap(_shown('KYIV'));
      expect(toggles, 1);
    });

    testWidgets('the cross is its own labelled button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(
          NeoChip(label: 'Kyiv', onDeleted: () {}, deleteLabel: 'Remove Kyiv'),
        ),
      );
      expect(find.bySemanticsLabel('Remove Kyiv'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Remove Kyiv')),
        matchesSemantics(
          label: 'Remove Kyiv',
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

    Widget deletable({
      VoidCallback? onDeleted,
      ValueChanged<bool>? onSelected,
    }) => NeoChip(
      label: 'Kyiv',
      onSelected: onSelected ?? (_) {},
      onDeleted: onDeleted ?? () {},
      deleteLabel: 'Remove Kyiv',
    );

    testWidgets('the zone covers the chip end: border and shadow too', (
      tester,
    ) async {
      var deletes = 0;
      var toggles = 0;
      await tester.pumpWidget(
        testApp(
          deletable(onDeleted: () => deletes++, onSelected: (_) => toggles++),
        ),
      );
      final chip = tester.getRect(find.byType(NeoChip));
      // Slot 36 + border 2 + shadow 4 from the end, the whole height.
      for (final point in [
        chip.topRight + const Offset(-1, 1),
        chip.bottomRight + const Offset(-1, -1),
        chip.centerRight + const Offset(-41, 0),
      ]) {
        await tester.tapAt(point);
      }
      expect(deletes, 3);
      expect(toggles, 0);
      await tester.tapAt(chip.centerRight + const Offset(-44, 0));
      expect(toggles, 1);
      expect(deletes, 3);
    });

    testWidgets('holding the cross never presses the chip', (tester) async {
      await tester.pumpWidget(testApp(deletable()));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(NeoGlyph)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(_surface(tester).pressed, isFalse);
      // The slot shows the press instead: filled, cross in the fill color.
      final slot = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byType(NeoGlyph),
              matching: find.byType(DecoratedBox),
            )
            .last,
      );
      expect((slot.decoration as BoxDecoration).color, c.onSurface);
      expect(tester.widget<NeoGlyph>(find.byType(NeoGlyph)).color, c.surface);
      await gesture.up();
    });

    testWidgets('works in tight and in unbounded width', (tester) async {
      var deletes = 0;
      await tester.pumpWidget(
        testApp(
          SizedBox(width: 240, child: deletable(onDeleted: () => deletes++)),
        ),
      );
      expect(tester.getSize(find.byType(NeoChip)).width, 240);
      await tester.tapAt(
        tester.getRect(find.byType(NeoChip)).centerRight - const Offset(8, 0),
      );
      expect(deletes, 1);

      await tester.pumpWidget(
        testApp(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [deletable(onDeleted: () => deletes++)]),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tapAt(
        tester.getRect(find.byType(NeoChip)).centerRight - const Offset(8, 0),
      );
      expect(deletes, 2);
    });

    testWidgets('right to left: the zone is on the left', (tester) async {
      var deletes = 0;
      await tester.pumpWidget(
        testApp(
          Directionality(
            textDirection: TextDirection.rtl,
            child: deletable(onDeleted: () => deletes++),
          ),
        ),
      );
      final chip = tester.getRect(find.byType(NeoChip));
      expect(
        tester.getCenter(find.byType(NeoGlyph)).dx,
        lessThan(chip.center.dx),
      );
      await tester.tapAt(chip.centerLeft + const Offset(2, 0));
      expect(deletes, 1);
    });

    testWidgets('a chip that can only be deleted is not shown disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          NeoChip(label: 'Kyiv', onDeleted: () {}, deleteLabel: 'Remove Kyiv'),
        ),
      );
      expect(_surface(tester).color, c.surface);
      expect(_surface(tester).shadowOffset, m.shadowOffsetSmall);
    });

    testWidgets('needs a deleteLabel', (tester) async {
      expect(
        () => NeoChip(label: 'Kyiv', onDeleted: () {}),
        throwsAssertionError,
      );
    });
  });

  testWidgets('without callbacks it is disabled', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(testApp(const NeoChip(label: 'Kyiv')));
    final surface = _surface(tester);
    expect(surface.color, c.disabled);
    expect(surface.shadowOffset, Offset.zero);
    expect(_textColor(tester, 'KYIV'), c.onDisabled);
    expect(
      tester.getSemantics(find.byType(NeoChip)),
      matchesSemantics(label: 'Kyiv', hasEnabledState: true),
    );
    handle.dispose();
  });

  group('style', () {
    testWidgets('from() keeps the default disabled look', (tester) async {
      final style = NeoChipStyle.from(backgroundColor: const Color(0xFF00FF00));
      await tester.pumpWidget(
        testApp(NeoChip(label: 'A', style: style, onSelected: (_) {})),
      );
      expect(_surface(tester).color, const Color(0xFF00FF00));
      await tester.pumpWidget(testApp(NeoChip(label: 'A', style: style)));
      expect(_surface(tester).color, c.disabled);
    });

    testWidgets('the theme style applies, the widget style wins', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          NeoChip(
            label: 'Kyiv',
            style: const NeoChipStyle(uppercase: false),
            onSelected: (_) {},
          ),
          theme: NeoThemeData.light().copyWith(
            chip: const NeoChipStyle(radius: 20, uppercase: true),
          ),
        ),
      );
      expect(_surface(tester).radius, 20);
      expect(find.text('Kyiv'), findsOneWidget);
    });
  });
}
