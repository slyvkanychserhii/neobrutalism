import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism/src/components/menu/menu_core.dart';

import '../helpers/navigator_app.dart';

final NeoThemeData _light = NeoThemeData.light();
final NeoColors _c = _light.colors;

const List<NeoMenuItem<String>> _items = [
  NeoMenuItem(value: 'edit', label: 'Edit', icon: NeoIcons.edit),
  NeoMenuItem(value: 'share', label: 'Share', icon: NeoIcons.share),
  NeoMenuItem(value: 'archive', label: 'Archive', enabled: false),
  NeoMenuItem(
    value: 'delete',
    label: 'Delete',
    icon: NeoIcons.delete,
    destructive: true,
  ),
];

Widget _app(List<String> log, {Alignment alignment = Alignment.topRight}) =>
    navigatorApp(
      Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: NeoMenuButton<String>(
            semanticLabel: 'More',
            items: _items,
            onSelected: log.add,
          ),
        ),
      ),
    );

Finder get _menu => find.byType(NeoMenuPanel);
Finder get _button => find.byType(NeoIconButton);

void main() {
  testWidgets('a tap opens the menu under the button, aligned to its end', (
    tester,
  ) async {
    await tester.pumpWidget(_app([]));
    expect(_menu, findsNothing);
    expect(find.byIcon(NeoIcons.moreVert), findsOneWidget);
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(_menu, findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    final button = tester.getRect(_button);
    final menu = tester.getRect(
      find.descendant(of: _menu, matching: find.byType(NeoSurfaceBox)).first,
    );
    expect(menu.right, moreOrLessEquals(button.right - 4, epsilon: 4.5));
    expect(menu.top, greaterThan(button.bottom));
    expect(menu.width, greaterThanOrEqualTo(180));
  });

  testWidgets('choosing an entry closes the menu and reports its value', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(_app(log));
    await tester.tap(_button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(log, ['share']);
    expect(_menu, findsNothing);
  });

  testWidgets('a disabled entry cannot be chosen', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(_app(log));
    await tester.tap(_button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(log, isEmpty);
    expect(_menu, findsOneWidget);
  });

  testWidgets('a tap outside closes it with nothing chosen', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(_app(log));
    await tester.tap(_button);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 580));
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
    expect(log, isEmpty);
  });

  testWidgets('the keyboard: the first entry focused, arrows move, Enter '
      'chooses, Escape closes', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(_app(log));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_menu, findsOneWidget);
    // Down from Edit: Share, then over disabled Archive to Delete.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(log, ['delete']);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_menu, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
    expect(log, ['delete']);
  });

  testWidgets('a destructive entry has a red icon, its text stays ink', (
    tester,
  ) async {
    await tester.pumpWidget(_app([]));
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Icon>(find.byIcon(NeoIcons.delete)).color,
      _c.dangerText,
    );
    expect(tester.widget<Text>(find.text('Delete')).style?.color, _c.onSurface);
  });

  testWidgets('above the button when there is no room below', (tester) async {
    await tester.pumpWidget(_app([], alignment: Alignment.bottomRight));
    await tester.tap(_button);
    await tester.pumpAndSettle();
    final button = tester.getRect(_button);
    final menu = tester.getRect(
      find.descendant(of: _menu, matching: find.byType(NeoSurfaceBox)).first,
    );
    expect(menu.bottom, lessThan(button.top));
  });

  testWidgets('without entries, or disabled, the button does nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      navigatorApp(
        Center(
          child: NeoMenuButton<String>(
            semanticLabel: 'More',
            items: _items,
            enabled: false,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
  });

  testWidgets('the entries are read as buttons', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app([]));
    expect(find.bySemanticsLabel('More'), findsOneWidget);
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Edit')),
      matchesSemantics(
        label: 'Edit',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        isFocused: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });
}
