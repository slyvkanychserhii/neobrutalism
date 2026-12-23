import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

final NeoThemeData _neo = NeoThemeData.light();

Future<Object?>? _result;

Widget _page({
  bool dismissible = true,
  bool drag = true,
  Widget? content,
  bool handle = true,
}) => Opener(
  'Open',
  (context) => _result = showNeoBottomSheet<String>(
    context: context,
    isDismissible: dismissible,
    enableDrag: drag,
    builder: (context) => NeoBottomSheet(
      semanticLabel: 'Share',
      showHandle: handle,
      child:
          content ??
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Share the file'),
              const SizedBox(height: 16),
              NeoButton(
                label: 'Copy link',
                onPressed: () => Navigator.pop(context, 'link'),
              ),
            ],
          ),
    ),
  ),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('OPEN'));
  await tester.pumpAndSettle();
}

Finder get _sheet => find
    .descendant(
      of: find.byType(NeoBottomSheet),
      matching: find.byType(NeoSurfaceBox),
    )
    .first;

void main() {
  setUp(() => _result = null);

  testWidgets('slides up to the bottom; a button pops its result', (
    tester,
  ) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await tester.tap(find.text('OPEN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final halfway = tester.getRect(_sheet);
    await tester.pumpAndSettle();
    final shown = tester.getRect(_sheet);
    expect(halfway.top, greaterThan(shown.top));
    // On the bottom, past its margin.
    // On the screen's bottom edge, its border there past it.
    expect(shown.bottom, 600 + _neo.metrics.borderWidth);
    // Centered, at its max width.
    expect(shown.center.dx, 400);
    expect(shown.width, 640);

    await tester.tap(find.text('COPY LINK'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoBottomSheet), findsNothing);
    expect(await _result, 'link');
  });

  testWidgets('a tap on the scrim, or Escape, closes it', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(NeoBottomSheet), findsNothing);
    expect(await _result, isNull);

    await _open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(NeoBottomSheet), findsNothing);
  });

  testWidgets('not dismissible: the scrim and Escape do nothing', (
    tester,
  ) async {
    await tester.pumpWidget(navigatorApp(_page(dismissible: false)));
    await _open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(NeoBottomSheet), findsOneWidget);
  });

  testWidgets('a drag down past half closes it; a short one springs back', (
    tester,
  ) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    final shown = tester.getRect(_sheet);

    // Past the slop of a drag, it follows the finger.
    final gesture = await tester.startGesture(shown.center);
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    final before = tester.getRect(_sheet).top;
    await gesture.moveBy(const Offset(0, 20));
    await tester.pump();
    expect(tester.getRect(_sheet).top, closeTo(before + 20, 0.5));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.byType(NeoBottomSheet), findsOneWidget);
    expect(tester.getRect(_sheet), shown);

    await tester.timedDrag(
      find.text('Share the file'),
      Offset(0, shown.height * 0.7),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NeoBottomSheet), findsNothing);
  });

  testWidgets('a fling down closes it', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    await tester.fling(find.text('Share the file'), const Offset(0, 60), 1500);
    await tester.pumpAndSettle();
    expect(find.byType(NeoBottomSheet), findsNothing);
  });

  testWidgets('without drag it does not move', (tester) async {
    await tester.pumpWidget(navigatorApp(_page(drag: false)));
    await _open(tester);
    final shown = tester.getRect(_sheet);
    await tester.drag(find.text('Share the file'), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(tester.getRect(_sheet), shown);
  });

  testWidgets('sits on the keyboard', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(bottom: 30)
      ..viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    expect(tester.getRect(_sheet).bottom, 800 - 300 + _neo.metrics.borderWidth);
  });

  testWidgets('on a phone it spans the screen, its content clear of the '
      'system padding', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(bottom: 30);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    final sheet = tester.getRect(_sheet);
    final border = _neo.metrics.borderWidth;
    // The side and bottom borders lie past the screen's edges.
    expect(sheet.left, -border);
    expect(sheet.right, 400 + border);
    expect(sheet.bottom, 800 + border);
    // The sheet covers the system padding; its content stays above it.
    final link = tester.getRect(find.byType(NeoButton).last);
    expect(link.bottom, lessThanOrEqualTo(800 - 30 - _neo.spacing.lg));
  });

  testWidgets('long content takes at most nine tenths of the screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      navigatorApp(
        _page(
          content: ListView(
            shrinkWrap: true,
            children: [for (var i = 0; i < 100; i++) Text('Line $i')],
          ),
        ),
      ),
    );
    await _open(tester);
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(_sheet).height,
      lessThanOrEqualTo(600 * 0.9 + _neo.metrics.borderWidth + 0.01),
    );
  });

  testWidgets('shows the handle unless told not to', (tester) async {
    Finder handle() => find.descendant(
      of: find.byType(NeoBottomSheet),
      matching: find.byWidgetPredicate(
        (w) => w is SizedBox && w.width == 40 && w.height == 4,
      ),
    );
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    expect(handle(), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await tester.pumpWidget(navigatorApp(_page(handle: false)));
    await _open(tester);
    expect(handle(), findsNothing);
  });

  testWidgets('looks like the kit, with the page\u2019s theme', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        _page(),
        theme: _neo.copyWith(
          sheet: const NeoSheetStyle(backgroundColor: Color(0xFF00FF00)),
        ),
      ),
    );
    await _open(tester);
    final box = tester.renderObject<RenderNeoSurface>(_sheet);
    expect(box.color, const Color(0xFF00FF00));
    expect(box.borderColor, _neo.colors.border);
    final barrier = tester.widget<ModalBarrier>(find.byType(ModalBarrier).last);
    expect(barrier.color, _neo.colors.scrim);
  });

  testWidgets('is read as a named route', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(navigatorApp(_page()));
    await _open(tester);
    final node = tester.getSemantics(
      find
          .descendant(
            of: find.byType(NeoBottomSheet),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(node.label, 'Share');
    expect(node.flagsCollection.scopesRoute, isTrue);
    expect(node.flagsCollection.namesRoute, isTrue);
    handle.dispose();
  });
}
