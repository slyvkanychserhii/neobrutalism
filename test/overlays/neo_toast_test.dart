import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

final NeoThemeData _neo = NeoThemeData.light();
final NeoColors _c = _neo.colors;

NeoToastController? _toast;

Widget _page({
  String message = 'Saved',
  NeoToastKind kind = NeoToastKind.info,
  VoidCallback? onAction,
}) => Opener(
  'Show',
  (context) => _toast = showNeoToast(
    context,
    message: message,
    kind: kind,
    actionLabel: onAction == null ? null : 'Undo',
    onAction: onAction,
  ),
);

Future<void> _show(WidgetTester tester) async {
  await tester.tap(find.text('SHOW'));
  await tester.pumpAndSettle();
}

RenderNeoSurface _surface(WidgetTester tester) =>
    tester.renderObject<RenderNeoSurface>(
      find
          .descendant(
            of: find.byType(NeoToast),
            matching: find.byType(NeoSurfaceBox),
          )
          .first,
    );

void main() {
  setUp(() => _toast = null);

  testWidgets('shows at the bottom and closes after its time', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _show(tester);
    expect(find.text('Saved'), findsOneWidget);
    final rect = tester.getRect(
      find
          .descendant(
            of: find.byType(NeoToast),
            matching: find.byType(NeoSurfaceBox),
          )
          .first,
    );
    expect(rect.bottom, 600 - _neo.spacing.md);
    expect(rect.center.dx, 400);
    expect(rect.width, 560);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(NeoToast), findsNothing);
    expect(await _toast!.closed, NeoToastClosedReason.timeout);
  });

  testWidgets('each kind has its colors and icon', (tester) async {
    for (final (kind, bg, fg, icon) in [
      (NeoToastKind.info, _c.surface, _c.onSurface, NeoIcons.info),
      (NeoToastKind.success, _c.success, _c.onSuccess, NeoIcons.checkCircle),
      (NeoToastKind.warning, _c.warning, _c.onWarning, NeoIcons.warning),
      (NeoToastKind.danger, _c.danger, _c.onDanger, NeoIcons.error),
    ]) {
      await tester.pumpWidget(
        navigatorApp(NeoToast(message: kind.name, kind: kind)),
      );
      final box = _surface(tester);
      expect(box.color, bg, reason: kind.name);
      final text = tester.widget<Text>(find.text(kind.name));
      expect(text.style?.color, fg, reason: kind.name);
      expect(find.byIcon(icon), findsOneWidget, reason: kind.name);
    }
  });

  testWidgets('the action runs and closes it', (tester) async {
    var undone = 0;
    await tester.pumpWidget(navigatorApp(_page(onAction: () => undone++)));
    await _show(tester);
    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.byType(NeoToast), findsNothing);
    expect(await _toast!.closed, NeoToastClosedReason.action);
  });

  testWidgets('the close button closes it', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _show(tester);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoToast), findsNothing);
    expect(await _toast!.closed, NeoToastClosedReason.dismissed);
  });

  testWidgets('a swipe sideways closes it', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _show(tester);
    await tester.drag(find.text('Saved'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.byType(NeoToast), findsNothing);
    expect(await _toast!.closed, NeoToastClosedReason.dismissed);
  });

  testWidgets('the controller closes it', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _show(tester);
    expect(_toast!.isShowing, isTrue);
    _toast!.close();
    await tester.pumpAndSettle();
    expect(find.byType(NeoToast), findsNothing);
    expect(_toast!.isShowing, isFalse);
    expect(await _toast!.closed, NeoToastClosedReason.closed);
  });

  testWidgets('a new toast replaces the shown one', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      navigatorApp(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    final first = showNeoToast(context, message: 'First');
    await tester.pumpAndSettle();
    final second = showNeoToast(context, message: 'Second');
    await tester.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    expect(await first.closed, NeoToastClosedReason.closed);
    expect(second.isShowing, isTrue);
    second.close();
    await tester.pumpAndSettle();
  });

  testWidgets('time stops while a pointer is over it', (tester) async {
    await tester.pumpWidget(navigatorApp(_page()));
    await _show(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('Saved')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Saved'), findsOneWidget);

    await mouse.moveTo(const Offset(5, 5));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('with a screen reader, a toast with an action stays', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(accessibleNavigation: true),
        child: navigatorApp(_page(onAction: () {})),
      ),
    );
    await _show(tester);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Saved'), findsOneWidget);
    _toast!.close();
    await tester.pumpAndSettle();
  });

  testWidgets('taps around it reach the page', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      navigatorApp(
        Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
              ),
            ),
            _page(),
          ],
        ),
      ),
    );
    await _show(tester);
    await tester.tapAt(const Offset(5, 5));
    expect(taps, 1);
    expect(find.text('Saved'), findsOneWidget);
    _toast!.close();
    await tester.pumpAndSettle();
  });

  testWidgets('sits above the keyboard', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1
      ..viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(navigatorApp(_page()));
    await _show(tester);
    final rect = tester.getRect(
      find
          .descendant(
            of: find.byType(NeoToast),
            matching: find.byType(NeoSurfaceBox),
          )
          .first,
    );
    expect(rect.bottom, 800 - 300 - _neo.spacing.md);
    _toast!.close();
    await tester.pumpAndSettle();
  });

  testWidgets('is announced as a live region', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(navigatorApp(_page()));
    await _show(tester);
    final node = tester.getSemantics(
      find
          .descendant(
            of: find.byType(NeoToast),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(node.flagsCollection.isLiveRegion, isTrue);
    _toast!.close();
    await tester.pumpAndSettle();
    handle.dispose();
  });

  testWidgets('the style beats the theme, the theme the kind', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        const NeoToast(
          message: 'Hi',
          kind: NeoToastKind.success,
          style: NeoToastStyle(radius: 6),
        ),
        theme: _neo.copyWith(
          toast: const NeoToastStyle(radius: 2, borderColor: Color(0xFF00FF00)),
        ),
      ),
    );
    final box = _surface(tester);
    expect(box.radius, 6);
    expect(box.borderColor, const Color(0xFF00FF00));
    expect(box.color, _c.success);
  });
}
