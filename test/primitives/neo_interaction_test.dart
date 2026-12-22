import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

/// Records what the builder saw.
class _Log {
  int builds = 0;
  Set<WidgetState> states = {};
  Animation<double>? press;
}

Widget _button(
  _Log log, {
  VoidCallback? onPressed,
  VoidCallback? onLongPress,
  bool? selected,
  bool? checked,
  FocusNode? focusNode,
  WidgetStatesController? controller,
  bool enableFeedback = true,
  String? semanticLabel,
}) {
  return NeoInteraction(
    onPressed: onPressed,
    onLongPress: onLongPress,
    selected: selected,
    checked: checked,
    focusNode: focusNode,
    statesController: controller,
    enableFeedback: enableFeedback,
    semanticLabel: semanticLabel,
    builder: (context, states, press) {
      log
        ..builds += 1
        ..states = {...states}
        ..press = press;
      return NeoSurface(
        press: press,
        focused: states.contains(WidgetState.focused),
        child: const SizedBox(width: 100, height: 40, child: Text('OK')),
      );
    },
  );
}

void main() {
  // press 90 ms, hold 140 ms by default.
  const press = Duration(milliseconds: 90);
  const hold = Duration(milliseconds: 140);

  group('pointer', () {
    testWidgets('a tap calls onPressed once', (tester) async {
      var taps = 0;
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () => taps++)));
      await tester.tap(find.text('OK'));
      expect(taps, 1);
    });

    testWidgets('a quick tap stays visibly pressed for the hold time', (
      tester,
    ) async {
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () {})));
      await tester.tap(find.text('OK'));
      await tester.pump(); // the press animation starts on this frame
      await tester.pump(press);
      expect(log.states, contains(WidgetState.pressed));
      expect(log.press!.value, 1);

      await tester.pump(hold - press);
      expect(log.states, isNot(contains(WidgetState.pressed)));
      await tester.pumpAndSettle();
      expect(log.press!.value, 0);
    });

    testWidgets('holding keeps it pressed until release', (tester) async {
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () {})));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('OK')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(log.states, contains(WidgetState.pressed));
      expect(log.press!.value, 1);

      await gesture.up();
      await tester.pump();
      expect(log.states, isNot(contains(WidgetState.pressed)));
      await tester.pumpAndSettle();
      expect(log.press!.value, 0);
    });

    testWidgets('dragging away cancels without calling onPressed', (
      tester,
    ) async {
      var taps = 0;
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () => taps++)));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('OK')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.moveBy(const Offset(0, 300));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(log.states, isNot(contains(WidgetState.pressed)));
    });

    testWidgets('the press moves the surface by its shadow offset', (
      tester,
    ) async {
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () {})));
      final box = tester.renderObject<RenderNeoSurface>(
        find.byType(NeoSurfaceBox),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('OK')),
      );
      await tester.pump();
      await tester.pump(press);
      expect(box.press!.value, 1);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(box.press!.value, 0);
    });

    testWidgets('long press calls onLongPress', (tester) async {
      var longPresses = 0;
      final log = _Log();
      await tester.pumpWidget(
        testApp(_button(log, onLongPress: () => longPresses++)),
      );
      await tester.longPress(find.text('OK'));
      expect(longPresses, 1);
    });
  });

  group('disabled', () {
    testWidgets('ignores input and reports disabled', (tester) async {
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log)));
      expect(log.states, {WidgetState.disabled});

      await tester.tap(find.text('OK'), warnIfMissed: false);
      await tester.pump();
      expect(log.states, {WidgetState.disabled});
    });

    testWidgets('disabling while pressed releases at once', (tester) async {
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () {})));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('OK')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(log.states, contains(WidgetState.pressed));

      await tester.pumpWidget(testApp(_button(log)));
      expect(log.states, {WidgetState.disabled});
      expect(log.press!.value, 0);
      await gesture.up();
    });
  });

  group('keyboard', () {
    setUp(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
    });
    tearDown(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
    });

    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('${key.debugName} activates the focused element', (
        tester,
      ) async {
        var taps = 0;
        final log = _Log();
        final focus = FocusNode();
        addTearDown(focus.dispose);
        await tester.pumpWidget(
          testApp(_button(log, onPressed: () => taps++, focusNode: focus)),
        );
        focus.requestFocus();
        // Focus moves on this frame; the highlight is reported after it.
        await tester.pump();
        await tester.pump();
        expect(log.states, contains(WidgetState.focused));
        expect(
          tester
              .renderObject<RenderNeoSurface>(find.byType(NeoSurfaceBox))
              .focusColor,
          isNotNull,
        );

        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(taps, 1);
        expect(log.states, contains(WidgetState.pressed));
        // pumpAndSettle waits for frames, not for the hold timer.
        await tester.pump(hold);
        await tester.pumpAndSettle();
        expect(log.states, isNot(contains(WidgetState.pressed)));
      });
    }

    testWidgets('a disabled element cannot take focus', (tester) async {
      final log = _Log();
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(testApp(_button(log, focusNode: focus)));
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasFocus, isFalse);
    });
  });

  testWidgets('a mouse over it adds hovered', (tester) async {
    // Hover highlights show in the desktop (traditional) highlight mode.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final log = _Log();
    await tester.pumpWidget(testApp(_button(log, onPressed: () {})));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    // Hover is reported after the frame that moved the pointer.
    await mouse.moveTo(tester.getCenter(find.text('OK')));
    await tester.pump();
    await tester.pump();
    expect(log.states, contains(WidgetState.hovered));

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump();
    expect(log.states, isNot(contains(WidgetState.hovered)));
  });

  testWidgets('selected adds the selected state', (tester) async {
    final log = _Log();
    await tester.pumpWidget(
      testApp(_button(log, onPressed: () {}, selected: true)),
    );
    expect(log.states, {WidgetState.selected});

    await tester.pumpWidget(
      testApp(_button(log, onPressed: () {}, selected: false)),
    );
    expect(log.states, isEmpty);
  });

  group('semantics', () {
    testWidgets('is a labelled, enabled button with tap', (tester) async {
      final handle = tester.ensureSemantics();
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () {})));
      expect(
        tester.getSemantics(find.byType(NeoInteraction)),
        matchesSemantics(
          label: 'OK',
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

    testWidgets('a semantic tap calls onPressed', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () => taps++)));
      tester.semantics.tap(find.semantics.byLabel('OK'));
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('reports disabled, selected and checked', (tester) async {
      final handle = tester.ensureSemantics();
      final log = _Log();
      await tester.pumpWidget(
        testApp(_button(log, selected: true, checked: true)),
      );
      expect(
        tester.getSemantics(find.byType(NeoInteraction)),
        matchesSemantics(
          label: 'OK',
          isButton: true,
          hasEnabledState: true,
          hasSelectedState: true,
          isSelected: true,
          hasCheckedState: true,
          isChecked: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('semanticLabel adds to the child text', (tester) async {
      final handle = tester.ensureSemantics();
      final log = _Log();
      await tester.pumpWidget(
        testApp(_button(log, onPressed: () {}, semanticLabel: 'Save')),
      );
      expect(
        tester.getSemantics(find.byType(NeoInteraction)),
        matchesSemantics(
          label: 'Save\nOK',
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
  });

  group('haptics', () {
    Future<List<Object?>> haptics(WidgetTester tester, Widget widget) async {
      final calls = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            calls.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(testApp(widget));
      await tester.tap(find.text('OK'));
      return calls;
    }

    testWidgets('a tap plays a selection click', (tester) async {
      final calls = await haptics(tester, _button(_Log(), onPressed: () {}));
      expect(calls, ['HapticFeedbackType.selectionClick']);
    });

    testWidgets('enableFeedback: false is silent', (tester) async {
      final calls = await haptics(
        tester,
        _button(_Log(), onPressed: () {}, enableFeedback: false),
      );
      expect(calls, isEmpty);
    });
  });

  testWidgets('with reduced motion the press jumps', (tester) async {
    final log = _Log();
    await tester.pumpWidget(
      testApp(_button(log, onPressed: () {}), disableAnimations: true),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('OK')),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(log.press!.value, 1);
    await gesture.up();
    await tester.pump();
    expect(log.press!.value, 0);
  });

  testWidgets('the builder runs on state changes, not per frame', (
    tester,
  ) async {
    final log = _Log();
    await tester.pumpWidget(testApp(_button(log, onPressed: () {})));
    expect(log.builds, 1);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('OK')),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    // Pressed on, pressed off.
    expect(log.builds, 3);
  });

  testWidgets('an external controller sees and drives the states', (
    tester,
  ) async {
    final controller = WidgetStatesController();
    addTearDown(controller.dispose);
    final log = _Log();
    await tester.pumpWidget(
      testApp(_button(log, onPressed: () {}, controller: controller)),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('OK')),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(controller.value, contains(WidgetState.pressed));
    await gesture.up();
    await tester.pumpAndSettle();

    controller.update(WidgetState.error, true);
    await tester.pump();
    expect(log.states, contains(WidgetState.error));
  });

  testWidgets('switching controllers keeps working', (tester) async {
    final first = WidgetStatesController();
    final second = WidgetStatesController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final log = _Log();
    await tester.pumpWidget(
      testApp(_button(log, onPressed: () {}, controller: first)),
    );
    await tester.pumpWidget(
      testApp(_button(log, onPressed: () {}, controller: second)),
    );
    await tester.pumpWidget(testApp(_button(log, onPressed: () {})));

    second.update(WidgetState.error, true);
    await tester.pump();
    expect(log.states, isNot(contains(WidgetState.error)));
  });
}
