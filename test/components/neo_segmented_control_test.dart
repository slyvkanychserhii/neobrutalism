import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';
import '../helpers/navigator_app.dart';

final NeoThemeData _light = NeoThemeData.light();
final NeoColors _c = _light.colors;

const _star = IconData(0x2605);

/// A control that keeps its value, logging each choice.
class _Host extends StatefulWidget {
  const _Host({
    this.initial = 'day',
    this.enabled = true,
    this.log,
    this.segments,
    this.style,
  });

  final String? initial;
  final bool enabled;
  final List<String>? log;
  final List<NeoSegment<String>>? segments;
  final NeoSegmentedControlStyle? style;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late String? value = widget.initial;

  @override
  Widget build(BuildContext context) => NeoSegmentedControl<String>(
    semanticLabel: 'Period',
    style: widget.style,
    segments:
        widget.segments ??
        const [
          NeoSegment(value: 'day', label: 'Day'),
          NeoSegment(value: 'week', label: 'Week'),
          NeoSegment(value: 'month', label: 'Month'),
        ],
    value: value,
    onChanged: widget.enabled
        ? (v) {
            widget.log?.add(v);
            setState(() => value = v);
          }
        : null,
  );
}

Finder get _segments => find.descendant(
  of: find.byType(NeoSegmentedControl<String>),
  matching: find.byType(NeoInteraction),
);

/// The fill of the segment with [label].
Color _fill(WidgetTester tester, String label) => tester
    .widget<ColoredBox>(
      find
          .ancestor(of: find.text(label), matching: find.byType(ColoredBox))
          .first,
    )
    .color;

Color? _textColor(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style?.color;

void main() {
  testWidgets('shows the labels in capitals, the chosen one inverse', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const _Host()));
    expect(find.text('DAY'), findsOneWidget);
    expect(_fill(tester, 'DAY'), _c.inverse);
    expect(_textColor(tester, 'DAY'), _c.onInverse);
    expect(_fill(tester, 'WEEK'), _c.surface);
    expect(_textColor(tester, 'WEEK'), _c.onSurface);
  });

  testWidgets('a tap chooses a segment', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(testApp(_Host(log: log)));
    await tester.tap(find.text('MONTH'));
    await tester.pump(_light.motion.pressHold);
    expect(log, ['month']);
    expect(_fill(tester, 'MONTH'), _c.inverse);
    expect(_fill(tester, 'DAY'), _c.surface);
  });

  testWidgets('a mouse over a segment, or a press, shows the primary '
      'colors', (tester) async {
    // Hover highlights show in the desktop (traditional) highlight mode.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpWidget(testApp(const _Host()));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('WEEK')));
    // Hover is reported after the frame that moved the pointer.
    await tester.pump();
    await tester.pump();
    expect(_fill(tester, 'WEEK'), _c.primary);
    expect(_textColor(tester, 'WEEK'), _c.onPrimary);
    // The chosen one keeps its colors.
    await mouse.moveTo(tester.getCenter(find.text('DAY')));
    await tester.pump();
    await tester.pump();
    expect(_fill(tester, 'DAY'), _c.inverse);
    expect(_fill(tester, 'WEEK'), _c.surface);
  });

  testWidgets('with no value none is chosen', (tester) async {
    await tester.pumpWidget(testApp(const _Host(initial: null)));
    for (final label in ['DAY', 'WEEK', 'MONTH']) {
      expect(_fill(tester, label), _c.surface);
    }
  });

  testWidgets('the segments are as wide as the widest, the bar the tap '
      'target high', (tester) async {
    await tester.pumpWidget(testApp(const _Host()));
    final widths = [
      for (final e in _segments.evaluate())
        tester.getSize(find.byWidget(e.widget)).width,
    ];
    expect(widths.toSet(), hasLength(1));
    // 40 high with its 4 px shadow.
    expect(tester.getSize(find.byType(NeoSurfaceBox)).height, 44);
  });

  testWidgets('given a width, the segments share it', (tester) async {
    await tester.pumpWidget(
      testApp(const SizedBox(width: 400, child: _Host())),
    );
    expect(tester.getSize(find.byType(NeoSurfaceBox)).width, 400);
    // 400, less the 4 px shadow, two 3 px borders and two 3 px lines.
    for (final e in _segments.evaluate()) {
      expect(
        tester.getSize(find.byWidget(e.widget)).width,
        closeTo((400 - 4 - 6 - 6) / 3, 0.01),
      );
    }
  });

  testWidgets('disabled: taps do nothing, the colors are muted', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(testApp(_Host(enabled: false, log: log)));
    await tester.tap(find.text('WEEK'));
    await tester.pump();
    expect(log, isEmpty);
    expect(_fill(tester, 'WEEK'), _c.disabled);
    expect(_textColor(tester, 'WEEK'), _c.onDisabled);
    expect(_fill(tester, 'DAY'), _c.onDisabled);
  });

  testWidgets('a disabled segment cannot be chosen', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(
      testApp(
        _Host(
          log: log,
          segments: const [
            NeoSegment(value: 'day', label: 'Day'),
            NeoSegment(value: 'week', label: 'Week', enabled: false),
          ],
        ),
      ),
    );
    await tester.tap(find.text('WEEK'));
    await tester.pump();
    expect(log, isEmpty);
    expect(_fill(tester, 'WEEK'), _c.disabled);
  });

  testWidgets('an icon segment, alone or with a label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      testApp(
        const _Host(
          initial: 'star',
          segments: [
            NeoSegment(value: 'star', icon: _star, semanticLabel: 'Starred'),
            NeoSegment(value: 'all', icon: _star, label: 'All'),
          ],
        ),
      ),
    );
    expect(find.byIcon(_star), findsNWidgets(2));
    final icon = tester.widget<Icon>(find.byIcon(_star).first);
    expect(icon.color, _c.onInverse);
    expect(icon.size, 20);
    expect(find.bySemanticsLabel('Starred'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('screen readers read a group of exclusive choices', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(testApp(const _Host()));
    expect(
      tester.getSemantics(find.text('DAY')),
      matchesSemantics(
        label: 'DAY',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        isInMutuallyExclusiveGroup: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(find.bySemanticsLabel('Period'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Tab moves between segments, Space chooses, the ring shows '
      'inside', (tester) async {
    final log = <String>[];
    // An app with a route: Tab moves the focus through it.
    await tester.pumpWidget(navigatorApp(Center(child: _Host(log: log))));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump();
    Finder ring(String label) => find.descendant(
      of: find.ancestor(
        of: find.text(label),
        matching: find.byType(NeoInteraction),
      ),
      matching: find.byType(DecoratedBox),
    );
    expect(ring('DAY'), findsNothing);
    expect(ring('WEEK'), findsOneWidget);
    final border =
        tester.widget<DecoratedBox>(ring('WEEK')).decoration as BoxDecoration;
    expect((border.border! as Border).top.color, _c.focus);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump(_light.motion.pressHold);
    expect(log, ['week']);
    // On a chosen segment the ring takes its text color.
    final chosen =
        tester.widget<DecoratedBox>(ring('WEEK')).decoration as BoxDecoration;
    expect((chosen.border! as Border).top.color, _c.onInverse);
  });

  testWidgets('the style beats the theme', (tester) async {
    await tester.pumpWidget(
      testApp(
        const _Host(
          style: NeoSegmentedControlStyle(
            backgroundColor: WidgetStatePropertyAll(Color(0xFF00FF00)),
            uppercase: false,
          ),
        ),
        theme: _light.copyWith(
          segmentedControl: const NeoSegmentedControlStyle(
            backgroundColor: WidgetStatePropertyAll(Color(0xFFFF0000)),
          ),
        ),
      ),
    );
    expect(find.text('Week'), findsOneWidget);
    expect(_fill(tester, 'Week'), const Color(0xFF00FF00));
  });
}
