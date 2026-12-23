import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

final NeoColors _c = NeoThemeData.light().colors;

const List<NeoSelectItem<String>> _fruits = [
  NeoSelectItem(value: 'apple', label: 'Apple'),
  NeoSelectItem(value: 'banana', label: 'Banana'),
  NeoSelectItem(value: 'cherry', label: 'Cherry', enabled: false),
  NeoSelectItem(value: 'date', label: 'Date'),
];

/// A select that keeps its value, for tests that choose.
class _Host extends StatefulWidget {
  const _Host({
    super.key,
    this.initial,
    this.focusNode,
    this.items = _fruits,
    this.enabled = true,
    this.error,
    this.onChanged,
  });

  final String? initial;
  final FocusNode? focusNode;
  final List<NeoSelectItem<String>> items;
  final bool enabled;
  final String? error;
  final ValueChanged<String>? onChanged;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late String? value = widget.initial;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 280,
    child: NeoSelect<String>(
      label: 'Fruit',
      hint: 'Pick one',
      helper: 'Any will do',
      error: widget.error,
      focusNode: widget.focusNode,
      items: widget.items,
      value: value,
      onChanged: widget.enabled
          ? (v) {
              setState(() => value = v);
              widget.onChanged?.call(v);
            }
          : null,
    ),
  );
}

Finder get _menu => find.byWidgetPredicate(
  (w) => w.runtimeType.toString().startsWith('_Menu<'),
);

Finder _item(String label) =>
    find.descendant(of: _menu, matching: find.text(label));

RenderNeoSurface _surface(WidgetTester tester, Finder of) =>
    tester.renderObject<RenderNeoSurface>(
      find.descendant(of: of, matching: find.byType(NeoSurfaceBox)).first,
    );

void main() {
  testWidgets('shows the hint, then the chosen item', (tester) async {
    await tester.pumpWidget(overlayApp(const _Host()));
    expect(find.text('Pick one'), findsOneWidget);
    expect(find.text('Fruit'), findsOneWidget);
    expect(find.text('Any will do'), findsOneWidget);
    expect(find.byIcon(NeoIcons.keyboardArrowDown), findsOneWidget);

    await tester.pumpWidget(
      overlayApp(const _Host(key: ValueKey(2), initial: 'banana')),
    );
    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Pick one'), findsNothing);
  });

  testWidgets('the box presses into its shadow while held', (tester) async {
    await tester.pumpWidget(overlayApp(const _Host()));
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Pick one')),
    );
    await tester.pump();
    expect(_surface(tester, find.byType(NeoSelect<String>)).pressed, isTrue);
    await finger.up();
    await tester.pumpAndSettle();
    expect(_surface(tester, find.byType(NeoSelect<String>)).pressed, isFalse);
    expect(_menu, findsOneWidget);
  });

  testWidgets('a press on a box that has the focus does not show', (
    tester,
  ) async {
    await tester.pumpWidget(overlayApp(const _Host()));
    RenderNeoSurface box() => _surface(tester, find.byType(NeoSelect<String>));
    // Open: the box has the focus; a press closes the menu, unpressed.
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    var finger = await tester.startGesture(
      tester.getCenter(find.text('Pick one')),
    );
    await tester.pump();
    expect(box().pressed, isFalse);
    await finger.up();
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
    // Closed but still focused: a press opens it, unpressed.
    finger = await tester.startGesture(tester.getCenter(find.text('Pick one')));
    await tester.pump();
    expect(box().pressed, isFalse);
    await finger.up();
    await tester.pumpAndSettle();
    expect(_menu, findsOneWidget);
  });

  testWidgets('a tap opens the menu, a tap on an item chooses it', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(overlayApp(_Host(onChanged: chosen.add)));
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    expect(_menu, findsOneWidget);
    expect(find.byIcon(NeoIcons.keyboardArrowUp), findsOneWidget);

    await tester.tap(_item('Date'));
    await tester.pumpAndSettle();
    expect(chosen, ['date']);
    expect(_menu, findsNothing);
    expect(find.text('Date'), findsOneWidget);
  });

  testWidgets('the chosen item is marked in the menu', (tester) async {
    await tester.pumpWidget(overlayApp(const _Host(initial: 'banana')));
    await tester.tap(find.text('Banana'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: _menu, matching: find.byIcon(NeoIcons.check)),
      findsOneWidget,
    );
    final mark = tester.getCenter(
      find.descendant(of: _menu, matching: find.byIcon(NeoIcons.check)),
    );
    final row = tester.getRect(_item('Banana'));
    expect(mark.dy, closeTo(row.center.dy, 1));
  });

  testWidgets('in a menu that scrolls, the chosen item shows its press '
      'before the menu goes', (tester) async {
    final many = [
      for (var i = 0; i < 20; i++)
        NeoSelectItem(value: 'v$i', label: 'Item $i'),
    ];
    await tester.pumpWidget(overlayApp(_Host(items: many)));
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    // The tap reaches the item only when the finger lifts.
    await tester.tap(_item('Item 2'));
    await tester.pump();
    final fill = tester.widget<ColoredBox>(
      find
          .ancestor(of: _item('Item 2'), matching: find.byType(ColoredBox))
          .first,
    );
    expect(fill.color, _c.accent);
    expect(_menu, findsOneWidget);
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
    expect(find.text('Item 2'), findsOneWidget);
  });

  testWidgets('a disabled item cannot be chosen', (tester) async {
    final chosen = <String>[];
    await tester.pumpWidget(overlayApp(_Host(onChanged: chosen.add)));
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    await tester.tap(_item('Cherry'));
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);
    expect(_menu, findsOneWidget);
  });

  testWidgets('a tap outside closes the menu and changes nothing', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      overlayApp(
        ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: SizedBox.expand(
            child: Center(child: _Host(onChanged: chosen.add)),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
    expect(chosen, isEmpty);
  });

  testWidgets('a tap on the box closes an open menu', (tester) async {
    await tester.pumpWidget(overlayApp(const _Host()));
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
  });

  testWidgets('shows the focus ring like a text field', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      overlayApp(
        ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: SizedBox.expand(
            child: Center(child: _Host(focusNode: focus)),
          ),
        ),
      ),
    );
    bool focused() => tester
        .widget<NeoSurface>(
          find
              .descendant(
                of: find.byType(NeoSelect<String>),
                matching: find.byType(NeoSurface),
              )
              .first,
        )
        .focused;
    expect(focused(), isFalse);

    // A tap opens it: the ring shows.
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    expect(focused(), isTrue);

    // Chosen by a tap: the menu closes, the focus and its ring stay.
    await tester.tap(_item('Apple'));
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
    expect(focused(), isTrue);
    expect(focus.hasFocus, isTrue);

    // A tap outside takes the focus, and the ring, away.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isFalse);
    expect(focused(), isFalse);
  });

  testWidgets('a tap outside an open menu takes the focus away', (
    tester,
  ) async {
    await tester.pumpWidget(
      overlayApp(
        const ColoredBox(
          color: Color(0xFFFFFFFF),
          child: SizedBox.expand(child: Center(child: _Host())),
        ),
      ),
    );
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
    final box = find
        .descendant(
          of: find.byType(NeoSelect<String>),
          matching: find.byType(NeoSurface),
        )
        .first;
    expect(tester.widget<NeoSurface>(box).focused, isFalse);
  });

  testWidgets('a tap on a text field moves the focus there', (tester) async {
    final field = FocusNode();
    addTearDown(field.dispose);
    await tester.pumpWidget(
      overlayApp(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 280,
              child: NeoTextField(focusNode: field, hint: 'Text'),
            ),
            const _Host(),
          ],
        ),
        alignment: Alignment.topCenter,
      ),
    );
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    expect(_menu, findsOneWidget);
    // The menu opens below the select; the field is above it.
    await tester.tapAt(
      tester.getBottomRight(find.byType(EditableText)) - const Offset(5, 5),
    );
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
    expect(field.hasFocus, isTrue);
  });

  group('keyboard', () {
    late FocusNode focus;
    setUp(() => focus = FocusNode());
    tearDown(() => focus.dispose());

    testWidgets('Enter opens on the chosen item, arrows move, Enter '
        'chooses', (tester) async {
      final chosen = <String>[];
      await tester.pumpWidget(
        overlayApp(
          _Host(initial: 'banana', focusNode: focus, onChanged: chosen.add),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_menu, findsOneWidget);
      expect(focus.hasFocus, isFalse);
      // Down from Banana skips nothing but disabled Cherry: Date.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(chosen, ['date']);
      expect(_menu, findsNothing);
      // Chosen by the keyboard: the ring stays on the box.
      expect(focus.hasFocus, isTrue);
      expect(
        tester
            .widget<NeoSurface>(
              find
                  .descendant(
                    of: find.byType(NeoSelect<String>),
                    matching: find.byType(NeoSurface),
                  )
                  .first,
            )
            .focused,
        isTrue,
      );
    });

    testWidgets('an arrow key opens it too', (tester) async {
      await tester.pumpWidget(overlayApp(_Host(focusNode: focus)));
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_menu, findsOneWidget);
    });

    testWidgets('Escape closes it and gives the focus back to the box', (
      tester,
    ) async {
      await tester.pumpWidget(overlayApp(_Host(focusNode: focus)));
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_menu, findsNothing);
      expect(focus.hasFocus, isTrue);
    });

    testWidgets('Tab closes it and moves on', (tester) async {
      final next = FocusNode();
      addTearDown(next.dispose);
      await tester.pumpWidget(
        overlayApp(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Host(focusNode: focus),
              Focus(focusNode: next, child: const SizedBox(height: 10)),
            ],
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_menu, findsNothing);
      expect(next.hasFocus, isTrue);
    });
  });

  group('placement', () {
    testWidgets('below the box, as wide as it', (tester) async {
      await tester.pumpWidget(overlayApp(const _Host()));
      await tester.tap(find.text('Pick one'));
      await tester.pumpAndSettle();
      final box = tester.getRect(
        find
            .descendant(
              of: find.byType(NeoSelect<String>),
              matching: find.byType(NeoSurfaceBox),
            )
            .first,
      );
      final menu = tester.getRect(
        find.descendant(of: _menu, matching: find.byType(NeoSurfaceBox)).first,
      );
      expect(menu.left, box.left);
      expect(menu.width, box.width);
      expect(menu.top, greaterThan(box.bottom));
    });

    testWidgets('above it when there is no room below', (tester) async {
      await tester.pumpWidget(
        overlayApp(const _Host(), alignment: Alignment.bottomCenter),
      );
      await tester.tap(find.text('Pick one'));
      await tester.pumpAndSettle();
      final box = tester.getRect(
        find
            .descendant(
              of: find.byType(NeoSelect<String>),
              matching: find.byType(NeoSurfaceBox),
            )
            .first,
      );
      final menu = tester.getRect(
        find.descendant(of: _menu, matching: find.byType(NeoSurfaceBox)).first,
      );
      expect(menu.bottom, lessThan(box.top));
    });

    testWidgets('a long menu scrolls and shows the chosen item', (
      tester,
    ) async {
      final many = [
        for (var i = 0; i < 40; i++)
          NeoSelectItem(value: 'v$i', label: 'Item $i'),
      ];
      await tester.pumpWidget(
        overlayApp(
          _Host(items: many, initial: 'v30'),
          alignment: Alignment.topCenter,
        ),
      );
      await tester.tap(find.text('Item 30'));
      await tester.pumpAndSettle();
      final menu = tester.getRect(
        find.descendant(of: _menu, matching: find.byType(NeoSurfaceBox)).first,
      );
      expect(menu.height, lessThanOrEqualTo(320));
      final chosen = tester.getRect(_item('Item 30'));
      expect(menu.contains(chosen.center), isTrue);
    });
  });

  testWidgets('the menu stays open and follows the box as the page '
      'scrolls', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      overlayApp(
        SingleChildScrollView(
          controller: scroll,
          child: Column(
            children: [
              const SizedBox(height: 100),
              _Host(focusNode: focus),
              const SizedBox(height: 2000),
            ],
          ),
        ),
        alignment: Alignment.topCenter,
      ),
    );
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    Rect box() => tester.getRect(
      find
          .descendant(
            of: find.byType(NeoSelect<String>),
            matching: find.byType(NeoSurfaceBox),
          )
          .first,
    );
    Rect menu() => tester.getRect(
      find.descendant(of: _menu, matching: find.byType(NeoSurfaceBox)).first,
    );
    final gap = menu().top - box().bottom;

    // A drag on the page scrolls it: no tap, so nothing closes.
    // Below the menu, on the page.
    await tester.dragFrom(Offset(box().center.dx, 550), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
    expect(_menu, findsOneWidget);
    expect(menu().top - box().bottom, gap);
    expect(menu().left, box().left);

    // A scroll that is not a drag, as with a mouse wheel.
    scroll.jumpTo(10);
    await tester.pump();
    expect(_menu, findsOneWidget);
    expect(menu().top - box().bottom, gap);

    // The items still take taps where they are now.
    await tester.tap(_item('Date'));
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
    expect(find.text('Date'), findsOneWidget);
    expect(focus.hasFocus, isTrue);
  });

  testWidgets('moving in a long menu does not scroll the page', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final many = [
      for (var i = 0; i < 40; i++)
        NeoSelectItem(value: 'v$i', label: 'Item $i'),
    ];
    await tester.pumpWidget(
      overlayApp(
        SingleChildScrollView(
          controller: scroll,
          child: Column(
            children: [
              const SizedBox(height: 40),
              _Host(items: many, focusNode: focus),
              const SizedBox(height: 2000),
            ],
          ),
        ),
        alignment: Alignment.topCenter,
      ),
    );
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    for (var i = 0; i < 12; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(scroll.offset, 0);
    final menu = tester.getRect(
      find.descendant(of: _menu, matching: find.byType(NeoSurfaceBox)).first,
    );
    final focused = tester.getRect(
      find.ancestor(
        of: _item('Item 12'),
        matching: find.byType(NeoInteraction),
      ),
    );
    expect(menu.top <= focused.top && focused.bottom <= menu.bottom, isTrue);
  });

  testWidgets('disabled: no menu, the disabled look', (tester) async {
    await tester.pumpWidget(overlayApp(const _Host(enabled: false)));
    await tester.tap(find.text('Pick one'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
    final box = _surface(tester, find.byType(NeoSelect<String>));
    expect(box.color, _c.disabled);
    expect(box.borderColor, _c.onDisabled);
  });

  testWidgets('an error shows instead of the helper, in danger', (
    tester,
  ) async {
    await tester.pumpWidget(overlayApp(const _Host(error: 'Required')));
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Any will do'), findsNothing);
    final box = _surface(tester, find.byType(NeoSelect<String>));
    expect(box.borderColor, _c.danger);
  });

  testWidgets('looks like a text field', (tester) async {
    await tester.pumpWidget(
      overlayApp(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Host(),
            SizedBox(width: 280, child: NeoTextField(hint: 'Text')),
          ],
        ),
      ),
    );
    final select = _surface(tester, find.byType(NeoSelect<String>));
    final field = _surface(tester, find.byType(NeoTextField));
    expect(select.size.height, field.size.height);
    expect(select.color, field.color);
    expect(select.borderColor, field.borderColor);
    expect(select.shadowOffset, field.shadowOffset);
  });

  testWidgets('is read as a button with its value and state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(overlayApp(const _Host(initial: 'banana')));
    expect(
      tester.getSemantics(
        find
            .descendant(
              of: find.byType(NeoSelect<String>),
              matching: find.byType(NeoInteraction),
            )
            .first,
      ),
      matchesSemantics(
        label: 'Fruit',
        value: 'Banana',
        hint: 'Any will do',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasExpandedState: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('menu style beats theme, theme beats defaults', (tester) async {
    await tester.pumpWidget(
      overlayApp(
        SizedBox(
          width: 280,
          child: NeoSelect<String>(
            items: _fruits,
            value: null,
            hint: 'Pick one',
            onChanged: (_) {},
            menuStyle: const NeoMenuStyle(radius: 6),
          ),
        ),
        theme: NeoThemeData.light().copyWith(
          menu: const NeoMenuStyle(
            radius: 2,
            backgroundColor: Color(0xFF00FF00),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    final menu = _surface(tester, _menu);
    expect(menu.radius, 6);
    expect(menu.color, const Color(0xFF00FF00));
    expect(menu.borderColor, _c.border);
  });
}
