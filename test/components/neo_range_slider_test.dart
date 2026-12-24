import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

/// A range slider that keeps its values, 300 wide, logging callbacks.
class _Host extends StatefulWidget {
  const _Host({
    this.initial = const NeoRangeValues(0.2, 0.8),
    this.divisions,
    this.enabled = true,
    this.labels = false,
    this.log,
    this.rtl = false,
  });

  final NeoRangeValues initial;
  final int? divisions;
  final bool enabled;
  final bool labels;
  final List<String>? log;
  final bool rtl;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late NeoRangeValues values = widget.initial;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.rtl ? TextDirection.rtl : TextDirection.ltr,
    child: Center(
      child: SizedBox(
        width: 300,
        child: NeoRangeSlider(
          values: values,
          divisions: widget.divisions,
          startLabel: widget.labels ? 'from' : null,
          endLabel: widget.labels ? 'to' : null,
          startSemanticLabel: 'Lowest',
          endSemanticLabel: 'Highest',
          onChangeStart: (v) => widget.log?.add('start $v'),
          onChangeEnd: (v) => widget.log?.add('end $v'),
          onChanged: widget.enabled
              ? (v) {
                  widget.log?.add('change $v');
                  setState(() => values = v);
                }
              : null,
        ),
      ),
    ),
  );
}

NeoRangeValues _values(WidgetTester tester) =>
    tester.widget<NeoRangeSlider>(find.byType(NeoRangeSlider)).values;

// The point at the share [t] of the track: the thumbs are 32 wide with a
// 4 px shadow, so the track runs from 16 to 300 - 20.
Offset _at(WidgetTester tester, double t) {
  final box = tester.getRect(find.byType(NeoRangeSlider));
  return Offset(box.left + 16 + t * (box.width - 36), box.center.dy);
}

List<NeoSurface> _thumbs(WidgetTester tester) => tester
    .widgetList<NeoSurface>(
      find.descendant(
        of: find.byType(NeoRangeSlider),
        matching: find.byType(NeoSurface),
      ),
    )
    .toList();

void main() {
  test('values are equal by value', () {
    expect(const NeoRangeValues(1, 2), const NeoRangeValues(1, 2));
    expect(
      const NeoRangeValues(1, 2).hashCode,
      const NeoRangeValues(1, 2).hashCode,
    );
    expect(const NeoRangeValues(1, 2).toString(), 'NeoRangeValues(1.0, 2.0)');
    expect(() => NeoRangeValues(2, 1), throwsAssertionError);
  });

  testWidgets('a tap moves the nearer thumb there', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(navigatorApp(_Host(divisions: 10, log: log)));
    await tester.tapAt(_at(tester, 0.3));
    await tester.pump();
    expect(_values(tester), const NeoRangeValues(0.3, 0.8));
    await tester.tapAt(_at(tester, 0.6));
    await tester.pump();
    expect(_values(tester), const NeoRangeValues(0.3, 0.6));
    expect(log.first, 'start NeoRangeValues(0.2, 0.8)');
    expect(log.last, 'end NeoRangeValues(0.3, 0.6)');
  });

  testWidgets('a drag moves a thumb, held back by the other', (tester) async {
    await tester.pumpWidget(navigatorApp(const _Host(divisions: 10)));
    final drag = await tester.startGesture(_at(tester, 0.2));
    await drag.moveTo(_at(tester, 0.5));
    await tester.pump();
    expect(_values(tester), const NeoRangeValues(0.5, 0.8));
    // Past the end thumb: they meet there.
    await drag.moveTo(_at(tester, 1));
    await tester.pump();
    expect(_values(tester), const NeoRangeValues(0.8, 0.8));
    await drag.up();
    await tester.pumpAndSettle();
    // Met: a drag up moves the end one, down the start one.
    final up = await tester.startGesture(_at(tester, 0.9));
    // A press shows once it is not a drag.
    await tester.pump(const Duration(milliseconds: 150));
    expect(_values(tester), const NeoRangeValues(0.8, 0.9));
    await up.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the held thumb presses and shows its label', (tester) async {
    await tester.pumpWidget(navigatorApp(const _Host(labels: true)));
    expect(find.text('to'), findsNothing);
    final finger = await tester.startGesture(_at(tester, 0.8));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('to'), findsOneWidget);
    expect(find.text('from'), findsNothing);
    expect(_thumbs(tester).where((t) => t.pressed), hasLength(1));
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text('to'), findsNothing);
  });

  testWidgets('each thumb takes the focus; keys move it, not past the '
      'other', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(navigatorApp(_Host(divisions: 10, log: log)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(_values(tester), const NeoRangeValues(0.3, 0.8));
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(_values(tester), const NeoRangeValues(0.8, 0.8));
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(_values(tester), const NeoRangeValues(0, 0.8));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pump();
    expect(_values(tester).start, 0);
    expect(_values(tester).end, moreOrLessEquals(0.7));
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(_values(tester), const NeoRangeValues(0, 1));
    expect(log.where((l) => l.startsWith('end')), hasLength(5));
  });

  testWidgets('the focused thumb shows its ring', (tester) async {
    await tester.pumpWidget(navigatorApp(const _Host()));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_thumbs(tester).where((t) => t.focused), hasLength(1));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_thumbs(tester).where((t) => t.focused), hasLength(1));
  });

  testWidgets('right to left: the start is on the right', (tester) async {
    await tester.pumpWidget(
      navigatorApp(const _Host(divisions: 10, rtl: true)),
    );
    // The share 0.3 from the left is 0.7 from the right.
    await tester.tapAt(_at(tester, 0.3));
    await tester.pump();
    expect(_values(tester), const NeoRangeValues(0.2, 0.7));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(_values(tester).start, moreOrLessEquals(0.3));
  });

  testWidgets('disabled: no change, no focus', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(
      navigatorApp(
        _Host(
          initial: const NeoRangeValues(0.4, 0.6),
          enabled: false,
          log: log,
        ),
      ),
    );
    await tester.tapAt(_at(tester, 0.5));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(log, isEmpty);
    expect(_thumbs(tester).where((t) => t.focused), isEmpty);
  });

  testWidgets('read as two sliders, each by its label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(navigatorApp(const _Host(divisions: 10)));
    final low = tester.getSemantics(find.bySemanticsLabel('Lowest'));
    expect(low.value, '20%');
    expect(low.increasedValue, '30%');
    expect(low.decreasedValue, '10%');
    final high = tester.getSemantics(find.bySemanticsLabel('Highest'));
    expect(high.value, '80%');
    tester.semantics.increase(find.semantics.byLabel('Highest'));
    await tester.pump();
    expect(_values(tester).end, moreOrLessEquals(0.9));
    tester.semantics.decrease(find.semantics.byLabel('Lowest'));
    await tester.pump();
    expect(_values(tester).start, moreOrLessEquals(0.1));
    handle.dispose();
  });

  testWidgets('a mouse over it shows the click cursor', (tester) async {
    await tester.pumpWidget(navigatorApp(const _Host()));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: _at(tester, 0.5));
    addTearDown(mouse.removePointer);
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.click,
    );
  });
}
