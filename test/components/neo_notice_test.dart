import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

Widget _wrap(Widget notice) => navigatorApp(
  Align(
    alignment: Alignment.topCenter,
    child: SizedBox(width: 320, child: notice),
  ),
);

Color? _iconBlock(WidgetTester tester) =>
    (tester
                .widget<Container>(
                  find
                      .ancestor(
                        of: find.byType(Icon).first,
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration)
        .color;

void main() {
  testWidgets('title in capitals, message, an icon for the kind', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const NeoNotice(title: 'New version', message: 'Restart it.')),
    );
    expect(find.text('NEW VERSION'), findsOneWidget);
    expect(find.text('Restart it.'), findsOneWidget);
    expect(find.byIcon(NeoIcons.info), findsOneWidget);
    expect(find.byIcon(NeoIcons.close), findsNothing);
  });

  testWidgets('each kind has its icon and colors', (tester) async {
    final c = NeoThemeData.light().colors;
    for (final (kind, icon, fill) in [
      (NeoNoticeKind.info, NeoIcons.info, c.primary),
      (NeoNoticeKind.tip, NeoIcons.lightbulbOutline, c.accent),
      (NeoNoticeKind.success, NeoIcons.checkCircleOutline, c.success),
      (NeoNoticeKind.warning, NeoIcons.warningAmber, c.warning),
      (NeoNoticeKind.danger, NeoIcons.errorOutline, c.danger),
    ]) {
      await tester.pumpWidget(_wrap(NeoNotice(kind: kind, message: 'M')));
      expect(find.byIcon(icon), findsOneWidget, reason: '$kind');
      expect(_iconBlock(tester), fill, reason: '$kind');
    }
  });

  testWidgets("its own icon and colors over the kind's", (tester) async {
    await tester.pumpWidget(
      _wrap(
        const NeoNotice(
          message: 'M',
          icon: NeoIcons.trendingUp,
          color: Color(0xFF00FF00),
          foregroundColor: Color(0xFF0000FF),
        ),
      ),
    );
    expect(_iconBlock(tester), const Color(0xFF00FF00));
    expect(
      tester.widget<Icon>(find.byIcon(NeoIcons.trendingUp)).color,
      const Color(0xFF0000FF),
    );
  });

  testWidgets("the texts keep the surface's ink whatever the kind", (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const NeoNotice(kind: NeoNoticeKind.danger, title: 'T', message: 'M'),
      ),
    );
    final ink = NeoThemeData.light().colors.onSurface;
    expect(tester.widget<Text>(find.text('T')).style?.color, ink);
    expect(tester.widget<Text>(find.text('M')).style?.color, ink);
  });

  testWidgets('an action under the message', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        NeoNotice(
          message: 'M',
          action: NeoLinkButton(label: 'Manage', onPressed: () => taps++),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('MANAGE')).dy,
      greaterThan(tester.getBottomLeft(find.text('M')).dy),
    );
    await tester.tap(find.text('MANAGE'));
    expect(taps, 1);
  });

  testWidgets('the close button: tap, keyboard, a 44 target', (tester) async {
    var closed = 0;
    await tester.pumpWidget(
      _wrap(NeoNotice(message: 'M', onClose: () => closed++)),
    );
    final button = find.ancestor(
      of: find.byIcon(NeoIcons.close),
      matching: find.byType(NeoInteraction),
    );
    expect(tester.getSize(button), const Size.square(44));
    await tester.tap(button);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 200));
    expect(closed, 2);
  });

  testWidgets('read as one block with a close button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        NeoNotice(
          title: 'Tip',
          message: 'Hold it.',
          onClose: () {},
          closeLabel: 'Закрыть',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Закрыть'), findsOneWidget);
    expect(find.bySemanticsLabel('TIP\nHold it.'), findsOneWidget);
    handle.dispose();
  });
}
