import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

final NeoThemeData _light = NeoThemeData.light();
final NeoColors _c = _light.colors;

/// A slider that keeps its value, 300 wide, logging every callback.
class _Host extends StatefulWidget {
  const _Host({
    this.initial = 0.5,
    this.divisions,
    this.enabled = true,
    this.log,
    this.focusNode,
    this.style,
    this.label = false,
  });

  final double initial;
  final bool label;
  final int? divisions;
  final bool enabled;
  final List<String>? log;
  final FocusNode? focusNode;
  final NeoSliderStyle? style;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late double value = widget.initial;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 300,
    child: NeoSlider(
      value: value,
      divisions: widget.divisions,
      label: widget.label ? '${(value * 100).round()}' : null,
      semanticLabel: 'Volume',
      focusNode: widget.focusNode,
      style: widget.style,
      onChangeStart: (v) => widget.log?.add('start $v'),
      onChangeEnd: (v) => widget.log?.add('end $v'),
      onChanged: widget.enabled
          ? (v) {
              widget.log?.add('change $v');
              setState(() => value = v);
            }
          : null,
    ),
  );
}

Finder get _slider => find.byType(NeoSlider);

double _value(WidgetTester tester) => tester.widget<NeoSlider>(_slider).value;

RenderNeoSurface _thumb(WidgetTester tester) => tester.renderObject(
  find.descendant(of: _slider, matching: find.byType(NeoSurfaceBox)),
);

/// The point on the track at [t] of its length, from the left.
Offset _at(WidgetTester tester, double t) {
  final box = tester.getRect(_slider);
  // The thumb is 32 wide with a 4 px shadow: its middle travels from 16
  // to the width less 20.
  final travel = box.width - 32 - 4;
  return Offset(box.left + 16 + t * travel, box.center.dy);
}

void main() {
  testWidgets('takes the given width and the tap target height', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const _Host()));
    expect(tester.getSize(_slider), const Size(300, 44));
  });

  testWidgets('is 200 wide where the width is unbounded', (tester) async {
    await tester.pumpWidget(
      testApp(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [NeoSlider(value: 0, onChanged: (_) {})],
        ),
      ),
    );
    expect(tester.getSize(_slider).width, 200);
  });

  testWidgets('a tap on the track moves the thumb there', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(testApp(_Host(initial: 0, log: log)));
    await tester.tapAt(_at(tester, 0.75));
    await tester.pump(_light.motion.pressHold);
    expect(_value(tester), closeTo(0.75, 0.01));
    expect(log.first, 'start 0.0');
    expect(log.last, startsWith('end 0.7'));
  });

  testWidgets('the thumb follows a drag and presses while held', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(testApp(_Host(log: log)));
    final finger = await tester.startGesture(_at(tester, 0.5));
    await tester.pump();
    await finger.moveTo(_at(tester, 0.2));
    await tester.pump();
    expect(_value(tester), closeTo(0.2, 0.01));
    expect(_thumb(tester).pressed, isTrue);
    // Past the end it stays at the end.
    await finger.moveTo(_at(tester, 1.5));
    await tester.pump();
    expect(_value(tester), 1);
    await finger.up();
    await tester.pump(_light.motion.pressHold);
    expect(_thumb(tester).pressed, isFalse);
    // One change: started once, ended once.
    expect(log.where((e) => e.startsWith('start')), ['start 0.5']);
    expect(log.where((e) => e.startsWith('end')), ['end 1.0']);
  });

  testWidgets('with divisions the value snaps to the steps', (tester) async {
    await tester.pumpWidget(testApp(const _Host(initial: 0, divisions: 4)));
    await tester.tapAt(_at(tester, 0.6));
    await tester.pump(_light.motion.pressHold);
    expect(_value(tester), 0.5);
    await tester.tapAt(_at(tester, 0.9));
    await tester.pump(_light.motion.pressHold);
    expect(_value(tester), 1);
  });

  testWidgets('the label shows above the thumb while it is held', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const _Host(label: true)));
    expect(find.text('50'), findsNothing);
    final finger = await tester.startGesture(_at(tester, 0.5));
    // A press shows once it is a tap: after the press timeout.
    await tester.pump(kPressTimeout);
    expect(find.text('50'), findsOneWidget);
    await finger.moveTo(_at(tester, 0.8));
    await tester.pump();
    expect(find.text('80'), findsOneWidget);
    // Above the thumb, its middle over the thumb's.
    final thumb = tester.getRect(find.byType(NeoSurfaceBox).first);
    final label = tester.getRect(find.text('80'));
    expect(label.bottom, lessThan(thumb.top));
    expect(label.center.dx, closeTo(_at(tester, 0.8).dx, 1));
    await finger.up();
    await tester.pump(_light.motion.pressHold);
    expect(find.text('80'), findsNothing);
  });

  testWidgets('without a label nothing shows above the thumb', (tester) async {
    await tester.pumpWidget(testApp(const _Host()));
    final finger = await tester.startGesture(_at(tester, 0.5));
    await tester.pump(kPressTimeout);
    expect(_thumb(tester).pressed, isTrue);
    expect(find.byType(Text), findsNothing);
    await finger.up();
  });

  testWidgets('the track marks each step, unless they would crowd', (
    tester,
  ) async {
    Finder track() => find.descendant(
      of: _slider,
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter != null,
      ),
    );
    await tester.pumpWidget(testApp(const _Host(divisions: 4)));
    // The fill to the thumb, then a mark between each two steps.
    expect(track(), paintsExactlyCountTimes(#drawRect, 1 + 3));

    await tester.pumpWidget(testApp(const _Host(divisions: 100)));
    expect(track(), paintsExactlyCountTimes(#drawRect, 1));

    await tester.pumpWidget(testApp(const _Host()));
    expect(track(), paintsExactlyCountTimes(#drawRect, 1));
  });

  testWidgets('the ends are named under the track; a tap there does '
      'nothing', (tester) async {
    final values = <double>[];
    await tester.pumpWidget(
      testApp(
        SizedBox(
          width: 300,
          child: NeoSlider(
            value: 0.5,
            minLabel: '0',
            maxLabel: '100',
            onChanged: values.add,
          ),
        ),
      ),
    );
    final slider = tester.getRect(_slider);
    final min = tester.getRect(find.text('0'));
    final max = tester.getRect(find.text('100'));
    // Under the ends of the track, which run between the thumb's middles
    // at either end (16 in, and 16 and the 4 px shadow).
    expect(min.left, slider.left + 16);
    expect(max.right, slider.right - 20);
    expect(min.top, greaterThanOrEqualTo(slider.top + 44));
    await tester.tap(find.text('100'));
    await tester.pump(_light.motion.pressHold);
    expect(values, isEmpty);
  });

  testWidgets('right to left the start is named on the right', (tester) async {
    await tester.pumpWidget(
      testApp(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            width: 300,
            child: NeoSlider(
              value: 0.5,
              minLabel: 'Low',
              maxLabel: 'High',
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getCenter(find.text('Low')).dx,
      greaterThan(tester.getCenter(find.text('High')).dx),
    );
  });

  testWidgets('a vertical drag scrolls the page, not the slider', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(
      testApp(
        SizedBox(
          height: 300,
          child: ListView(
            children: [
              const SizedBox(height: 100),
              Center(child: _Host(log: log)),
              const SizedBox(height: 400),
            ],
          ),
        ),
      ),
    );
    await tester.dragFrom(_at(tester, 0.9), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(log, isEmpty);
    expect(_value(tester), 0.5);
  });

  testWidgets('the keys move it by a step, Home and End to the ends', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(testApp(_Host(focusNode: focus)));
    focus.requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(_value(tester), closeTo(0.55, 1e-9));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_value(tester), closeTo(0.5, 1e-9));
    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await tester.pump();
    expect(_value(tester), closeTo(0.6, 1e-9));
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(_value(tester), 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(_value(tester), 0);
  });

  testWidgets('a key step is one division', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      testApp(_Host(initial: 0, divisions: 4, focusNode: focus)),
    );
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(_value(tester), 0.25);
  });

  testWidgets('keyboard focus shows the ring on the thumb', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(testApp(_Host(focusNode: focus)));
    expect(_thumb(tester).focusColor, isNull);
    // A key press puts the app in keyboard mode, where focus shows.
    await tester.sendKeyEvent(LogicalKeyboardKey.shift);
    focus.requestFocus();
    // Focus moves on this frame; the highlight is reported after it.
    await tester.pump();
    await tester.pump();
    expect(_thumb(tester).focusColor, _c.focus);
  });

  testWidgets('right to left it fills from the right', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      testApp(
        Directionality(
          textDirection: TextDirection.rtl,
          child: _Host(initial: 0, focusNode: focus),
        ),
      ),
    );
    await tester.tapAt(_at(tester, 0.25));
    await tester.pump(_light.motion.pressHold);
    expect(_value(tester), closeTo(0.75, 0.01));
    // The right arrow goes toward the start, which is on the right.
    focus.requestFocus();
    await tester.pump();
    final before = _value(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(_value(tester), closeTo(before - 0.05, 1e-9));
  });

  testWidgets('disabled: input does nothing, the colors are muted', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(testApp(_Host(enabled: false, log: log)));
    await tester.tapAt(_at(tester, 0.9));
    await tester.pump();
    expect(log, isEmpty);
    expect(_value(tester), 0.5);
    expect(_thumb(tester).color, _c.disabled);
    expect(_thumb(tester).borderColor, _c.onDisabled);
  });

  testWidgets('screen readers read and step it', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(testApp(const _Host()));
    expect(
      tester.getSemantics(_slider),
      matchesSemantics(
        label: 'Volume',
        value: '50%',
        increasedValue: '55%',
        decreasedValue: '45%',
        isSlider: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        hasIncreaseAction: true,
        hasDecreaseAction: true,
        hasFocusAction: true,
      ),
    );
    tester.semantics.performAction(
      find.semantics.byLabel('Volume'),
      SemanticsAction.increase,
    );
    await tester.pump();
    expect(_value(tester), closeTo(0.55, 1e-9));
    handle.dispose();
  });

  testWidgets('the style sets the thumb and the colors', (tester) async {
    await tester.pumpWidget(
      testApp(
        const _Host(
          style: NeoSliderStyle(
            thumbColor: WidgetStatePropertyAll(Color(0xFF00FF00)),
            thumbSize: 40,
          ),
        ),
      ),
    );
    expect(_thumb(tester).color, const Color(0xFF00FF00));
    // 40 and a 4 px shadow.
    expect(tester.getSize(find.byType(NeoSurfaceBox)), const Size(44, 44));
    expect(tester.getSize(_slider).height, 44);
  });
}
