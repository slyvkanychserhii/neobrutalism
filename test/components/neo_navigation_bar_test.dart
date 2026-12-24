import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

final NeoThemeData _light = NeoThemeData.light();
final NeoColors _c = _light.colors;
const Color _clear = Color(0x00000000);

const List<NeoNavigationDestination> _three = [
  NeoNavigationDestination(icon: NeoIcons.home, label: 'Home'),
  NeoNavigationDestination(icon: NeoIcons.search, label: 'Search'),
  NeoNavigationDestination(icon: NeoIcons.person, label: 'Profile'),
];

/// A bar at the bottom that keeps its index, logging each choice.
class _Host extends StatefulWidget {
  const _Host({
    this.destinations = _three,
    this.enabled = true,
    this.log,
    this.style,
  });

  final List<NeoNavigationDestination> destinations;
  final bool enabled;
  final List<int>? log;
  final NeoNavigationBarStyle? style;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int? index = 0;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomCenter,
    child: NeoNavigationBar(
      semanticLabel: 'Main',
      destinations: widget.destinations,
      selectedIndex: index,
      style: widget.style,
      onChanged: widget.enabled
          ? (i) {
              widget.log?.add(i);
              setState(() => index = i);
            }
          : null,
    ),
  );
}

/// Places the host in a view with [insets] of the system.
Widget _app(Widget child, {EdgeInsets insets = EdgeInsets.zero}) => MediaQuery(
  data: MediaQueryData(padding: insets),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: NeoTheme(data: _light, child: child),
  ),
);

Finder _destination(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(NeoInteraction));

/// The fill and border of the destination with [label].
BoxDecoration _box(WidgetTester tester, String label) =>
    tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: _destination(label),
                matching: find.byType(DecoratedBox),
              ),
            )
            .first
            .decoration
        as BoxDecoration;

Color _borderColor(WidgetTester tester, String label) =>
    (_box(tester, label).border! as Border).top.color;

Color? _iconColor(WidgetTester tester, String label) => tester
    .widget<Icon>(
      find.descendant(of: _destination(label), matching: find.byType(Icon)),
    )
    .color;

Color? _textColor(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style?.color;

void main() {
  testWidgets('labels in capitals, the current destination an accent '
      'block in a border', (tester) async {
    await tester.pumpWidget(_app(const _Host()));
    expect(_box(tester, 'HOME').color, _c.accent);
    expect(_borderColor(tester, 'HOME'), _c.border);
    expect((_box(tester, 'HOME').border! as Border).top.width, 3);
    expect(_iconColor(tester, 'HOME'), _c.onAccent);
    expect(_textColor(tester, 'HOME'), _c.onAccent);
    expect(_box(tester, 'SEARCH').color, _clear);
    expect(_borderColor(tester, 'SEARCH'), _clear);
    expect(_iconColor(tester, 'SEARCH'), _c.onSurface);
    expect(_textColor(tester, 'SEARCH'), _c.onSurface);
    // The labels: neo_ui's display font, bold, at 12.
    final style = tester.widget<Text>(find.text('SEARCH')).style!;
    expect(style.fontFamily, _light.typography.title.fontFamily);
    expect(style.fontWeight, FontWeight.w600);
    expect(style.fontSize, 12);
  });

  testWidgets('a tap chooses a destination', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(_app(_Host(log: log)));
    await tester.tap(find.text('PROFILE'));
    await tester.pump(_light.motion.pressHold);
    expect(log, [2]);
    expect(_box(tester, 'PROFILE').color, _c.accent);
    expect(_box(tester, 'HOME').color, _clear);
  });

  testWidgets('spans the width, the destinations share it; a border on '
      'top', (tester) async {
    await tester.pumpWidget(_app(const _Host()));
    final bar = tester.getRect(find.byType(NeoNavigationBar));
    expect(bar.width, 800);
    // Border, padding, a 56 high destination, padding.
    expect(bar.height, 3 + 8 + 56 + 8);
    expect(bar.bottom, 600);
    // Padded by 8, 4 apart.
    for (final label in ['HOME', 'SEARCH', 'PROFILE']) {
      final size = tester.getSize(_destination(label));
      expect(size.width, closeTo((800 - 16 - 8) / 3, .01));
      expect(size.height, 56);
    }
    expect(tester.getRect(_destination('HOME')).left, 8);
    final decoration =
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(NeoNavigationBar),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;
    expect(decoration.color, _c.surface);
    expect((decoration.border! as Border).top.width, 3);
  });

  testWidgets('pads its content by the system insets, its fill under them', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const _Host(),
        insets: const EdgeInsets.only(left: 40, right: 20, bottom: 34),
      ),
    );
    final bar = tester.getRect(find.byType(NeoNavigationBar));
    expect(bar.height, 75 + 34);
    expect(bar.bottom, 600);
    final home = tester.getRect(_destination('HOME'));
    final profile = tester.getRect(_destination('PROFILE'));
    expect(home.left, 40 + 8);
    expect(profile.right, moreOrLessEquals(780 - 8));
    expect(home.bottom, 600 - 34 - 8);
  });

  testWidgets('hover and press show the border alone', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpWidget(_app(const _Host()));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('SEARCH')));
    await tester.pump();
    await tester.pump();
    expect(_box(tester, 'SEARCH').color, _clear);
    expect(_borderColor(tester, 'SEARCH'), _c.border);
    expect(_iconColor(tester, 'SEARCH'), _c.onSurface);
    // The current one keeps its colors.
    await mouse.moveTo(tester.getCenter(find.text('HOME')));
    await tester.pump();
    await tester.pump();
    expect(_box(tester, 'HOME').color, _c.accent);
  });

  testWidgets('a selected icon replaces the icon while current', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const _Host(
          destinations: [
            NeoNavigationDestination(
              icon: NeoIcons.notifications,
              selectedIcon: NeoIcons.home,
              label: 'Alerts',
            ),
            NeoNavigationDestination(
              icon: NeoIcons.notifications,
              selectedIcon: NeoIcons.home,
              label: 'Other',
            ),
          ],
        ),
      ),
    );
    expect(find.byIcon(NeoIcons.home), findsOneWidget);
    expect(find.byIcon(NeoIcons.notifications), findsOneWidget);
  });

  testWidgets('a badge sits in the corner and is read after the label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const _Host(
          destinations: [
            NeoNavigationDestination(icon: NeoIcons.home, label: 'Home'),
            NeoNavigationDestination(
              icon: NeoIcons.notifications,
              label: 'Alerts',
              badge: NeoBadge.danger(count: 3),
            ),
          ],
        ),
      ),
    );
    final cell = tester.getRect(_destination('ALERTS'));
    final badge = tester.getRect(find.byType(NeoBadge));
    // As far from the top as from the end side, inside the 3 wide border.
    expect(badge.top, cell.top + 3 + 2);
    expect(badge.right, moreOrLessEquals(cell.right - 3 - 2));
    expect(
      tester.getSemantics(_destination('ALERTS')),
      matchesSemantics(
        label: 'Alerts\n3',
        isButton: true,
        hasSelectedState: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(
      tester.getSemantics(_destination('ALERTS')).getSemanticsData().role,
      SemanticsRole.tab,
    );
    handle.dispose();
  });

  testWidgets('is read as a tab bar of tabs, the current one selected', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const _Host()));
    final bar = tester.getSemantics(find.bySemanticsLabel('Main'));
    expect(bar.role, SemanticsRole.tabBar);
    expect(
      tester.getSemantics(_destination('HOME')),
      matchesSemantics(
        label: 'Home',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(
      tester.getSemantics(_destination('HOME')).getSemanticsData().role,
      SemanticsRole.tab,
    );
    handle.dispose();
  });

  testWidgets('disabled whole, or one destination alone', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(_app(_Host(enabled: false, log: log)));
    await tester.tap(find.text('SEARCH'));
    await tester.pump();
    expect(log, isEmpty);
    expect(_textColor(tester, 'SEARCH'), _c.onDisabled);
    expect(_box(tester, 'HOME').color, _c.disabled);
    expect(_borderColor(tester, 'HOME'), _c.onDisabled);

    await tester.pumpWidget(
      _app(
        _Host(
          log: log,
          destinations: const [
            NeoNavigationDestination(icon: NeoIcons.home, label: 'On'),
            NeoNavigationDestination(
              icon: NeoIcons.search,
              label: 'Off',
              enabled: false,
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('OFF'));
    await tester.pump();
    expect(log, isEmpty);
    expect(_iconColor(tester, 'OFF'), _c.onDisabled);
  });

  testWidgets('a long label is cut with an ellipsis', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        const _Host(
          destinations: [
            NeoNavigationDestination(icon: NeoIcons.home, label: 'Home'),
            NeoNavigationDestination(
              icon: NeoIcons.search,
              label: 'A destination with a long name',
            ),
            NeoNavigationDestination(icon: NeoIcons.person, label: 'Me'),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.widget<Text>(find.text('A DESTINATION WITH A LONG NAME')).overflow,
      TextOverflow.ellipsis,
    );
  });

  testWidgets('Tab moves between destinations, Space chooses, the ring '
      'shows inside', (tester) async {
    final log = <int>[];
    await tester.pumpWidget(navigatorApp(_Host(log: log)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump();
    Finder ring(String label) => find.descendant(
      of: _destination(label),
      matching: find.byType(DecoratedBox),
    );
    // The destination's own box is a decorated box too: the ring is the
    // second, inside the border.
    expect(ring('HOME'), findsOneWidget);
    expect(ring('SEARCH'), findsNWidgets(2));
    final border =
        tester.widget<DecoratedBox>(ring('SEARCH').last).decoration
            as BoxDecoration;
    expect((border.border! as Border).top.color, _c.focus);
    expect(
      tester.getRect(ring('SEARCH').last),
      tester.getRect(_destination('SEARCH')).deflate(3 + 3),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump(_light.motion.pressHold);
    expect(log, [1]);
    // On the current one the ring takes its text color.
    final chosen =
        tester.widget<DecoratedBox>(ring('SEARCH').last).decoration
            as BoxDecoration;
    expect((chosen.border! as Border).top.color, _c.onAccent);
  });

  testWidgets('the style beats the theme', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: NeoTheme(
            data: NeoThemeData.light(
              navigationBar: const NeoNavigationBarStyle(
                backgroundColor: Color(0xFFFF0000),
                itemMinHeight: 90,
                uppercase: false,
              ),
            ),
            child: const _Host(
              style: NeoNavigationBarStyle(backgroundColor: Color(0xFF00FF00)),
            ),
          ),
        ),
      ),
    );
    final decoration =
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(NeoNavigationBar),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;
    expect(decoration.color, const Color(0xFF00FF00));
    expect(tester.getSize(_destination('Home')).height, 90);
    expect(find.text('Home'), findsOneWidget);
  });
}
