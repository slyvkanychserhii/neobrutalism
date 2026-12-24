import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism/src/overlays/time_picker/neo_time_picker.dart'
    show neoTimeUnitsInARow;

import '../helpers/navigator_app.dart';

const NeoTimeUnit _h = NeoTimeUnit.hours;
const NeoTimeUnit _m = NeoTimeUnit.minutes;
const NeoTimeUnit _s = NeoTimeUnit.seconds;

Finder _wheel(int i) => find.byType(ListWheelScrollView).at(i);

class _TimeHost extends StatefulWidget {
  const _TimeHost({
    super.key,
    this.initial = const NeoTimeOfDay(hour: 7, minute: 30),
    this.units = const {_h, _m},
    this.minuteStep = 1,
    this.log,
  });

  final NeoTimeOfDay? initial;
  final Set<NeoTimeUnit> units;
  final int minuteStep;
  final List<NeoTimeOfDay>? log;

  @override
  State<_TimeHost> createState() => _TimeHostState();
}

class _TimeHostState extends State<_TimeHost> {
  late NeoTimeOfDay? _value = widget.initial;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Align(
      alignment: Alignment.topCenter,
      child: NeoTimeField(
        label: 'Wake up',
        hint: 'Pick a time',
        value: _value,
        units: widget.units,
        minuteStep: widget.minuteStep,
        onChanged: (v) {
          widget.log?.add(v);
          setState(() => _value = v);
        },
      ),
    ),
  );
}

class _DurationHost extends StatefulWidget {
  const _DurationHost({
    this.units = const {_h, _m, _s},
    this.max = neoDefaultMaxDuration,
    this.log,
  });

  final Set<NeoTimeUnit> units;
  final Duration max;
  final List<Duration>? log;

  @override
  State<_DurationHost> createState() => _DurationHostState();
}

class _DurationHostState extends State<_DurationHost> {
  Duration _value = const Duration(minutes: 25);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Align(
      alignment: Alignment.topCenter,
      child: NeoDurationField(
        label: 'Timer',
        value: _value,
        units: widget.units,
        max: widget.max,
        onChanged: (v) {
          widget.log?.add(v);
          setState(() => _value = v);
        },
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byType(NeoPickerField));
  await tester.pumpAndSettle();
}

Future<void> _done(WidgetTester tester) async {
  await tester.tap(find.text('DONE'));
  await tester.pumpAndSettle();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  group('NeoTimeOfDay', () {
    test('formats on the 24-hour clock', () {
      const t = NeoTimeOfDay(hour: 7, minute: 5, second: 9);
      expect(t.format(), '07:05');
      expect(t.format(seconds: true), '07:05:09');
      expect(t.toString(), 'NeoTimeOfDay(07:05:09)');
    });

    test('from and to a duration, wrapped to a day', () {
      expect(
        NeoTimeOfDay.fromDuration(const Duration(hours: 25, minutes: 2)),
        const NeoTimeOfDay(hour: 1, minute: 2),
      );
      expect(
        const NeoTimeOfDay(hour: 1, minute: 2, second: 3).toDuration(),
        const Duration(hours: 1, minutes: 2, seconds: 3),
      );
      expect(
        NeoTimeOfDay.fromDateTime(DateTime(2026, 1, 1, 13, 14, 15)),
        const NeoTimeOfDay(hour: 13, minute: 14, second: 15),
      );
    });

    test('compares, equals and replaces', () {
      const a = NeoTimeOfDay(hour: 7);
      const b = NeoTimeOfDay(hour: 7, minute: 1);
      expect(a.compareTo(b), lessThan(0));
      expect(a.replacing(minute: 1), b);
      expect(a.replacing(minute: 1).hashCode, b.hashCode);
      expect(a, isNot(b));
    });

    test('refuses values out of range', () {
      expect(() => NeoTimeOfDay(hour: 24), throwsAssertionError);
      expect(() => NeoTimeOfDay(hour: 0, minute: 60), throwsAssertionError);
    });
  });

  test('a duration is told in units, the first holding the whole', () {
    const d = Duration(hours: 1, minutes: 30, seconds: 5);
    expect(neoFormatDuration(d, {_h, _m, _s}), '1 h 30 min 5 s');
    expect(neoFormatDuration(d, {_m, _s}), '90 min 5 s');
    expect(neoFormatDuration(d, {_h, _m}), '1 h 30 min');
    expect(neoFormatDuration(d, {_s}), '5405 s');
    // The units at zero are left out; none, the last one.
    expect(neoFormatDuration(const Duration(hours: 2), {_h, _m, _s}), '2 h');
    expect(neoFormatDuration(Duration.zero, {_h, _m}), '0 min');
    expect(neoTimeUnitsInARow({_h, _s}), isFalse);
    expect(neoTimeUnitsInARow({}), isFalse);
    expect(neoTimeUnitsInARow({_s, _m}), isTrue);
  });

  testWidgets('the time field shows the time, or the hint', (tester) async {
    await tester.pumpWidget(navigatorApp(const _TimeHost()));
    expect(find.text('07:30'), findsOneWidget);
    expect(find.text('Wake up'), findsOneWidget);
    expect(find.byIcon(NeoIcons.schedule), findsOneWidget);

    await tester.pumpWidget(
      navigatorApp(const _TimeHost(key: ValueKey(0), initial: null)),
    );
    expect(find.text('Pick a time'), findsOneWidget);
  });

  testWidgets('opens a sheet with a wheel per unit, at the value', (
    tester,
  ) async {
    await tester.pumpWidget(navigatorApp(const _TimeHost()));
    await _open(tester);
    expect(find.text('WAKE UP'), findsOneWidget);
    expect(find.text('HOURS'), findsOneWidget);
    expect(find.text('MINUTES'), findsOneWidget);
    expect(find.text('SECONDS'), findsNothing);
    expect(find.byType(ListWheelScrollView), findsNWidgets(2));
    final hours = tester.widget<ListWheelScrollView>(_wheel(0));
    expect(
      (hours.controller! as FixedExtentScrollController).selectedItem % 24,
      7,
    );
  });

  testWidgets('dragging a wheel and Done picks the time', (tester) async {
    final log = <NeoTimeOfDay>[];
    await tester.pumpWidget(navigatorApp(_TimeHost(log: log)));
    await _open(tester);
    await tester.drag(_wheel(0), const Offset(0, -52 * 2));
    await tester.pumpAndSettle();
    await _done(tester);
    expect(log, [const NeoTimeOfDay(hour: 9, minute: 30)]);
    expect(find.text('09:30'), findsOneWidget);
  });

  testWidgets('a tap on a number above or below turns the wheel to it', (
    tester,
  ) async {
    final log = <NeoTimeOfDay>[];
    await tester.pumpWidget(navigatorApp(_TimeHost(log: log)));
    await _open(tester);
    final minutes = tester.getRect(_wheel(1));
    await tester.tapAt(minutes.bottomCenter - const Offset(0, 20));
    await tester.pumpAndSettle();
    await tester.tapAt(minutes.bottomCenter - const Offset(0, 20));
    await tester.pumpAndSettle();
    await tester.tapAt(minutes.topCenter + const Offset(0, 20));
    await tester.pumpAndSettle();
    await _done(tester);
    expect(log, [const NeoTimeOfDay(hour: 7, minute: 31)]);
  });

  testWidgets('the keyboard: arrows turn the focused wheel, round the clock', (
    tester,
  ) async {
    final log = <NeoTimeOfDay>[];
    await tester.pumpWidget(
      navigatorApp(_TimeHost(initial: const NeoTimeOfDay(hour: 23), log: log)),
    );
    await _open(tester);
    // The first wheel has the focus.
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    await _done(tester);
    expect(log, [const NeoTimeOfDay(hour: 0, minute: 58)]);
  });

  testWidgets('the focused wheel shows a ring in keyboard mode', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpWidget(navigatorApp(const _TimeHost()));
    await _open(tester);
    final c = NeoThemeData.light().colors;
    bool ring(int i) => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.ancestor(of: _wheel(i), matching: find.byType(Stack)),
            matching: find.byType(DecoratedBox),
          ),
        )
        .any(
          (b) =>
              b.decoration is BoxDecoration &&
              ((b.decoration as BoxDecoration).border as Border?)?.top.color ==
                  c.focus,
        );
    expect(ring(0), isTrue);
    expect(ring(1), isFalse);
  });

  testWidgets('closing the sheet picks nothing', (tester) async {
    final log = <NeoTimeOfDay>[];
    await tester.pumpWidget(navigatorApp(_TimeHost(log: log)));
    await _open(tester);
    await tester.drag(_wheel(0), const Offset(0, -52));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(ListWheelScrollView), findsNothing);
    expect(log, isEmpty);
    expect(find.text('07:30'), findsOneWidget);
  });

  testWidgets('minutes in steps; a value between steps goes down to one', (
    tester,
  ) async {
    final log = <NeoTimeOfDay>[];
    await tester.pumpWidget(
      navigatorApp(
        _TimeHost(
          initial: const NeoTimeOfDay(hour: 7, minute: 33),
          minuteStep: 5,
          log: log,
        ),
      ),
    );
    await _open(tester);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('35'), findsOneWidget);
    expect(find.text('33'), findsNothing);
    await tester.drag(_wheel(1), const Offset(0, -52));
    await tester.pumpAndSettle();
    await _done(tester);
    expect(log, [const NeoTimeOfDay(hour: 7, minute: 35)]);
  });

  testWidgets('with seconds: three wheels, the seconds shown', (tester) async {
    final log = <NeoTimeOfDay>[];
    await tester.pumpWidget(
      navigatorApp(
        _TimeHost(
          initial: const NeoTimeOfDay(hour: 7, minute: 30, second: 15),
          units: const {_h, _m, _s},
          log: log,
        ),
      ),
    );
    expect(find.text('07:30:15'), findsOneWidget);
    await _open(tester);
    expect(find.byType(ListWheelScrollView), findsNWidgets(3));
    await tester.drag(_wheel(2), const Offset(0, -52));
    await tester.pumpAndSettle();
    await _done(tester);
    expect(log, [const NeoTimeOfDay(hour: 7, minute: 30, second: 16)]);
  });

  testWidgets('a duration field: the first unit holds the whole, and does '
      'not go round', (tester) async {
    final log = <Duration>[];
    await tester.pumpWidget(
      navigatorApp(_DurationHost(units: const {_m, _s}, log: log)),
    );
    expect(find.text('25 min'), findsOneWidget);
    expect(find.byIcon(NeoIcons.timer), findsOneWidget);
    await _open(tester);
    expect(find.text('MINUTES'), findsOneWidget);
    expect(find.text('SECONDS'), findsOneWidget);
    // Seconds go round: up from 00 is 59.
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    await _done(tester);
    expect(log, [const Duration(minutes: 25, seconds: 59)]);

    await _open(tester);
    await tester.drag(_wheel(0), const Offset(0, 52 * 40));
    await tester.pumpAndSettle();
    await _done(tester);
    expect(log.last, const Duration(seconds: 59));
  });

  testWidgets('a duration past the longest is turned back to it', (
    tester,
  ) async {
    final log = <Duration>[];
    await tester.pumpWidget(
      navigatorApp(
        _DurationHost(
          units: const {_h, _m},
          max: const Duration(hours: 1, minutes: 30),
          log: log,
        ),
      ),
    );
    await _open(tester);
    // Two hours are offered: 0 and 1.
    await tester.drag(_wheel(0), const Offset(0, -52 * 5));
    await tester.pumpAndSettle();
    await _done(tester);
    expect(log, [const Duration(hours: 1, minutes: 25)]);

    await _open(tester);
    await tester.drag(_wheel(1), const Offset(0, -52 * 10));
    await tester.pumpAndSettle();
    await _done(tester);
    expect(log.last, const Duration(hours: 1, minutes: 30));
  });

  testWidgets('a disabled field does not open', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        const Center(
          child: NeoTimeField(
            label: 'Wake up',
            value: NeoTimeOfDay(hour: 7),
            onChanged: null,
          ),
        ),
      ),
    );
    await _open(tester);
    expect(find.byType(ListWheelScrollView), findsNothing);
  });

  testWidgets('read as a button with the time; a wheel as an adjustable', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(navigatorApp(const _TimeHost()));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Wake up')),
      matchesSemantics(
        label: 'Wake up',
        value: '07:30',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await _open(tester);
    final hours = find.bySemanticsLabel('Hours');
    expect(hours, findsOneWidget);
    final node = tester.getSemantics(hours);
    expect(node.value, '07');
    expect(node.increasedValue, '08');
    expect(node.decreasedValue, '06');
    tester.semantics.increase(find.semantics.byLabel('Hours'));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(hours).value, '08');
    handle.dispose();
  });

  testWidgets('a time picker needs the hours; units in a row', (tester) async {
    await tester.pumpWidget(navigatorApp(const SizedBox(key: ValueKey(1))));
    final context = tester.element(find.byKey(const ValueKey(1)));
    expect(
      () => showNeoTimePicker(
        context: context,
        initialTime: const NeoTimeOfDay(hour: 0),
        units: const {_m, _s},
      ),
      throwsAssertionError,
    );
    expect(
      () => showNeoDurationPicker(
        context: context,
        initialDuration: Duration.zero,
        units: const {_h, _s},
      ),
      throwsAssertionError,
    );
  });
}
