import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism/src/components/menu/menu_core.dart';

import '../helpers/app.dart';

final NeoColors _c = NeoThemeData.light().colors;

const List<String> _fruits = [
  'Apple',
  'Apricot',
  'Banana',
  'Blueberry',
  'Cherry',
];

Iterable<String> _starting(String text) => text.isEmpty
    ? const []
    : _fruits.where((f) => f.toLowerCase().startsWith(text.toLowerCase()));

Finder get _panel => find.byType(NeoMenuPanel);

Widget _field({
  FocusNode? focus,
  TextEditingController? controller,
  ValueChanged<String>? onSelected,
  String? helper,
  bool enabled = true,
  Iterable<String> Function(String)? options,
}) => SizedBox(
  width: 280,
  child: NeoAutocomplete<String>(
    label: 'Fruit',
    hint: 'Type a fruit',
    helper: helper,
    focusNode: focus,
    controller: controller,
    enabled: enabled,
    optionsBuilder: options ?? _starting,
    onSelected: onSelected,
  ),
);

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(EditableText), text);
  await tester.pump();
}

Color _itemFill(WidgetTester tester, String label) => tester
    .widget<ColoredBox>(
      find
          .ancestor(of: find.text(label), matching: find.byType(ColoredBox))
          .first,
    )
    .color;

void main() {
  tearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );

  testWidgets('typing shows the matching options', (tester) async {
    await tester.pumpWidget(overlayApp(_field()));
    expect(_panel, findsNothing);
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    // Nothing for an empty text.
    expect(_panel, findsNothing);
    await _type(tester, 'ap');
    expect(_panel, findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('Apricot'), findsOneWidget);
    expect(find.text('Banana'), findsNothing);
    await _type(tester, 'b');
    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
    // No match: no menu.
    await _type(tester, 'xyz');
    expect(_panel, findsNothing);
  });

  testWidgets('a tap on an option puts it in the field and hides the menu', (
    tester,
  ) async {
    final chosen = <String>[];
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      overlayApp(
        _field(focus: focus, controller: controller, onSelected: chosen.add),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await _type(tester, 'bl');
    await tester.tap(find.text('Blueberry'));
    await tester.pumpAndSettle();
    expect(chosen, ['Blueberry']);
    expect(controller.text, 'Blueberry');
    expect(controller.selection, const TextSelection.collapsed(offset: 9));
    expect(_panel, findsNothing);
    // The focus stays in the field.
    expect(focus.hasFocus, isTrue);
    // Typing again shows the menu again.
    await _type(tester, 'Blue');
    expect(_panel, findsOneWidget);
  });

  testWidgets('below the field box, as wide as it, above the helper', (
    tester,
  ) async {
    await tester.pumpWidget(overlayApp(_field(helper: 'Any fruit')));
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await _type(tester, 'a');
    final box = tester.getRect(
      find
          .descendant(
            of: find.byType(NeoTextField),
            matching: find.byType(NeoSurfaceBox),
          )
          .first,
    );
    final menu = tester.getRect(
      find.descendant(of: _panel, matching: find.byType(NeoInteraction)).first,
    );
    final helper = tester.getRect(find.text('Any fruit'));
    expect(menu.left, greaterThan(box.left));
    expect(menu.top, greaterThan(box.bottom));
    // The menu covers the helper.
    expect(menu.top, lessThan(helper.bottom));
    final panel = tester.getRect(
      find.descendant(of: _panel, matching: find.byType(NeoSurfaceBox)).first,
    );
    expect(panel.left, box.left);
    expect(panel.width, box.width);
  });

  testWidgets('losing the focus hides the menu', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(overlayApp(_field(focus: focus)));
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await _type(tester, 'a');
    expect(_panel, findsOneWidget);
    focus.unfocus();
    await tester.pump();
    expect(_panel, findsNothing);
    focus.requestFocus();
    await tester.pump();
    // The focus change is applied after this frame.
    await tester.pump();
    expect(_panel, findsOneWidget);
  });

  group('keyboard', () {
    setUp(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional,
    );

    testWidgets('arrows move the highlight, Enter chooses', (tester) async {
      final chosen = <String>[];
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        overlayApp(_field(focus: focus, onSelected: chosen.add)),
      );
      focus.requestFocus();
      await tester.pump();
      await _type(tester, 'b');
      // The first is highlighted as a focused item.
      expect(_itemFill(tester, 'Banana'), _c.accent);
      expect(_itemFill(tester, 'Blueberry'), isNot(_c.accent));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_itemFill(tester, 'Blueberry'), _c.accent);
      expect(_itemFill(tester, 'Banana'), isNot(_c.accent));
      // It wraps around.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_itemFill(tester, 'Banana'), _c.accent);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(_itemFill(tester, 'Blueberry'), _c.accent);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(chosen, ['Blueberry']);
      expect(_panel, findsNothing);
      expect(focus.hasFocus, isTrue);
    });

    testWidgets('Escape hides the menu, typing shows it again', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(overlayApp(_field(focus: focus)));
      focus.requestFocus();
      await tester.pump();
      await _type(tester, 'a');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(_panel, findsNothing);
      expect(focus.hasFocus, isTrue);
      await _type(tester, 'ap');
      expect(_panel, findsOneWidget);
    });

    testWidgets('with no menu, Enter submits the field', (tester) async {
      final submitted = <String>[];
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        overlayApp(
          SizedBox(
            width: 280,
            child: NeoAutocomplete<String>(
              focusNode: focus,
              optionsBuilder: _starting,
              onSubmitted: submitted.add,
            ),
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      await _type(tester, 'xyz');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(submitted, ['xyz']);
    });
  });

  testWidgets('on a touch screen nothing is highlighted', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    await tester.pumpWidget(overlayApp(_field()));
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await _type(tester, 'b');
    expect(_itemFill(tester, 'Banana'), isNot(_c.accent));
  });

  testWidgets('a long list scrolls to the highlighted option', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    final many = [for (var i = 0; i < 30; i++) 'Item $i'];
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      overlayApp(
        _field(focus: focus, options: (text) => text.isEmpty ? const [] : many),
        alignment: Alignment.topCenter,
      ),
    );
    focus.requestFocus();
    await tester.pump();
    await _type(tester, 'i');
    for (var i = 0; i < 20; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    final panel = tester.getRect(_panel);
    final item = tester.getRect(find.text('Item 20'));
    expect(panel.top, lessThan(item.top));
    expect(panel.bottom, greaterThan(item.bottom));
  });

  testWidgets('the options can be other objects', (tester) async {
    final chosen = <(String, int)>[];
    await tester.pumpWidget(
      overlayApp(
        SizedBox(
          width: 280,
          child: NeoAutocomplete<(String, int)>(
            optionsBuilder: (text) => [
              ('Kyiv', 1),
              ('Lviv', 2),
            ].where((c) => text.isNotEmpty && c.$1.contains(text)),
            displayStringForOption: (c) => c.$1,
            onSelected: chosen.add,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await _type(tester, 'viv');
    await tester.tap(find.text('Lviv'));
    await tester.pumpAndSettle();
    expect(chosen, [('Lviv', 2)]);
  });

  testWidgets('disabled: no menu', (tester) async {
    await tester.pumpWidget(overlayApp(_field(enabled: false)));
    await tester.tap(find.byType(EditableText), warnIfMissed: false);
    await tester.pump();
    expect(_panel, findsNothing);
  });

  testWidgets('the options are read as buttons', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(overlayApp(_field()));
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await _type(tester, 'ch');
    expect(
      tester.getSemantics(find.text('Cherry')),
      matchesSemantics(
        label: 'Cherry',
        isButton: true,
        hasTapAction: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('menu style beats theme', (tester) async {
    await tester.pumpWidget(
      overlayApp(
        const SizedBox(
          width: 280,
          child: NeoAutocomplete<String>(
            optionsBuilder: _starting,
            menuStyle: NeoMenuStyle(backgroundColor: Color(0xFF00FF00)),
          ),
        ),
        theme: NeoThemeData.light(
          menu: const NeoMenuStyle(
            backgroundColor: Color(0xFFFF0000),
            itemMinHeight: 60,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await _type(tester, 'a');
    final surface = tester.widget<NeoSurface>(
      find.descendant(of: _panel, matching: find.byType(NeoSurface)).first,
    );
    expect(surface.color, const Color(0xFF00FF00));
    expect(
      tester
          .getSize(
            find
                .descendant(of: _panel, matching: find.byType(NeoInteraction))
                .first,
          )
          .height,
      60,
    );
  });
}
