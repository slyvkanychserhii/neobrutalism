import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

const _fill = Color(0xFFFFFFFF);
const _border = Color(0xFF111111);
const _shadow = Color(0xFF222222);
const _focus = Color(0xFF1A4BFF);

NeoSurfaceBox _box({
  Widget? child = const SizedBox(width: 50, height: 20),
  Color color = _fill,
  double radius = 0,
  Offset shadowOffset = const Offset(6, 6),
  Offset? shadowSpace,
  bool pressed = false,
  double pressDepth = 1,
  Color? focusColor,
  Clip clipBehavior = Clip.none,
}) => NeoSurfaceBox(
  color: color,
  borderColor: _border,
  borderWidth: 3,
  radius: radius,
  shadowColor: _shadow,
  shadowOffset: shadowOffset,
  shadowSpace: shadowSpace,
  pressed: pressed,
  pressDepth: pressDepth,
  focusColor: focusColor,
  clipBehavior: clipBehavior,
  child: child,
);

RenderNeoSurface _render(WidgetTester tester) =>
    tester.renderObject<RenderNeoSurface>(find.byType(NeoSurfaceBox));

RRect _r(double l, double t, double r, double b, [double radius = 0]) =>
    RRect.fromLTRBR(l, t, r, b, Radius.circular(radius));

void main() {
  group('layout', () {
    testWidgets('the size is the box plus room for its shadow', (tester) async {
      await tester.pumpWidget(testApp(_box()));
      final box = _render(tester);
      // 50 × 20 child, 3 px border, 6 px shadow.
      expect(box.size, const Size(62, 32));
      expect(box.boxRect, const Rect.fromLTRB(0, 0, 56, 26));
      expect(
        tester.getTopLeft(find.byType(SizedBox)) -
            tester.getTopLeft(find.byType(NeoSurfaceBox)),
        const Offset(3, 3),
      );
    });

    testWidgets('a shadow to the left keeps its room on the left', (
      tester,
    ) async {
      await tester.pumpWidget(testApp(_box(shadowOffset: const Offset(-6, 4))));
      final box = _render(tester);
      expect(box.size, const Size(62, 30));
      expect(box.boxRect, const Rect.fromLTRB(6, 0, 62, 26));
      expect(
        tester.getTopLeft(find.byType(SizedBox)) -
            tester.getTopLeft(find.byType(NeoSurfaceBox)),
        const Offset(9, 3),
      );
      expect(
        box,
        paints
          ..rrect(rrect: _r(0, 4, 56, 30), color: _shadow)
          ..rrect(rrect: _r(6, 0, 62, 26), color: _border),
      );
    });

    testWidgets('tight constraints include the shadow', (tester) async {
      await tester.pumpWidget(
        testApp(SizedBox(width: 100, height: 40, child: _box())),
      );
      final box = _render(tester);
      expect(box.size, const Size(100, 40));
      expect(box.boxRect, const Rect.fromLTRB(0, 0, 94, 34));
    });

    testWidgets('without a child is the border and the shadow room', (
      tester,
    ) async {
      await tester.pumpWidget(testApp(_box(child: null)));
      expect(_render(tester).size, const Size(12, 12));
    });

    testWidgets('intrinsics and dry layout add border and shadow room', (
      tester,
    ) async {
      await tester.pumpWidget(testApp(_box()));
      final box = _render(tester);
      expect(box.getMinIntrinsicWidth(double.infinity), 62);
      expect(box.getMaxIntrinsicHeight(double.infinity), 32);
      expect(
        box.getDryLayout(const BoxConstraints(maxWidth: 200, maxHeight: 200)),
        const Size(62, 32),
      );
    });

    testWidgets('shadowSpace sets the room; shadowOffset only repaints', (
      tester,
    ) async {
      await tester.pumpWidget(testApp(_box(shadowSpace: const Offset(6, 6))));
      final box = _render(tester)..shadowOffset = const Offset(8, 8);
      expect(box.debugNeedsLayout, isFalse);
      expect(box.debugNeedsPaint, isTrue);
      await tester.pump();
      expect(box.size, const Size(62, 32));
      // The longer shadow is painted 2 px past the bounds.
      expect(box, paints..rrect(rrect: _r(8, 8, 64, 34), color: _shadow));
      expect(box.paintBounds, const Rect.fromLTRB(0, 0, 64, 34));

      box.shadowSpace = Offset.zero;
      expect(box.debugNeedsLayout, isTrue);
      await tester.pump();
      expect(box.size, const Size(56, 26));
    });

    testWidgets('passes the child baseline through', (tester) async {
      const style = TextStyle(fontSize: 10, height: 1);
      await tester.pumpWidget(
        testApp(
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text('Out', style: style),
              _box(child: const Text('In', style: style)),
            ],
          ),
        ),
      );
      expect(
        tester.getTopLeft(find.text('In')).dy,
        tester.getTopLeft(find.text('Out')).dy,
      );
      expect(
        _render(tester).getDryBaseline(
          const BoxConstraints(maxWidth: 100, maxHeight: 100),
          TextBaseline.alphabetic,
        ),
        isNotNull,
      );
    });
  });

  group('paint', () {
    testWidgets('a focus ring over a child that pushes layers', (tester) async {
      // Regression: the ring was drawn on the canvas taken before the
      // child, which a layer-pushing child (a text field) had ended.
      await tester.pumpWidget(
        testApp(
          _box(
            focusColor: _focus,
            child: const RepaintBoundary(
              child: SizedBox(width: 50, height: 20),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('shadow, border, fill', (tester) async {
      await tester.pumpWidget(testApp(_box()));
      expect(
        _render(tester),
        paints
          ..rrect(rrect: _r(6, 6, 62, 32), color: _shadow)
          ..rrect(rrect: _r(0, 0, 56, 26), color: _border)
          ..rrect(rrect: _r(3, 3, 53, 23), color: _fill),
      );
    });

    testWidgets('caps the radius at half the shorter side', (tester) async {
      await tester.pumpWidget(testApp(_box(radius: 100)));
      expect(
        _render(tester),
        paints
          ..rrect(rrect: _r(6, 6, 62, 32, 13), color: _shadow)
          ..rrect(rrect: _r(0, 0, 56, 26, 13), color: _border)
          ..rrect(rrect: _r(3, 3, 53, 23, 10), color: _fill),
      );
    });

    testWidgets('a translucent fill keeps the border a ring and has no '
        'shadow under it', (tester) async {
      const glass = Color(0x80FFFFFF);
      await tester.pumpWidget(testApp(_box(color: glass)));
      expect(
        _render(tester),
        paints
          ..path(
            color: _shadow,
            includes: const [Offset(59, 29), Offset(10, 29), Offset(59, 10)],
            excludes: const [Offset(30, 15), Offset(54, 24)],
          )
          ..drrect(
            outer: _r(0, 0, 56, 26),
            inner: _r(3, 3, 53, 23),
            color: _border,
          )
          ..rrect(rrect: _r(3, 3, 53, 23), color: glass),
      );
    });

    testWidgets('no shadow for a zero offset', (tester) async {
      await tester.pumpWidget(testApp(_box(shadowOffset: Offset.zero)));
      expect(_render(tester), paintsExactlyCountTimes(#drawRRect, 2));
    });

    testWidgets('the focus ring surrounds the box', (tester) async {
      await tester.pumpWidget(testApp(_box(focusColor: _focus)));
      // Around box and shadow (0..62 × 0..32), out by the gap 3 plus half
      // of the 3 px stroke.
      expect(
        _render(tester),
        paints
          ..rrect(color: _shadow)
          ..rrect(color: _border)
          ..rrect(color: _fill)
          ..rrect(
            rrect: _r(-4.5, -4.5, 66.5, 36.5),
            color: _focus,
            style: PaintingStyle.stroke,
            strokeWidth: 3,
          ),
      );
    });

    testWidgets('the focus ring follows rounded corners', (tester) async {
      await tester.pumpWidget(testApp(_box(radius: 8, focusColor: _focus)));
      expect(
        _render(tester),
        paints
          ..rrect(color: _shadow)
          ..rrect(color: _border)
          ..rrect(color: _fill)
          ..rrect(rrect: _r(-4.5, -4.5, 66.5, 36.5, 12.5), color: _focus),
      );
    });

    testWidgets('clips the child to the inside of the border', (tester) async {
      await tester.pumpWidget(
        testApp(_box(radius: 8, clipBehavior: Clip.antiAlias)),
      );
      expect(
        _render(tester),
        paints
          ..rrect(color: _shadow)
          ..rrect(color: _border)
          ..rrect(color: _fill)
          ..clipRRect(rrect: _r(3, 3, 53, 23, 5)),
      );
    });

    testWidgets('paint bounds include the shadow and the focus ring', (
      tester,
    ) async {
      await tester.pumpWidget(testApp(_box()));
      expect(_render(tester).paintBounds, const Rect.fromLTRB(0, 0, 62, 32));

      await tester.pumpWidget(
        testApp(_box(shadowOffset: const Offset(-4, 2), focusColor: _focus)),
      );
      expect(_render(tester).paintBounds, const Rect.fromLTRB(-6, -6, 66, 34));
    });
  });

  group('pressed', () {
    testWidgets('covers the shadow and skips painting it', (tester) async {
      await tester.pumpWidget(testApp(_box(pressed: true)));
      expect(
        _render(tester),
        paints
          ..rrect(rrect: _r(6, 6, 62, 32), color: _border)
          ..rrect(rrect: _r(9, 9, 59, 29), color: _fill),
      );
      expect(_render(tester), paintsExactlyCountTimes(#drawRRect, 2));
    });

    testWidgets('pressDepth moves it part of the way, with no shadow', (
      tester,
    ) async {
      await tester.pumpWidget(testApp(_box(pressed: true, pressDepth: 0.5)));
      expect(
        _render(tester),
        paints
          ..rrect(rrect: _r(3, 3, 59, 29), color: _border)
          ..rrect(rrect: _r(6, 6, 56, 26), color: _fill),
      );
      expect(_render(tester), paintsExactlyCountTimes(#drawRRect, 2));
    });

    testWidgets('the move is rounded to whole device pixels', (tester) async {
      Future<Offset> shift(double ratio) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(devicePixelRatio: ratio),
            child: _box(pressed: true, pressDepth: 0.3),
          ),
        );
        return _render(tester).pressShift;
      }

      // 0.3 × 6 = 1.8 logical px.
      expect(await shift(1), const Offset(2, 2));
      expect(await shift(2), const Offset(2, 2)); // 3.6 → 4 device px
      final three = await shift(3); // 5.4 → 5 device px
      expect(three.dx, closeTo(5 / 3, 1e-9));
      expect(three.dy, closeTo(5 / 3, 1e-9));
    });

    testWidgets('NeoSurface takes pressDepth from the theme', (tester) async {
      await tester.pumpWidget(testApp(const NeoSurface(pressed: true)));
      expect(_render(tester).pressDepth, 0.5);
      await tester.pumpWidget(
        testApp(
          const NeoSurface(pressed: true),
          theme: NeoThemeData.light(metrics: const NeoMetrics(pressDepth: 1)),
        ),
      );
      expect(_render(tester).pressDepth, 1);
    });

    testWidgets('moves the child with the box', (tester) async {
      await tester.pumpWidget(
        testApp(_box(pressed: true, child: const Text('x'))),
      );
      expect(_render(tester), paints..paragraph(offset: const Offset(9, 9)));
    });

    testWidgets('a change only repaints', (tester) async {
      await tester.pumpWidget(testApp(_box()));
      final box = _render(tester)..pressed = true;
      expect(box.debugNeedsPaint, isTrue);
      expect(box.debugNeedsLayout, isFalse);
      await tester.pump();
      expect(box, paintsExactlyCountTimes(#drawRRect, 2));
    });

    testWidgets('hit testing does not change', (tester) async {
      await tester.pumpWidget(testApp(_box(pressed: true)));
      final box = _render(tester);
      expect(
        box.hitTest(BoxHitTestResult(), position: const Offset(2, 2)),
        isTrue,
      );
      expect(
        box.hitTest(BoxHitTestResult(), position: const Offset(60, 30)),
        isTrue,
      );
    });
  });

  testWidgets('hit testing covers the box and its shadow', (tester) async {
    await tester.pumpWidget(testApp(_box()));
    final box = _render(tester);
    for (final inside in const [Offset(55, 25), Offset(60, 30)]) {
      expect(
        box.hitTest(BoxHitTestResult(), position: inside),
        isTrue,
        reason: '$inside',
      );
    }
    expect(
      box.hitTest(BoxHitTestResult(), position: const Offset(63, 33)),
      isFalse,
    );
  });

  group('NeoSurface', () {
    testWidgets('takes unset values from the theme', (tester) async {
      final theme = NeoThemeData.dark(
        metrics: const NeoMetrics(
          borderWidth: 4,
          radius: 10,
          shadowOffset: Offset(2, 3),
        ),
      );
      await tester.pumpWidget(
        testApp(const NeoSurface(focused: true), theme: theme),
      );
      final box = tester.renderObject<RenderNeoSurface>(
        find.byType(NeoSurfaceBox),
      );
      expect(box.color, theme.colors.surface);
      expect(box.borderColor, theme.colors.border);
      expect(box.shadowColor, theme.colors.shadow);
      expect(box.borderWidth, 4);
      expect(box.radius, 10);
      expect(box.shadowOffset, const Offset(2, 3));
      expect(box.focusColor, theme.colors.focus);
    });

    testWidgets('explicit values win', (tester) async {
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(
        testApp(
          const NeoSurface(
            color: red,
            borderWidth: 1,
            shadowOffset: Offset.zero,
          ),
        ),
      );
      final box = tester.renderObject<RenderNeoSurface>(
        find.byType(NeoSurfaceBox),
      );
      expect(box.color, red);
      expect(box.borderWidth, 1);
      expect(box.shadowOffset, Offset.zero);
      expect(box.focusColor, isNull);
    });

    testWidgets('applies padding and foreground color', (tester) async {
      const blue = Color(0xFF0000FF);
      await tester.pumpWidget(
        testApp(
          const NeoSurface(
            padding: EdgeInsets.all(10),
            foregroundColor: blue,
            child: SizedBox(width: 20, height: 20, child: Text('A')),
          ),
        ),
      );
      // 20 + 2 × 10 padding + 2 × 3 border + 6 shadow.
      expect(tester.getSize(find.byType(NeoSurfaceBox)), const Size(52, 52));
      final context = tester.element(find.text('A'));
      expect(DefaultTextStyle.of(context).style.color, blue);
      expect(IconTheme.of(context).color, blue);
    });
  });
}
