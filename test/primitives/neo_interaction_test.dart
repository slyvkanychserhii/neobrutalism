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
}

/// Whether the surface is painted pressed into its shadow.
bool _down(WidgetTester tester) =>
    tester.renderObject<RenderNeoSurface>(find.byType(NeoSurfaceBox)).pressed;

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
    builder: (context, states) {
      log
        ..builds += 1
        ..states = {...states};
      return NeoSurface(
        pressed: states.contains(WidgetState.pressed),
        focused: states.contains(WidgetState.focused),
        child: const SizedBox(width: 100, height: 40, child: Text('OK')),
      );
    },
  );
}

void main() {
  // How long a press no frame has shown yet stays down.
  const hold = Duration(milliseconds: 80);

  group('pointer', () {
    testWidgets('a tap calls onPressed once', (tester) async {
      var taps = 0;
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () => taps++)));
      await tester.tap(find.text('OK'));
      expect(taps, 1);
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

    testWidgets('long press calls onLongPress', (tester) async {
      var longPresses = 0;
      final log = _Log();
      await tester.pumpWidget(
        testApp(_button(log, onLongPress: () => longPresses++)),
      );
      await tester.longPress(find.text('OK'));
      expect(longPresses, 1);
    });

    testWidgets('goes down at the touch, with no animation', (tester) async {
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () {})));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('OK')),
      );
      await tester.pump();
      expect(log.states, contains(WidgetState.pressed));
      expect(_down(tester), isTrue);
      expect(tester.hasRunningAnimations, isFalse);
      await gesture.up();
    });

    testWidgets('rises the moment the finger lifts', (tester) async {
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () {})));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('OK')),
      );
      await tester.pump(const Duration(milliseconds: 16));
      expect(_down(tester), isTrue);
      await gesture.up();
      await tester.pump();
      expect(log.states, isNot(contains(WidgetState.pressed)));
      expect(_down(tester), isFalse);
    });

    testWidgets('down and up together are still seen', (tester) async {
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () {})));
      // As in a scroll view: no frame between down and up.
      await tester.tap(find.text('OK'));
      await tester.pump();
      expect(log.states, contains(WidgetState.pressed));
      expect(_down(tester), isTrue);
      await tester.pump(hold);
      expect(log.states, isNot(contains(WidgetState.pressed)));
    });

    testWidgets('rapid taps follow the finger and never stick', (tester) async {
      var taps = 0;
      final log = _Log();
      await tester.pumpWidget(testApp(_button(log, onPressed: () => taps++)));
      final center = tester.getCenter(find.text('OK'));
      for (var i = 0; i < 8; i++) {
        final gesture = await tester.startGesture(center);
        await tester.pump(const Duration(milliseconds: 20));
        expect(_down(tester), isTrue, reason: 'tap $i is down');
        await gesture.up();
        await tester.pump();
        expect(_down(tester), isFalse, reason: 'tap $i is up at once');
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(taps, 8);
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
      expect(_down(tester), isFalse);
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
        // Shown for the minimum time, then up.
        await tester.pump(hold);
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

    testWidgets('excludeSemantics hides the content but stays focusable', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(
          NeoInteraction(
            onPressed: () {},
            semanticLabel: 'Close',
            excludeSemantics: true,
            builder: (context, states) => const Text('×'),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(NeoInteraction)),
        matchesSemantics(
          label: 'Close',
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
