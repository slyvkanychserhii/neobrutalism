import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

class _Host extends StatefulWidget {
  const _Host({
    this.initial = 5,
    this.min,
    this.max,
    this.step = 1,
    this.compact = false,
    this.enabled = true,
    this.log,
  });

  final double initial;
  final double? min;
  final double? max;
  final double step;
  final bool compact;
  final bool enabled;
  final List<double>? log;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late double value = widget.initial;

  void _changed(double v) {
    widget.log?.add(v);
    setState(() => value = v);
  }

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 320,
      child: widget.compact
          ? Align(
              child: NeoStepper.compact(
                value: value,
                min: widget.min,
                max: widget.max,
                step: widget.step,
                semanticLabel: 'Quantity',
                onChanged: widget.enabled ? _changed : null,
              ),
            )
          : NeoStepper(
              label: 'Minutes',
              value: value,
              min: widget.min,
              max: widget.max,
              step: widget.step,
              onChanged: widget.enabled ? _changed : null,
            ),
    ),
  );
}

Finder get _minus => find.bySemanticsLabel('Decrease');
Finder get _plus => find.bySemanticsLabel('Increase');

bool _enabled(WidgetTester tester, IconData icon) =>
    tester
        .widget<NeoIconButton>(
          find.ancestor(
            of: find.byIcon(icon),
            matching: find.byType(NeoIconButton),
          ),
        )
        .onPressed !=
    null;

void main() {
  testWidgets('shows the label in capitals over the value', (tester) async {
    await tester.pumpWidget(navigatorApp(const _Host()));
    expect(find.text('MINUTES'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.byIcon(NeoIcons.remove), findsOneWidget);
    expect(find.byIcon(NeoIcons.add), findsOneWidget);
  });

  testWidgets('the buttons step the value, within the limits', (tester) async {
    final log = <double>[];
    await tester.pumpWidget(navigatorApp(_Host(min: 4, max: 6, log: log)));
    await tester.tap(find.byIcon(NeoIcons.add));
    await tester.pump();
    expect(find.text('6'), findsOneWidget);
    expect(_enabled(tester, NeoIcons.add), isFalse);
    await tester.tap(find.byIcon(NeoIcons.remove));
    await tester.pump();
    await tester.tap(find.byIcon(NeoIcons.remove));
    await tester.pump();
    expect(find.text('4'), findsOneWidget);
    expect(_enabled(tester, NeoIcons.remove), isFalse);
    expect(log, [6, 5, 4]);
  });

  testWidgets('a step that would pass a limit stops at it', (tester) async {
    final log = <double>[];
    await tester.pumpWidget(
      navigatorApp(_Host(initial: 3, min: 0, step: 5, log: log)),
    );
    await tester.tap(find.byIcon(NeoIcons.remove));
    await tester.pump();
    expect(log, [0]);
  });

  testWidgets('fractions add up without dust', (tester) async {
    final log = <double>[];
    await tester.pumpWidget(
      navigatorApp(_Host(initial: 0.1, step: 0.2, log: log)),
    );
    await tester.tap(find.byIcon(NeoIcons.add));
    await tester.pump();
    expect(log, [0.3]);
    expect(find.text('0.3'), findsOneWidget);
  });

  testWidgets('held, a button goes on stepping until let go', (tester) async {
    final log = <double>[];
    await tester.pumpWidget(navigatorApp(_Host(max: 100, log: log)));
    final finger = await tester.startGesture(
      tester.getCenter(find.byIcon(NeoIcons.add)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    await finger.up();
    final held = log.length;
    expect(held, greaterThanOrEqualTo(3));
    await tester.pump(const Duration(milliseconds: 500));
    expect(log.length, held);
    expect(log, [for (var i = 1; i <= held; i++) 5.0 + i]);
  });

  testWidgets('held, it stops at the limit', (tester) async {
    final log = <double>[];
    await tester.pumpWidget(navigatorApp(_Host(max: 7, log: log)));
    final finger = await tester.startGesture(
      tester.getCenter(find.byIcon(NeoIcons.add)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await finger.up();
    expect(log, [6, 7]);
  });

  testWidgets('with a button focused, the arrow keys step', (tester) async {
    final log = <double>[];
    await tester.pumpWidget(navigatorApp(_Host(log: log)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (final key in [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    // Up, up, down, and Enter on −.
    expect(log, [6, 7, 6, 5]);
  });

  testWidgets('disabled: both buttons off', (tester) async {
    await tester.pumpWidget(navigatorApp(const _Host(enabled: false)));
    expect(_enabled(tester, NeoIcons.add), isFalse);
    expect(_enabled(tester, NeoIcons.remove), isFalse);
  });

  testWidgets('compact: − value + with no label', (tester) async {
    final log = <double>[];
    await tester.pumpWidget(
      navigatorApp(_Host(compact: true, min: 0, log: log)),
    );
    expect(find.text('MINUTES'), findsNothing);
    final minus = tester.getCenter(find.byIcon(NeoIcons.remove)).dx;
    final value = tester.getCenter(find.text('5')).dx;
    final plus = tester.getCenter(find.byIcon(NeoIcons.add)).dx;
    expect(minus, lessThan(value));
    expect(value, lessThan(plus));
    await tester.tap(find.byIcon(NeoIcons.remove));
    await tester.pump();
    expect(log, [4]);
  });

  testWidgets('read as an adjustable value and two buttons', (tester) async {
    final handle = tester.ensureSemantics();
    final log = <double>[];
    await tester.pumpWidget(navigatorApp(_Host(max: 6, log: log)));
    final node = tester.getSemantics(find.bySemanticsLabel('Minutes'));
    expect(node.value, '5');
    expect(node.increasedValue, '6');
    expect(node.decreasedValue, '4');
    expect(_minus, findsOneWidget);
    expect(_plus, findsOneWidget);
    tester.semantics.increase(find.semantics.byLabel('Minutes'));
    await tester.pump();
    expect(log, [6]);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Minutes')).increasedValue,
      isEmpty,
    );
    handle.dispose();
  });

  testWidgets('a format of its own', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        Center(
          child: NeoStepper(
            label: 'Guests',
            value: 2,
            format: (v) => '${v.round()} guests',
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('2 guests'), findsOneWidget);
  });
}
