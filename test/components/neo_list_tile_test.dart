import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';
import '../helpers/navigator_app.dart';

final NeoThemeData _light = NeoThemeData.light();
final NeoColors _c = _light.colors;
const Color _clear = Color(0x00000000);

Widget _app(Widget child) => testApp(SizedBox(width: 360, child: child));

Color _fill(WidgetTester tester) => tester
    .widget<ColoredBox>(
      find
          .descendant(
            of: find.byType(NeoListTile),
            matching: find.byType(ColoredBox),
          )
          .first,
    )
    .color;

Color? _color(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  testWidgets('shows the icon, the title, the subtitle and the value', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const NeoListTile(
          icon: NeoIcons.notifications,
          title: 'Reminders',
          subtitle: 'Every morning',
          value: '07:00',
        ),
      ),
    );
    expect(find.byIcon(NeoIcons.notifications), findsOneWidget);
    expect(_color(tester, 'Reminders'), _c.onSurface);
    expect(_color(tester, 'Every morning'), _c.onSurfaceMuted);
    expect(_color(tester, '07:00'), _c.onSurfaceMuted);
    expect(
      tester.widget<Text>(find.text('Reminders')).style?.fontWeight,
      _light.typography.bodyStrong.fontWeight,
    );
    // No chevron without a tap.
    expect(find.byIcon(NeoIcons.chevronRight), findsNothing);
  });

  testWidgets('with onTap: a chevron, a tap calls it', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        NeoListTile(title: 'Language', value: 'English', onTap: () => taps++),
      ),
    );
    expect(find.byIcon(NeoIcons.chevronRight), findsOneWidget);
    // At least the tap target.
    expect(tester.getSize(find.byType(NeoListTile)).height, 56);
    await tester.tap(find.text('Language'));
    await tester.pump(_light.motion.pressHold);
    expect(taps, 1);
  });

  testWidgets('a trailing widget replaces the value and the chevron', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        NeoListTile(
          title: 'Wi-Fi',
          value: 'On',
          onTap: () {},
          trailing: const Text('END'),
        ),
      ),
    );
    expect(find.text('END'), findsOneWidget);
    expect(find.text('On'), findsNothing);
    expect(find.byIcon(NeoIcons.chevronRight), findsNothing);
  });

  testWidgets('a leading widget, such as an avatar', (tester) async {
    await tester.pumpWidget(
      _app(
        const NeoListTile(
          leading: NeoAvatar(
            semanticLabel: 'Ann',
            initials: 'A',
            size: NeoAvatarSize.small,
          ),
          title: 'Ann',
        ),
      ),
    );
    expect(find.byType(NeoAvatar), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Ann')).dx -
          tester.getTopRight(find.byType(NeoAvatar)).dx,
      _light.spacing.sm,
    );
  });

  testWidgets('hovered or pressed: the accent', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpWidget(
      _app(NeoListTile(title: 'Help', subtitle: 'FAQ', onTap: () {})),
    );
    expect(_fill(tester), _clear);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Help')));
    await tester.pump();
    await tester.pump();
    expect(_fill(tester), _c.accent);
    expect(_color(tester, 'Help'), _c.onAccent);
    expect(_color(tester, 'FAQ'), _c.onAccent);
  });

  testWidgets('destructive: the icon in the danger text color', (tester) async {
    await tester.pumpWidget(
      _app(
        NeoListTile(
          icon: NeoIcons.delete,
          title: 'Delete account',
          destructive: true,
          onTap: () {},
        ),
      ),
    );
    expect(
      tester.widget<Icon>(find.byIcon(NeoIcons.delete)).color,
      _c.dangerText,
    );
    expect(_color(tester, 'Delete account'), _c.onSurface);
  });

  testWidgets('disabled: no taps, greyed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(NeoListTile(title: 'Sync', enabled: false, onTap: () => taps++)),
    );
    await tester.tap(find.text('Sync'));
    await tester.pump();
    expect(taps, 0);
    expect(_color(tester, 'Sync'), _c.onDisabled);
  });

  testWidgets('read as one piece; a button with onTap', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const Column(
          children: [NeoListTile(title: 'Version', value: '1.0')],
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Version')),
      matchesSemantics(label: 'Version\n1.0'),
    );
    await tester.pumpWidget(
      _app(NeoListTile(title: 'Language', value: 'English', onTap: () {})),
    );
    expect(
      tester.getSemantics(find.text('Language')),
      matchesSemantics(
        label: 'Language\nEnglish',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('the focus ring shows inside the row', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        Center(
          child: SizedBox(
            width: 360,
            child: NeoListTile(title: 'Language', onTap: () {}),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump();
    final ring = find.descendant(
      of: find.byType(NeoListTile),
      matching: find.byType(DecoratedBox),
    );
    expect(ring, findsOneWidget);
    expect(
      tester.getRect(ring),
      tester.getRect(find.byType(NeoListTile)).deflate(3),
    );
  });

  testWidgets('a group: a title in capitals, rows in a bordered box split '
      'by lines', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const NeoListGroup(
          title: 'Account',
          children: [
            NeoListTile(title: 'Name'),
            NeoListTile(title: 'Email'),
            NeoListTile(title: 'Phone'),
          ],
        ),
      ),
    );
    expect(find.text('ACCOUNT'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('ACCOUNT')),
      matchesSemantics(label: 'ACCOUNT', isHeader: true),
    );
    final surface = tester.widget<NeoSurface>(find.byType(NeoSurface));
    expect(surface.borderWidth, 3);
    expect(surface.shadowOffset, _light.metrics.shadowOffsetSmall);
    // Two lines of 2 between three rows of 56.
    final name = tester.getRect(find.byType(NeoListTile).at(0));
    final email = tester.getRect(find.byType(NeoListTile).at(1));
    expect(email.top - name.bottom, 2);
    handle.dispose();
  });

  testWidgets('styles beat the theme', (tester) async {
    await tester.pumpWidget(
      testApp(
        const SizedBox(
          width: 360,
          child: NeoListGroup(
            style: NeoListGroupStyle(borderWidth: 5),
            children: [
              NeoListTile(title: 'A', style: NeoListTileStyle(minHeight: 70)),
            ],
          ),
        ),
        theme: NeoThemeData.light(
          listTile: const NeoListTileStyle(minHeight: 90),
          listGroup: const NeoListGroupStyle(borderWidth: 9, radius: 4),
        ),
      ),
    );
    expect(tester.getSize(find.byType(NeoListTile)).height, 70);
    final surface = tester.widget<NeoSurface>(find.byType(NeoSurface));
    expect(surface.borderWidth, 5);
    expect(surface.radius, 4);
  });
}
