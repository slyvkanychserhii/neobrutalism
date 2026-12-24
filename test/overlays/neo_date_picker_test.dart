import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

class _Host extends StatefulWidget {
  const _Host({super.key, this.initial, this.log, this.enabled = true});

  final DateTime? initial;
  final List<DateTime>? log;
  final bool enabled;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late DateTime? _value = widget.initial;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: NeoDateField(
        label: 'Deadline',
        hint: 'No date',
        value: _value,
        firstDate: DateTime(2026),
        onChanged: widget.enabled
            ? (d) {
                widget.log?.add(d);
                setState(() => _value = d);
              }
            : null,
      ),
    ),
  );
}

void main() {
  testWidgets('shows the date, or the hint', (tester) async {
    await tester.pumpWidget(
      navigatorApp(_Host(initial: DateTime(2026, 3, 5, 14, 30))),
    );
    expect(find.text('March 5, 2026'), findsOneWidget);
    expect(find.byIcon(NeoIcons.calendarToday), findsOneWidget);
    await tester.pumpWidget(navigatorApp(const _Host(key: ValueKey(0))));
    expect(find.text('No date'), findsOneWidget);
  });

  testWidgets('opens the calendar at the date; a day picks and closes', (
    tester,
  ) async {
    final log = <DateTime>[];
    await tester.pumpWidget(
      navigatorApp(_Host(initial: DateTime(2026, 3, 5), log: log)),
    );
    await tester.tap(find.byType(NeoPickerField));
    await tester.pumpAndSettle();
    expect(find.text('DEADLINE'), findsOneWidget);
    expect(find.text('MARCH 2026'), findsOneWidget);
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoCalendar), findsNothing);
    expect(log, [DateTime(2026, 3, 20)]);
    expect(find.text('March 20, 2026'), findsOneWidget);
  });

  testWidgets('the close button picks nothing', (tester) async {
    final log = <DateTime>[];
    await tester.pumpWidget(
      navigatorApp(_Host(initial: DateTime(2026, 3, 5), log: log)),
    );
    await tester.tap(find.byType(NeoPickerField));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoCalendar), findsNothing);
    expect(log, isEmpty);
  });

  testWidgets('the chosen day has the focus in the sheet', (tester) async {
    await tester.pumpWidget(navigatorApp(_Host(initial: DateTime(2026, 3, 5))));
    await tester.tap(find.byType(NeoPickerField));
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Day 5');
  });

  testWidgets('a disabled field does not open', (tester) async {
    await tester.pumpWidget(
      navigatorApp(_Host(initial: DateTime(2026, 3, 5), enabled: false)),
    );
    await tester.tap(find.byType(NeoPickerField));
    await tester.pumpAndSettle();
    expect(find.byType(NeoCalendar), findsNothing);
  });
}
