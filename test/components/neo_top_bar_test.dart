import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism/src/components/top_bar/neo_top_bar.dart'
    show neoFitLongestWord;

import '../helpers/navigator_app.dart';

final NeoThemeData _light = NeoThemeData.light();

/// [child] at the top of a view with [insets] of the system.
Widget _app(
  Widget child, {
  EdgeInsets insets = EdgeInsets.zero,
  double width = 400,
}) => MediaQuery(
  data: MediaQueryData(padding: insets),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: NeoTheme(
      data: _light,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, child: child),
      ),
    ),
  ),
);

Finder get _back => find.byWidgetPredicate(
  (w) => w is NeoIconButton && w.semanticLabel == 'Back',
);

void main() {
  testWidgets('shows the title in capitals, 56 high, no back button', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const NeoTopBar(title: 'Settings')));
    expect(find.text('SETTINGS'), findsOneWidget);
    expect(tester.getSize(find.byType(NeoTopBar)).height, 56);
    expect(_back, findsNothing);
    final text = tester.widget<Text>(find.text('SETTINGS'));
    expect(text.style?.color, _light.colors.onBackground);
    expect(text.style?.fontSize, _light.typography.title.fontSize);
    expect(tester.getTopLeft(find.text('SETTINGS')).dx, 0);
  });

  testWidgets('a back button before the title calls onBack', (tester) async {
    var backs = 0;
    await tester.pumpWidget(
      _app(NeoTopBar(title: 'Profile', onBack: () => backs++)),
    );
    expect(_back, findsOneWidget);
    // The title starts a gap after the button.
    expect(
      tester.getTopLeft(find.text('PROFILE')).dx,
      tester.getTopRight(_back).dx + _light.spacing.sm,
    );
    await tester.tap(_back);
    await tester.pump(_light.motion.pressHold);
    expect(backs, 1);
  });

  testWidgets('actions at the end, a gap before each', (tester) async {
    await tester.pumpWidget(
      _app(
        NeoTopBar(
          title: 'Inbox',
          actions: [
            NeoIconButton(
              icon: const Icon(NeoIcons.search),
              semanticLabel: 'Search',
              onPressed: () {},
            ),
            NeoIconButton(
              icon: const Icon(NeoIcons.moreVert),
              semanticLabel: 'More',
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
    final search = tester.getRect(find.bySemanticsLabel('Search'));
    final more = tester.getRect(find.bySemanticsLabel('More'));
    expect(more.right, 400);
    expect(more.left - search.right, _light.spacing.xs);
  });

  testWidgets('keeps out of the system insets', (tester) async {
    await tester.pumpWidget(
      _app(
        const NeoTopBar(title: 'Home'),
        insets: const EdgeInsets.only(top: 44, left: 20, right: 10),
      ),
    );
    expect(tester.getSize(find.byType(NeoTopBar)).height, 44 + 56);
    expect(tester.getTopLeft(find.text('HOME')).dx, 20);
  });

  testWidgets('a long word shrinks the title to fit; words still wrap', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const NeoTopBar(title: 'Notifications and preferences'), width: 120),
    );
    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(
      find.text('NOTIFICATIONS AND PREFERENCES'),
    );
    expect(text.style!.fontSize, lessThan(_light.typography.title.fontSize!));
    expect(
      tester.getSize(find.text('NOTIFICATIONS AND PREFERENCES')).width,
      lessThanOrEqualTo(120),
    );
    // More than one line.
    expect(tester.getSize(find.byType(NeoTopBar)).height, greaterThan(56));
  });

  test('fitting keeps a style that fits, scales one that does not', () {
    const style = TextStyle(fontSize: 20);
    final fits = neoFitLongestWord(
      text: 'A B',
      style: style,
      maxWidth: 1000,
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
    );
    expect(identical(fits, style), isTrue);
    final scaled = neoFitLongestWord(
      text: 'WWWWWWWWWW',
      style: style,
      maxWidth: 50,
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
    );
    expect(scaled.fontSize, lessThan(20));
  });

  testWidgets('fitTitle off: the font stays', (tester) async {
    await tester.pumpWidget(
      _app(
        const NeoTopBar(
          title: 'Notifications',
          style: NeoTopBarStyle(fitTitle: false, uppercase: false),
        ),
        width: 80,
      ),
    );
    expect(
      tester.widget<Text>(find.text('Notifications')).style!.fontSize,
      _light.typography.title.fontSize,
    );
  });

  testWidgets('on a pushed route, a back button pops it', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        Opener(
          'Open',
          (context) => Navigator.of(context).push(
            PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => NeoTheme(
                data: _light,
                child: const Column(children: [NeoTopBar(title: 'Details')]),
              ),
            ),
          ),
        ),
      ),
    );
    // The first route cannot be left: no back button.
    expect(_back, findsNothing);
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    expect(find.text('DETAILS'), findsOneWidget);
    expect(_back, findsOneWidget);
    await tester.tap(_back);
    await tester.pumpAndSettle();
    expect(find.text('DETAILS'), findsNothing);
    expect(find.text('OPEN'), findsOneWidget);
  });

  testWidgets('automaticallyImplyBack off: no back button', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        Opener(
          'Open',
          (context) => Navigator.of(context).push(
            PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => NeoTheme(
                data: _light,
                child: const Column(
                  children: [
                    NeoTopBar(title: 'Details', automaticallyImplyBack: false),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    expect(_back, findsNothing);
  });

  testWidgets('the title is read as a heading, the back button by its '
      'label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(NeoTopBar(title: 'Profile', backLabel: 'Go back', onBack: () {})),
    );
    expect(
      tester.getSemantics(find.text('PROFILE')),
      matchesSemantics(label: 'PROFILE', isHeader: true),
    );
    expect(find.bySemanticsLabel('Go back'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('right to left: the back button at the right', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: NeoTheme(
            data: _light,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 400,
                child: NeoTopBar(title: 'Home', onBack: () {}),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.getRect(_back).right, 400);
  });

  testWidgets('the style beats the theme', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: NeoTheme(
            data: NeoThemeData.light(
              topBar: const NeoTopBarStyle(
                titleColor: Color(0xFFFF0000),
                minHeight: 80,
              ),
            ),
            child: const Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 400,
                child: NeoTopBar(
                  title: 'Home',
                  style: NeoTopBarStyle(titleColor: Color(0xFF00FF00)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('HOME')).style?.color,
      const Color(0xFF00FF00),
    );
    expect(tester.getSize(find.byType(NeoTopBar)).height, 80);
  });
}
