import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism/src/components/menu/menu_core.dart';

import '../helpers/navigator_app.dart';

const NeoPickerPresentation _dropdown = NeoPickerPresentation.dropdown;

class _Host extends StatefulWidget {
  const _Host({this.alignment = Alignment.topLeft, this.dates, this.times});

  final Alignment alignment;
  final List<DateTime>? dates;
  final List<NeoTimeOfDay>? times;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  DateTime? _date = DateTime(2026, 3, 5);
  NeoTimeOfDay? _time = const NeoTimeOfDay(hour: 7, minute: 30);

  @override
  Widget build(BuildContext context) => Align(
    alignment: widget.alignment,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeoDateField(
              label: 'Deadline',
              helper: 'Any day',
              presentation: _dropdown,
              value: _date,
              onChanged: (d) {
                widget.dates?.add(d);
                setState(() => _date = d);
              },
            ),
            NeoTimeField(
              label: 'Wake up',
              presentation: _dropdown,
              value: _time,
              onChanged: (t) {
                widget.times?.add(t);
                setState(() => _time = t);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Finder get _panel => find.byType(NeoMenuPanel);

Rect _box(WidgetTester tester, String label) => tester.getRect(
  find
      .descendant(
        of: find.ancestor(
          of: find.text(label),
          matching: find.byType(NeoPickerField),
        ),
        matching: find.byType(NeoSurface),
      )
      .first,
);

Future<void> _open(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.ancestor(
        of: find.text(label),
        matching: find.byType(NeoPickerField),
      ),
      matching: find.byType(NeoSurface),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the calendar drops down under the box, a day picks it', (
    tester,
  ) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(navigatorApp(_Host(dates: dates)));
    await _open(tester, 'Deadline');
    expect(_panel, findsOneWidget);
    expect(find.byType(NeoBottomSheet), findsNothing);
    // No sheet's head: the field is in sight.
    expect(find.text('DEADLINE'), findsNothing);
    expect(find.text('MARCH 2026'), findsOneWidget);
    final box = _box(tester, 'Deadline');
    final panel = tester.getRect(
      find.descendant(of: _panel, matching: find.byType(NeoSurfaceBox)).first,
    );
    // Under the box, not under its helper; lined up with its start, and
    // as wide as seven days need.
    expect(panel.top, moreOrLessEquals(box.bottom + 8, epsilon: 4.5));
    expect(panel.left, moreOrLessEquals(box.left, epsilon: 0.5));
    expect(panel.width, greaterThanOrEqualTo(box.width));
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Day 5');

    await tester.tap(find.descendant(of: _panel, matching: find.text('20')));
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    expect(dates, [DateTime(2026, 3, 20)]);
    expect(find.text('March 20, 2026'), findsOneWidget);
  });

  testWidgets('a tap outside or Escape closes it with nothing picked', (
    tester,
  ) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(navigatorApp(_Host(dates: dates)));
    await _open(tester, 'Deadline');
    await tester.tapAt(const Offset(780, 580));
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    await _open(tester, 'Deadline');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    expect(dates, isEmpty);
  });

  testWidgets('the wheels drop down with Done', (tester) async {
    final times = <NeoTimeOfDay>[];
    await tester.pumpWidget(navigatorApp(_Host(times: times)));
    await _open(tester, 'Wake up');
    expect(_panel, findsOneWidget);
    expect(find.byType(NeoBottomSheet), findsNothing);
    expect(find.byType(ListWheelScrollView), findsNWidgets(2));
    final box = _box(tester, 'Wake up');
    final panel = tester.getRect(
      find.descendant(of: _panel, matching: find.byType(NeoSurfaceBox)).first,
    );
    expect(panel.top, greaterThan(box.bottom));
    expect(panel.width, moreOrLessEquals(box.width, epsilon: 0.5));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('DONE'));
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    expect(times, [const NeoTimeOfDay(hour: 8, minute: 30)]);
  });

  testWidgets('above the box where there is no room below', (tester) async {
    await tester.pumpWidget(
      navigatorApp(const _Host(alignment: Alignment.bottomLeft)),
    );
    await _open(tester, 'Wake up');
    final box = _box(tester, 'Wake up');
    final panel = tester.getRect(
      find.descendant(of: _panel, matching: find.byType(NeoSurfaceBox)).first,
    );
    expect(panel.bottom, lessThan(box.top));
  });

  testWidgets('the functions take the presentation too', (tester) async {
    DateTime? picked;
    await tester.pumpWidget(
      navigatorApp(
        Opener(
          'Pick',
          (context) async => picked = await showNeoDatePicker(
            context: context,
            initialDate: DateTime(2026, 3, 5),
            presentation: _dropdown,
          ),
        ),
      ),
    );
    await tester.tap(find.text('PICK'));
    await tester.pumpAndSettle();
    expect(_panel, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(picked, DateTime(2026, 3, 6));
  });
}
