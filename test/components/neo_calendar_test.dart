import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

final DateTime _today = DateTime(2026, 3, 10);

class _Host extends StatefulWidget {
  const _Host({
    this.initial,
    this.first,
    this.last,
    this.labels = const NeoCalendarLabels(),
    this.enabled = true,
    this.log,
  });

  final DateTime? initial;
  final DateTime? first;
  final DateTime? last;
  final NeoCalendarLabels labels;
  final bool enabled;
  final List<DateTime>? log;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late DateTime? _value = widget.initial;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      NeoCalendar(
        today: _today,
        value: _value,
        firstDate: widget.first,
        lastDate: widget.last,
        labels: widget.labels,
        onChanged: widget.enabled
            ? (d) {
                widget.log?.add(d);
                setState(() => _value = d);
              }
            : null,
      ),
      NeoButton(
        label: 'Jump',
        onPressed: () => setState(() => _value = DateTime(2027, 1, 15)),
      ),
    ],
  );
}

Finder _day(int d) =>
    find.descendant(of: find.byType(NeoCalendar), matching: find.text('$d'));

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('shows the month of the value under the weekdays', (
    tester,
  ) async {
    await tester.pumpWidget(
      navigatorApp(_Host(initial: DateTime(2026, 3, 18))),
    );
    expect(find.text('MARCH 2026'), findsOneWidget);
    expect(find.text('MO'), findsOneWidget);
    expect(find.text('SU'), findsOneWidget);
    expect(_day(31), findsOneWidget);
    expect(_day(32), findsNothing);
    // March 1, 2026 is a Sunday: the last of the first row.
    expect(
      tester.getCenter(_day(1)).dx,
      moreOrLessEquals(tester.getCenter(find.text('SU')).dx, epsilon: 0.5),
    );
    expect(
      tester.getCenter(_day(2)).dx,
      moreOrLessEquals(tester.getCenter(find.text('MO')).dx, epsilon: 0.5),
    );
  });

  testWidgets('weeks from Sunday, with other names', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        _Host(
          initial: DateTime(2026, 3, 18),
          labels: const NeoCalendarLabels(
            firstDayOfWeek: DateTime.sunday,
            monthNames: [
              'Січень',
              'Лютий',
              'Березень',
              'Квітень',
              'Травень',
              'Червень',
              'Липень',
              'Серпень',
              'Вересень',
              'Жовтень',
              'Листопад',
              'Грудень',
            ],
          ),
        ),
      ),
    );
    expect(find.text('БЕРЕЗЕНЬ 2026'), findsOneWidget);
    const all = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
    final names = [...all]
      ..sort(
        (a, b) => tester
            .getCenter(find.text(a))
            .dx
            .compareTo(tester.getCenter(find.text(b)).dx),
      );
    expect(names, ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA']);
    expect(
      tester.getCenter(_day(1)).dx,
      moreOrLessEquals(tester.getCenter(find.text('SU')).dx, epsilon: 0.5),
    );
  });

  testWidgets('a tap chooses a day, at midnight; it shows chosen', (
    tester,
  ) async {
    final log = <DateTime>[];
    await tester.pumpWidget(navigatorApp(_Host(log: log)));
    expect(find.text('MARCH 2026'), findsOneWidget);
    await tester.tap(_day(20));
    await tester.pump();
    expect(log, [DateTime(2026, 3, 20)]);
    final box = tester.widget<Container>(
      find.ancestor(of: _day(20), matching: find.byType(Container)).first,
    );
    expect(
      (box.decoration! as BoxDecoration).color,
      NeoThemeData.light().colors.accent,
    );
  });

  testWidgets('the buttons turn the months, not past the limits', (
    tester,
  ) async {
    await tester.pumpWidget(
      navigatorApp(
        _Host(
          initial: DateTime(2026, 3, 18),
          first: DateTime(2026, 2, 10),
          last: DateTime(2026, 4, 5),
        ),
      ),
    );
    Finder button(String label) => find.bySemanticsLabel(label);
    await tester.tap(button('Previous month'));
    await tester.pump();
    expect(find.text('FEBRUARY 2026'), findsOneWidget);
    await tester.tap(button('Previous month'), warnIfMissed: false);
    await tester.pump();
    expect(find.text('FEBRUARY 2026'), findsOneWidget);
    // Days before the first cannot be chosen.
    await tester.tap(_day(9));
    await tester.pump();
    expect(find.text('FEBRUARY 2026'), findsOneWidget);

    await tester.tap(button('Next month'));
    await tester.pump();
    await tester.tap(button('Next month'));
    await tester.pump();
    expect(find.text('APRIL 2026'), findsOneWidget);
    await tester.tap(button('Next month'), warnIfMissed: false);
    await tester.pump();
    expect(find.text('APRIL 2026'), findsOneWidget);
  });

  testWidgets('days past the limits cannot be chosen', (tester) async {
    final log = <DateTime>[];
    await tester.pumpWidget(
      navigatorApp(
        _Host(
          initial: DateTime(2026, 3, 18),
          first: DateTime(2026, 3, 5),
          last: DateTime(2026, 3, 25),
          log: log,
        ),
      ),
    );
    await tester.tap(_day(4));
    await tester.tap(_day(26));
    await tester.pump();
    expect(log, isEmpty);
    await tester.tap(_day(5));
    await tester.pump();
    expect(log, [DateTime(2026, 3, 5)]);
  });

  testWidgets('the keyboard: Tab to the chosen day, arrows, pages, Enter', (
    tester,
  ) async {
    final log = <DateTime>[];
    await tester.pumpWidget(
      navigatorApp(_Host(initial: DateTime(2026, 3, 30), log: log)),
    );
    // Back, forward, then the days, at the chosen one.
    for (var i = 0; i < 3; i++) {
      await _key(tester, LogicalKeyboardKey.tab);
    }
    await _key(tester, LogicalKeyboardKey.arrowRight);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    // Into April.
    expect(find.text('APRIL 2026'), findsOneWidget);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.enter);
    expect(log, [DateTime(2026, 4, 8)]);
    // A month back from the 8th; and up a week.
    await _key(tester, LogicalKeyboardKey.pageUp);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    await _key(tester, LogicalKeyboardKey.space);
    expect(log.last, DateTime(2026, 3));
    // Tab leaves the days at once.
    await _key(tester, LogicalKeyboardKey.tab);
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      isNot(startsWith('Day')),
    );
  });

  testWidgets("a month by the keyboard ends on a shorter month's last day", (
    tester,
  ) async {
    final log = <DateTime>[];
    await tester.pumpWidget(
      navigatorApp(_Host(initial: DateTime(2026, 1, 31), log: log)),
    );
    for (var i = 0; i < 3; i++) {
      await _key(tester, LogicalKeyboardKey.tab);
    }
    await _key(tester, LogicalKeyboardKey.pageDown);
    await _key(tester, LogicalKeyboardKey.enter);
    expect(log, [DateTime(2026, 2, 28)]);
  });

  testWidgets('the keyboard stops at the limits', (tester) async {
    final log = <DateTime>[];
    await tester.pumpWidget(
      navigatorApp(
        _Host(
          initial: DateTime(2026, 3, 18),
          last: DateTime(2026, 3, 20),
          log: log,
        ),
      ),
    );
    for (var i = 0; i < 2; i++) {
      await _key(tester, LogicalKeyboardKey.tab);
    }
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.enter);
    expect(log, [DateTime(2026, 3, 20)]);
  });

  testWidgets('a new value from outside shows its month', (tester) async {
    await tester.pumpWidget(
      navigatorApp(_Host(initial: DateTime(2026, 3, 18))),
    );
    await tester.tap(find.text('JUMP'));
    await tester.pump();
    expect(find.text('JANUARY 2027'), findsOneWidget);
  });

  testWidgets('disabled: no day can be chosen', (tester) async {
    final log = <DateTime>[];
    await tester.pumpWidget(navigatorApp(_Host(enabled: false, log: log)));
    await tester.tap(_day(12));
    await tester.pump();
    expect(log, isEmpty);
  });

  testWidgets('each day is read with its full date', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      navigatorApp(_Host(initial: DateTime(2026, 3, 18))),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Wednesday, March 18, 2026')),
      matchesSemantics(
        label: 'Wednesday, March 18, 2026',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(find.bySemanticsLabel('Previous month'), findsOneWidget);
    handle.dispose();
  });

  test('the labels format dates', () {
    const labels = NeoCalendarLabels();
    final date = DateTime(2026, 3, 5);
    expect(labels.formatDate(date), 'March 5, 2026');
    expect(labels.formatFullDate(date), 'Thursday, March 5, 2026');
    expect(labels.formatMonthYear(date), 'March 2026');
  });
}
