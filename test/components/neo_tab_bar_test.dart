import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';
import '../helpers/navigator_app.dart';

final NeoThemeData _light = NeoThemeData.light();
final NeoColors _c = _light.colors;

const _star = IconData(0x2605);

const List<NeoTab> _three = [
  NeoTab(label: 'Overview'),
  NeoTab(label: 'Specs'),
  NeoTab(label: 'Reviews'),
];

/// A bar that keeps its index, logging each choice, over a tab view.
class _Host extends StatefulWidget {
  const _Host({
    this.tabs = _three,
    this.enabled = true,
    this.scrollable = false,
    this.log,
    this.style,
    this.width = 360,
  });

  final List<NeoTab> tabs;
  final bool enabled;
  final bool scrollable;
  final List<int>? log;
  final NeoTabBarStyle? style;
  final double width;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int? index = 0;

  /// Makes tab [i] the current one, as the app would.
  void select(int i) => setState(() => index = i);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NeoTabBar(
          semanticLabel: 'Product',
          tabs: widget.tabs,
          selectedIndex: index,
          scrollable: widget.scrollable,
          style: widget.style,
          onChanged: widget.enabled
              ? (i) {
                  widget.log?.add(i);
                  setState(() => index = i);
                }
              : null,
        ),
        NeoTabView(
          selectedIndex: index ?? 0,
          children: [for (var i = 0; i < widget.tabs.length; i++) _Page(i)],
        ),
      ],
    ),
  );
}

/// A page that counts its taps, to see that it keeps its state.
class _Page extends StatefulWidget {
  const _Page(this.index);

  final int index;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => taps++),
    child: Text('Page ${widget.index}: $taps'),
  );
}

Finder _tab(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(NeoInteraction));

/// The indicator of the tab with [label]: its last colored box.
Color _indicator(WidgetTester tester, String label) => tester
    .widgetList<ColoredBox>(
      find.descendant(of: _tab(label), matching: find.byType(ColoredBox)),
    )
    .last
    .color;

Color _fill(WidgetTester tester, String label) => tester
    .widgetList<ColoredBox>(
      find.descendant(of: _tab(label), matching: find.byType(ColoredBox)),
    )
    .first
    .color;

Color? _textColor(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style?.color;

void main() {
  testWidgets('shows labels in capitals, the current one over a bar', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const _Host()));
    expect(find.text('OVERVIEW'), findsOneWidget);
    expect(_indicator(tester, 'OVERVIEW'), _c.border);
    expect(_indicator(tester, 'SPECS'), const Color(0x00000000));
    // The current one in full color, the others muted, as in neo_ui.
    expect(_textColor(tester, 'OVERVIEW'), _c.onBackground);
    expect(_textColor(tester, 'SPECS'), _c.onSurfaceMuted);
    // The display font, at 20.
    final style = tester.widget<Text>(find.text('SPECS')).style!;
    expect(style.fontFamily, _light.typography.title.fontFamily);
    expect(style.fontSize, 20);
    expect(find.text('Page 0: 0'), findsOneWidget);
    expect(find.text('Page 1: 0'), findsNothing);
  });

  testWidgets('a tap changes the tab and the page; pages keep their state', (
    tester,
  ) async {
    final log = <int>[];
    await tester.pumpWidget(testApp(_Host(log: log)));
    await tester.tap(find.text('Page 0: 0'));
    await tester.pump();
    expect(find.text('Page 0: 1'), findsOneWidget);
    await tester.tap(find.text('REVIEWS'));
    await tester.pump(_light.motion.pressHold);
    expect(log, [2]);
    expect(_indicator(tester, 'REVIEWS'), _c.border);
    expect(_indicator(tester, 'OVERVIEW'), const Color(0x00000000));
    expect(find.text('Page 2: 0'), findsOneWidget);
    await tester.tap(find.text('OVERVIEW'));
    await tester.pump(_light.motion.pressHold);
    expect(find.text('Page 0: 1'), findsOneWidget);
  });

  testWidgets('the tabs share the width equally; 48 high on a line', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const _Host()));
    for (final label in ['OVERVIEW', 'SPECS', 'REVIEWS']) {
      expect(tester.getSize(_tab(label)), const Size(120, 48));
    }
    expect(tester.getSize(find.byType(NeoTabBar)).height, 48 + 3);
    final line = tester.getRect(
      find
          .descendant(
            of: find.byType(NeoTabBar),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    expect(line, const Rect.fromLTWH(0, 0, 360, 3).shift(line.topLeft));
    expect(line.bottom, tester.getRect(find.byType(NeoTabBar)).bottom);
    // The indicator stands on the line.
    final bar = tester.getRect(
      find
          .descendant(of: _tab('OVERVIEW'), matching: find.byType(ColoredBox))
          .last,
    );
    expect(bar.height, 5);
    expect(bar.bottom, line.top);
  });

  testWidgets('hover and press show the accent', (tester) async {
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
    await mouse.moveTo(tester.getCenter(find.text('SPECS')));
    await tester.pump();
    await tester.pump();
    expect(_fill(tester, 'SPECS'), _c.accent);
    expect(_textColor(tester, 'SPECS'), _c.onAccent);
    expect(_fill(tester, 'REVIEWS'), const Color(0x00000000));
  });

  testWidgets('scrollable: tabs as wide as their labels, the bar scrolls '
      'to the current one', (tester) async {
    final tabs = [for (var i = 0; i < 12; i++) NeoTab(label: 'Section $i')];
    await tester.pumpWidget(
      testApp(_Host(tabs: tabs, scrollable: true, width: 300)),
    );
    final first = tester.getSize(_tab('SECTION 0'));
    expect(first.width, lessThan(300));
    expect(first.height, 48);
    // The line spans the bar, not only the visible tabs.
    final bar = tester.getRect(find.byType(NeoTabBar));
    expect(bar.width, 300);

    // Choose one far away: it scrolls into view.
    tester.state<_HostState>(find.byType(_Host)).select(10);
    await tester.pumpAndSettle();
    final tab = tester.getRect(_tab('SECTION 10'));
    expect(tab.left, greaterThanOrEqualTo(bar.left));
    expect(tab.right, lessThanOrEqualTo(bar.right));
  });

  testWidgets('a long label wraps in a shared-width bar', (tester) async {
    await tester.pumpWidget(
      testApp(
        const _Host(
          width: 240,
          tabs: [
            NeoTab(label: 'A rather long tab title'),
            NeoTab(label: 'Short'),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(_tab('SHORT')).width, 120);
    expect(
      tester.getSize(_tab('A RATHER LONG TAB TITLE')).height,
      greaterThan(48),
    );
  });

  testWidgets('disabled: no taps, the disabled look', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(testApp(_Host(enabled: false, log: log)));
    await tester.tap(find.text('SPECS'));
    await tester.pump();
    expect(log, isEmpty);
    expect(_textColor(tester, 'SPECS'), _c.onDisabled);
    expect(_indicator(tester, 'OVERVIEW'), _c.onDisabled);
  });

  testWidgets('a disabled tab alone', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(
      testApp(
        _Host(
          log: log,
          tabs: const [
            NeoTab(label: 'On'),
            NeoTab(label: 'Off', enabled: false),
          ],
        ),
      ),
    );
    await tester.tap(find.text('OFF'));
    await tester.pump();
    expect(log, isEmpty);
    expect(_textColor(tester, 'OFF'), _c.onDisabled);
    expect(_textColor(tester, 'ON'), _c.onBackground);
  });

  testWidgets('an icon tab, with or without a label', (tester) async {
    await tester.pumpWidget(
      testApp(
        const _Host(
          tabs: [
            NeoTab(icon: _star, semanticLabel: 'Favourites'),
            NeoTab(icon: _star, label: 'Starred'),
          ],
        ),
      ),
    );
    expect(find.byIcon(_star), findsNWidgets(2));
    final icon = tester.widget<Icon>(find.byIcon(_star).first);
    expect(icon.size, 24);
    expect(icon.color, _c.onBackground);
  });

  testWidgets('is read as a tab bar of tabs, the current one selected', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(testApp(const _Host()));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Product')),
      matchesSemantics(
        label: 'Product',
        children: [
          matchesSemantics(
            label: 'OVERVIEW',
            isButton: true,
            isSelected: true,
            hasSelectedState: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
          matchesSemantics(
            label: 'SPECS',
            isButton: true,
            hasSelectedState: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
          matchesSemantics(
            label: 'REVIEWS',
            isButton: true,
            hasSelectedState: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.text('Page 0: 0')),
      matchesSemantics(label: 'Page 0: 0', hasTapAction: true),
    );
    // Roles apart: older Flutter's matchesSemantics takes no role.
    SemanticsRole role(Finder finder) =>
        tester.getSemantics(finder).getSemanticsData().role;
    expect(role(find.bySemanticsLabel('Product')), SemanticsRole.tabBar);
    for (final tab in ['OVERVIEW', 'SPECS', 'REVIEWS']) {
      expect(role(find.bySemanticsLabel(tab)), SemanticsRole.tab);
    }
    expect(role(find.text('Page 0: 0')), SemanticsRole.tabPanel);
    handle.dispose();
  });

  testWidgets('Tab moves between tabs, Space chooses, the ring shows inside', (
    tester,
  ) async {
    final log = <int>[];
    await tester.pumpWidget(navigatorApp(Center(child: _Host(log: log))));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump();
    Finder ring(String label) =>
        find.descendant(of: _tab(label), matching: find.byType(DecoratedBox));
    expect(ring('OVERVIEW'), findsNothing);
    expect(ring('SPECS'), findsOneWidget);
    final border =
        tester.widget<DecoratedBox>(ring('SPECS')).decoration as BoxDecoration;
    expect((border.border! as Border).top.color, _c.focus);
    // Above the indicator.
    expect(
      tester.getRect(ring('SPECS')).bottom,
      tester.getRect(_tab('SPECS')).bottom - 5 - 3,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump(_light.motion.pressHold);
    expect(log, [1]);
    // The arrows move too.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.pump();
    expect(ring('REVIEWS'), findsOneWidget);
  });

  testWidgets('the style beats the theme', (tester) async {
    await tester.pumpWidget(
      testApp(
        const _Host(
          style: NeoTabBarStyle(
            indicatorColor: WidgetStatePropertyAll(Color(0xFF00FF00)),
          ),
        ),
        theme: NeoThemeData.light(
          tabBar: const NeoTabBarStyle(
            indicatorColor: WidgetStatePropertyAll(Color(0xFFFF0000)),
            minHeight: 60,
            uppercase: false,
          ),
        ),
      ),
    );
    expect(_indicator(tester, 'Specs'), const Color(0xFF00FF00));
    expect(tester.getSize(_tab('Specs')).height, 60);
  });
}
