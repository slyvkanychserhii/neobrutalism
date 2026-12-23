import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

final NeoThemeData _light = NeoThemeData.light();
final NeoColors _c = _light.colors;

Widget _target(String message, {String label = 'Target', bool below = true}) =>
    NeoTooltip(
      message: message,
      preferBelow: below,
      child: SizedBox(
        key: ValueKey(label),
        width: 100,
        height: 40,
        child: Text(label),
      ),
    );

Future<TestGesture> _hover(WidgetTester tester, Finder finder) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(finder));
  await tester.pump();
  return mouse;
}

void main() {
  testWidgets('a mouse resting on the child shows it after a wait; leaving '
      'hides it', (tester) async {
    await tester.pumpWidget(overlayApp(_target('Copy link')));
    final mouse = await _hover(tester, find.text('Target'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Copy link'), findsNothing);
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Copy link'), findsOneWidget);
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(find.text('Copy link'), findsNothing);
  });

  testWidgets('leaving before the wait shows nothing', (tester) async {
    await tester.pumpWidget(overlayApp(_target('Copy link')));
    final mouse = await _hover(tester, find.text('Target'));
    await tester.pump(const Duration(milliseconds: 200));
    await mouse.moveTo(Offset.zero);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Copy link'), findsNothing);
  });

  testWidgets('a long press shows it, it hides a while after the finger '
      'lifts', (tester) async {
    await tester.pumpWidget(overlayApp(_target('Copy link')));
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Target')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    expect(find.text('Copy link'), findsOneWidget);
    await finger.up();
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('Copy link'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Copy link'), findsNothing);
  });

  testWidgets('a quick tap reaches the child and shows nothing', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      overlayApp(
        NeoTooltip(
          message: 'Copy link',
          child: NeoButton(label: 'Copy', onPressed: () => taps++),
        ),
      ),
    );
    await tester.tap(find.text('COPY'));
    await tester.pump(_light.motion.pressHold);
    expect(taps, 1);
    expect(find.text('Copy link'), findsNothing);
  });

  testWidgets('under the child, centred, in the inverse colors', (
    tester,
  ) async {
    await tester.pumpWidget(overlayApp(_target('Copy link')));
    await _hover(tester, find.text('Target'));
    await tester.pump(const Duration(milliseconds: 600));
    final child = tester.getRect(find.byKey(const ValueKey('Target')));
    final tip = tester.getRect(find.byType(NeoSurface));
    expect(tip.top, child.bottom + _light.spacing.xs);
    // The box is centred; its shadow lies to the end.
    final box = tester.getRect(find.byType(NeoSurfaceBox));
    expect(box.top, tip.top);
    final surface = tester.widget<NeoSurface>(find.byType(NeoSurface));
    expect(surface.color, _c.inverse);
    expect(
      tester.widget<Text>(find.text('Copy link')).style?.color,
      _c.onInverse,
    );
    expect(tip.center.dx, closeTo(child.center.dx + 2, 2.5));
  });

  testWidgets('above the child when there is no room below', (tester) async {
    await tester.pumpWidget(
      overlayApp(_target('Copy link'), alignment: Alignment.bottomCenter),
    );
    await _hover(tester, find.text('Target'));
    await tester.pump(const Duration(milliseconds: 600));
    final child = tester.getRect(find.byKey(const ValueKey('Target')));
    final tip = tester.getRect(find.byType(NeoSurface));
    expect(tip.bottom, child.top - _light.spacing.xs);
  });

  testWidgets('kept within the screen at its edges', (tester) async {
    await tester.pumpWidget(
      overlayApp(
        _target('A rather long message for a tooltip'),
        alignment: Alignment.topLeft,
      ),
    );
    await _hover(tester, find.text('Target'));
    await tester.pump(const Duration(milliseconds: 600));
    final tip = tester.getRect(find.byType(NeoSurface));
    expect(tip.left, _light.spacing.xs);
  });

  testWidgets('one at a time', (tester) async {
    await tester.pumpWidget(
      overlayApp(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _target('First', label: 'One'),
            _target('Second', label: 'Two'),
          ],
        ),
      ),
    );
    final first = await tester.startGesture(tester.getCenter(find.text('One')));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    await first.up();
    expect(find.text('First'), findsOneWidget);
    final second = await tester.startGesture(
      tester.getCenter(find.text('Two')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    await second.up();
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets("read as the child's tooltip", (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      overlayApp(
        NeoTooltip(
          message: 'Copy link',
          child: NeoIconButton(
            icon: const Icon(NeoIcons.share),
            semanticLabel: 'Share',
            onPressed: () {},
          ),
        ),
      ),
    );
    final node = tester.getSemantics(find.byType(NeoTooltip));
    expect(node.tooltip, 'Copy link');
    expect(tester.getSemantics(find.byType(NeoIconButton)).label, 'Share');
    handle.dispose();
  });

  testWidgets('the style beats the theme', (tester) async {
    await tester.pumpWidget(
      overlayApp(
        const NeoTooltip(
          message: 'Hi',
          style: NeoTooltipStyle(backgroundColor: Color(0xFF00FF00)),
          child: SizedBox(width: 100, height: 40, child: Text('Target')),
        ),
        theme: NeoThemeData.light(
          tooltip: const NeoTooltipStyle(
            backgroundColor: Color(0xFFFF0000),
            gap: 20,
          ),
        ),
      ),
    );
    await _hover(tester, find.text('Target'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      tester.widget<NeoSurface>(find.byType(NeoSurface)).color,
      const Color(0xFF00FF00),
    );
    expect(
      tester.getRect(find.byType(NeoSurface)).top,
      tester.getRect(find.text('Target')).top + 40 + 20,
    );
  });
}
