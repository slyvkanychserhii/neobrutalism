import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

final NeoColors _c = NeoThemeData.light().colors;

Future<Object?>? _result;

/// Opens a confirm dialog that pops `true` from "Delete", `false` from
/// "Cancel".
Widget _page({bool dismissible = true, NeoDialogStyle? style}) => Opener(
  'Open',
  (context) => _result = showNeoDialog<bool>(
    context: context,
    barrierDismissible: dismissible,
    builder: (context) => NeoDialog(
      icon: const Icon(NeoIcons.delete),
      title: const Text('Delete the file?'),
      content: const Text('It cannot be brought back.'),
      semanticLabel: 'Delete the file?',
      style: style,
      actions: [
        NeoButton.secondary(
          label: 'Cancel',
          onPressed: () => Navigator.pop(context, false),
        ),
        NeoButton.danger(
          label: 'Delete',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  ),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('OPEN'));
  await tester.pumpAndSettle();
}

RenderNeoSurface _dialogSurface(WidgetTester tester) =>
    tester.renderObject<RenderNeoSurface>(
      find
          .descendant(
            of: find.byType(NeoDialog),
            matching: find.byType(NeoSurfaceBox),
          )
          .first,
    );

void main() {
  setUp(() => _result = null);

  testWidgets('shows the title, content and actions; an action pops its '
      'result', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    expect(find.text('Delete the file?'), findsOneWidget);
    expect(find.text('It cannot be brought back.'), findsOneWidget);
    expect(find.byIcon(NeoIcons.delete), findsOneWidget);

    await tester.tap(find.text('DELETE'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoDialog), findsNothing);
    expect(await _result, isTrue);
  });

  testWidgets('the actions sit at the end, in order', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    final cancel = tester.getRect(find.text('CANCEL'));
    final delete = tester.getRect(find.text('DELETE'));
    final dialog = tester.getRect(find.byType(NeoSurfaceBox).last);
    expect(cancel.left, lessThan(delete.left));
    expect(dialog.right - delete.right, lessThan(60));
  });

  testWidgets('a tap on the scrim closes it with null', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(NeoDialog), findsNothing);
    expect(await _result, isNull);
  });

  testWidgets('Escape closes it', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(NeoDialog), findsNothing);
  });

  testWidgets('not dismissible: the scrim and Escape do nothing', (
    tester,
  ) async {
    await tester.pumpWidget(navigatorApp(_page(dismissible: false)));
    await _open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(NeoDialog), findsOneWidget);
  });

  testWidgets('the focus stays inside, and comes back when it closes', (
    tester,
  ) async {
    await tester.pumpWidget(navigatorApp(_page()));
    // Open from the keyboard: the opener has the focus.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final opener = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(NeoDialog), findsOneWidget);

    // Tab goes round the two actions only.
    final seen = <FocusNode?>{};
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focus = FocusManager.instance.primaryFocus;
      expect(
        focus?.context?.findAncestorWidgetOfExactType<NeoDialog>(),
        isNotNull,
      );
      seen.add(focus);
    }
    expect(seen, hasLength(2));

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus, opener);
  });

  testWidgets("the scrim is the theme's scrim", (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    final barrier = tester.widget<ModalBarrier>(find.byType(ModalBarrier).last);
    expect(barrier.color, _c.scrim);
  });

  testWidgets("looks like the kit, with the page's theme", (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        _page(),
        theme: NeoThemeData.light().copyWith(
          dialog: const NeoDialogStyle(backgroundColor: Color(0xFF00FF00)),
        ),
      ),
    );
    await _open(tester);
    final box = _dialogSurface(tester);
    expect(box.color, const Color(0xFF00FF00));
    expect(box.borderColor, _c.border);
    expect(box.shadowOffset, NeoThemeData.light().metrics.shadowOffset);
  });

  testWidgets('the widget style beats the theme', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        _page(style: const NeoDialogStyle(radius: 6)),
        theme: NeoThemeData.light().copyWith(
          dialog: const NeoDialogStyle(radius: 2),
        ),
      ),
    );
    await _open(tester);
    expect(_dialogSurface(tester).radius, 6);
  });

  testWidgets('long content scrolls on a small screen', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 300)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      navigatorApp(
        Opener(
          'Open',
          (context) => showNeoDialog<void>(
            context: context,
            builder: (context) => NeoDialog(
              title: const Text('Terms'),
              content: Text('Long text. ' * 200),
              actions: [
                NeoButton(label: 'OK', onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
        ),
      ),
    );
    await _open(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('OK'), findsOneWidget);
    final ok = tester.getRect(find.text('OK'));
    expect(ok.bottom, lessThanOrEqualTo(300));
    expect(
      find.descendant(
        of: find.byType(NeoDialog),
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
    );
  });

  testWidgets('no wider than its max width', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    expect(_dialogSurface(tester).size.width, 560);
  });

  testWidgets('is read as a named route', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    expect(find.bySemanticsLabel('Delete the file?'), findsWidgets);
    final node = tester.getSemantics(
      find
          .descendant(
            of: find.byType(NeoDialog),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(node.flagsCollection.scopesRoute, isTrue);
    expect(node.flagsCollection.namesRoute, isTrue);
    handle.dispose();
  });

  testWidgets('with reduced motion it shows at once', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: navigatorApp(_page()),
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.byType(NeoDialog), findsOneWidget);
  });
}
