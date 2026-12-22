import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';

/// A neobrutalist box: a fill, a thick border and a hard shadow.
///
/// The shadow is painted outside the box's bounds, like CSS `box-shadow`,
/// so it does not take part in layout; give clipping parents room with
/// `NeoMetrics.shadowInsets`. The border is inside the bounds and the child
/// is laid out inside the border.
///
/// [press] (0 to 1) moves the box into its shadow. The render object
/// listens to it directly, so an animated press repaints the box without
/// rebuilding or laying out anything.
///
/// Unset properties come from the nearest `NeoTheme`.
class NeoSurface extends StatelessWidget {
  /// Creates a surface.
  const NeoSurface({
    super.key,
    this.child,
    this.color,
    this.foregroundColor,
    this.borderColor,
    this.borderWidth,
    this.radius,
    this.shadowColor,
    this.shadowOffset,
    this.press,
    this.focused = false,
    this.focusColor,
    this.padding,
    this.clipBehavior = Clip.none,
  });

  /// Content of the box, laid out inside the border and [padding].
  final Widget? child;

  /// Fill. Defaults to `NeoColors.surface`.
  final Color? color;

  /// Default color for text and icons in [child]. Left unchanged when null.
  final Color? foregroundColor;

  /// Defaults to `NeoColors.border`.
  final Color? borderColor;

  /// Defaults to `NeoMetrics.borderWidth`.
  final double? borderWidth;

  /// Corner radius. Defaults to `NeoMetrics.radius`.
  final double? radius;

  /// Defaults to `NeoColors.shadow`.
  final Color? shadowColor;

  /// Defaults to `NeoMetrics.shadowOffset`. Pass [Offset.zero] for no
  /// shadow.
  final Offset? shadowOffset;

  /// How far the box has moved into its shadow, from 0 (resting) to 1
  /// (pressed flat). Usually an `Animation<double>`.
  final ValueListenable<double>? press;

  /// Whether to paint the keyboard focus ring.
  final bool focused;

  /// Color of the focus ring. Defaults to `NeoColors.focus`.
  final Color? focusColor;

  /// Space between the border and [child].
  final EdgeInsetsGeometry? padding;

  /// Whether to clip [child] to the inside of the border.
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    var content = child;
    if (content != null && padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    if (content != null && foregroundColor != null) {
      content = IconTheme.merge(
        data: IconThemeData(color: foregroundColor),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: foregroundColor),
          child: content,
        ),
      );
    }
    return NeoSurfaceBox(
      color: color ?? neo.colors.surface,
      borderColor: borderColor ?? neo.colors.border,
      borderWidth: borderWidth ?? neo.metrics.borderWidth,
      radius: radius ?? neo.metrics.radius,
      shadowColor: shadowColor ?? neo.colors.shadow,
      shadowOffset: shadowOffset ?? neo.metrics.shadowOffset,
      press: press,
      focusColor: focused ? (focusColor ?? neo.colors.focus) : null,
      focusRingWidth: neo.metrics.focusRingWidth,
      focusRingGap: neo.metrics.focusRingGap,
      clipBehavior: clipBehavior,
      child: content,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        ColorProperty('foregroundColor', foregroundColor, defaultValue: null),
      )
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(ColorProperty('shadowColor', shadowColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<Offset>(
          'shadowOffset',
          shadowOffset,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('focused', value: focused, ifTrue: 'focused'))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Clip>(
          'clipBehavior',
          clipBehavior,
          defaultValue: Clip.none,
        ),
      );
  }
}

/// The render-object widget behind [NeoSurface], with every value given
/// explicitly and no theme lookup.
class NeoSurfaceBox extends SingleChildRenderObjectWidget {
  /// Creates a surface box.
  const NeoSurfaceBox({
    required this.color,
    required this.borderColor,
    required this.borderWidth,
    required this.radius,
    required this.shadowColor,
    required this.shadowOffset,
    super.key,
    this.press,
    this.focusColor,
    this.focusRingWidth = 3,
    this.focusRingGap = 3,
    this.clipBehavior = Clip.none,
    super.child,
  });

  /// See [RenderNeoSurface.color].
  final Color color;

  /// See [RenderNeoSurface.borderColor].
  final Color borderColor;

  /// See [RenderNeoSurface.borderWidth].
  final double borderWidth;

  /// See [RenderNeoSurface.radius].
  final double radius;

  /// See [RenderNeoSurface.shadowColor].
  final Color shadowColor;

  /// See [RenderNeoSurface.shadowOffset].
  final Offset shadowOffset;

  /// See [RenderNeoSurface.press].
  final ValueListenable<double>? press;

  /// See [RenderNeoSurface.focusColor].
  final Color? focusColor;

  /// See [RenderNeoSurface.focusRingWidth].
  final double focusRingWidth;

  /// See [RenderNeoSurface.focusRingGap].
  final double focusRingGap;

  /// See [RenderNeoSurface.clipBehavior].
  final Clip clipBehavior;

  @override
  RenderNeoSurface createRenderObject(BuildContext context) {
    return RenderNeoSurface(
      color: color,
      borderColor: borderColor,
      borderWidth: borderWidth,
      radius: radius,
      shadowColor: shadowColor,
      shadowOffset: shadowOffset,
      press: press,
      focusColor: focusColor,
      focusRingWidth: focusRingWidth,
      focusRingGap: focusRingGap,
      clipBehavior: clipBehavior,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderNeoSurface renderObject) {
    renderObject
      ..color = color
      ..borderColor = borderColor
      ..borderWidth = borderWidth
      ..radius = radius
      ..shadowColor = shadowColor
      ..shadowOffset = shadowOffset
      ..press = press
      ..focusColor = focusColor
      ..focusRingWidth = focusRingWidth
      ..focusRingGap = focusRingGap
      ..clipBehavior = clipBehavior;
  }
}

/// Lays its child out inside a border and paints fill, border, hard shadow
/// and focus ring.
///
/// Only [borderWidth] affects layout. Everything else, including [press],
/// only repaints.
class RenderNeoSurface extends RenderShiftedBox {
  /// Creates the render object.
  RenderNeoSurface({
    required Color color,
    required Color borderColor,
    required double borderWidth,
    required double radius,
    required Color shadowColor,
    required Offset shadowOffset,
    ValueListenable<double>? press,
    Color? focusColor,
    double focusRingWidth = 3,
    double focusRingGap = 3,
    Clip clipBehavior = Clip.none,
    RenderBox? child,
  }) : assert(borderWidth >= 0, 'borderWidth must not be negative'),
       assert(radius >= 0, 'radius must not be negative'),
       _color = color,
       _borderColor = borderColor,
       _borderWidth = borderWidth,
       _radius = radius,
       _shadowColor = shadowColor,
       _shadowOffset = shadowOffset,
       _press = press,
       _focusColor = focusColor,
       _focusRingWidth = focusRingWidth,
       _focusRingGap = focusRingGap,
       _clipBehavior = clipBehavior,
       super(child);

  /// Fill inside the border.
  Color get color => _color;
  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  /// Border color.
  Color get borderColor => _borderColor;
  Color _borderColor;
  set borderColor(Color value) {
    if (value == _borderColor) return;
    _borderColor = value;
    markNeedsPaint();
  }

  /// Border width; the child is inset by it.
  double get borderWidth => _borderWidth;
  double _borderWidth;
  set borderWidth(double value) {
    assert(value >= 0, 'borderWidth must not be negative');
    if (value == _borderWidth) return;
    _borderWidth = value;
    markNeedsLayout();
  }

  /// Outer corner radius, capped at half the shorter side.
  double get radius => _radius;
  double _radius;
  set radius(double value) {
    assert(value >= 0, 'radius must not be negative');
    if (value == _radius) return;
    _radius = value;
    markNeedsPaint();
  }

  /// Color of the hard shadow.
  Color get shadowColor => _shadowColor;
  Color _shadowColor;
  set shadowColor(Color value) {
    if (value == _shadowColor) return;
    _shadowColor = value;
    markNeedsPaint();
  }

  /// Offset of the hard shadow, painted outside the bounds.
  Offset get shadowOffset => _shadowOffset;
  Offset _shadowOffset;
  set shadowOffset(Offset value) {
    if (value == _shadowOffset) return;
    _shadowOffset = value;
    markNeedsPaint();
  }

  /// Press progress from 0 to 1; the box moves by `shadowOffset * press`.
  /// Listened to while attached; a change only repaints.
  ValueListenable<double>? get press => _press;
  ValueListenable<double>? _press;
  set press(ValueListenable<double>? value) {
    if (value == _press) return;
    if (attached) _press?.removeListener(markNeedsPaint);
    _press = value;
    if (attached) _press?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  /// Color of the focus ring; no ring when null.
  Color? get focusColor => _focusColor;
  Color? _focusColor;
  set focusColor(Color? value) {
    if (value == _focusColor) return;
    _focusColor = value;
    markNeedsPaint();
  }

  /// Stroke width of the focus ring.
  double get focusRingWidth => _focusRingWidth;
  double _focusRingWidth;
  set focusRingWidth(double value) {
    if (value == _focusRingWidth) return;
    _focusRingWidth = value;
    markNeedsPaint();
  }

  /// Gap between the border and the focus ring.
  double get focusRingGap => _focusRingGap;
  double _focusRingGap;
  set focusRingGap(double value) {
    if (value == _focusRingGap) return;
    _focusRingGap = value;
    markNeedsPaint();
  }

  /// Whether the child is clipped to the inside of the border.
  Clip get clipBehavior => _clipBehavior;
  Clip _clipBehavior;
  set clipBehavior(Clip value) {
    if (value == _clipBehavior) return;
    _clipBehavior = value;
    markNeedsPaint();
  }

  final _paint = Paint();
  final _ringPaint = Paint()..style = PaintingStyle.stroke;
  final _clipLayer = LayerHandle<ClipRRectLayer>();

  double get _pressValue => clampDouble(_press?.value ?? 0, 0, 1);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _press?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _press?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    _clipLayer.layer = null;
    super.dispose();
  }

  // Layout: like RenderPadding with EdgeInsets.all(borderWidth).

  double get _inset => 2 * _borderWidth;

  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMinIntrinsicWidth(math.max(0, height - _inset)) ?? 0) + _inset;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(math.max(0, height - _inset)) ?? 0) + _inset;

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(math.max(0, width - _inset)) ?? 0) + _inset;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (child?.getMaxIntrinsicHeight(math.max(0, width - _inset)) ?? 0) + _inset;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final inner = constraints.deflate(EdgeInsets.all(_borderWidth));
    final childSize = child?.getDryLayout(inner) ?? Size.zero;
    return constraints.constrain(
      Size(childSize.width + _inset, childSize.height + _inset),
    );
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final inner = constraints.deflate(EdgeInsets.all(_borderWidth));
    final result = child?.getDryBaseline(inner, baseline);
    return result == null ? null : result + _borderWidth;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size(_inset, _inset));
      return;
    }
    child.layout(
      constraints.deflate(EdgeInsets.all(_borderWidth)),
      parentUsesSize: true,
    );
    (child.parentData! as BoxParentData).offset = Offset(
      _borderWidth,
      _borderWidth,
    );
    size = constraints.constrain(
      Size(child.size.width + _inset, child.size.height + _inset),
    );
  }

  // Hit testing covers the box at rest, not its shadow, so a moving press
  // never changes what is under the pointer.

  @override
  bool hitTestSelf(Offset position) => true;

  // Painting.

  RRect _outer(Offset origin) => RRect.fromRectAndRadius(
    origin & size,
    Radius.circular(math.min(_radius, size.shortestSide / 2)),
  );

  @override
  Rect get paintBounds {
    var bounds = Offset.zero & size;
    if (_shadowOffset != Offset.zero) {
      bounds = bounds.expandToInclude(bounds.shift(_shadowOffset));
    }
    if (_focusColor != null) {
      bounds = bounds.inflate(_focusRingGap + _focusRingWidth);
    }
    return bounds;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final press = _pressValue;
    final shift = _shadowOffset * press;
    final outer = _outer(offset + shift);
    final inner = outer.deflate(_borderWidth);

    final hasBorder = _borderWidth > 0 && _borderColor.a > 0;
    final opaque = _color.a == 1 && (_borderWidth == 0 || _borderColor.a == 1);

    // The shadow stays put; the box slides over it and covers it at 1.
    if (press < 1 && _shadowOffset != Offset.zero && _shadowColor.a > 0) {
      final shadow = _outer(offset + _shadowOffset);
      _paint.color = _shadowColor;
      if (opaque) {
        canvas.drawRRect(shadow, _paint);
      } else {
        // Like CSS box-shadow: no shadow under a see-through box.
        canvas.drawPath(
          Path.combine(
            PathOperation.difference,
            Path()..addRRect(shadow),
            Path()..addRRect(outer),
          ),
          _paint,
        );
      }
    }

    if (hasBorder && _color.a == 1) {
      // Opaque fill: paint the border color under it, no seams.
      canvas
        ..drawRRect(outer, _paint..color = _borderColor)
        ..drawRRect(inner, _paint..color = _color);
    } else {
      if (hasBorder) {
        canvas.drawDRRect(outer, inner, _paint..color = _borderColor);
      }
      if (_color.a > 0) canvas.drawRRect(inner, _paint..color = _color);
    }

    final child = this.child;
    if (child != null) {
      final childOffset = (child.parentData! as BoxParentData).offset;
      if (_clipBehavior == Clip.none) {
        _clipLayer.layer = null;
        context.paintChild(child, offset + shift + childOffset);
      } else {
        _clipLayer.layer = context.pushClipRRect(
          needsCompositing,
          offset + shift,
          Offset.zero & size,
          inner.shift(-(offset + shift)),
          (context, origin) => context.paintChild(child, origin + childOffset),
          clipBehavior: _clipBehavior,
          oldLayer: _clipLayer.layer,
        );
      }
    }

    final focusColor = _focusColor;
    if (focusColor != null && _focusRingWidth > 0) {
      // The ring surrounds the box and its shadow at rest, so the shadow
      // never pokes through it. Not RRect.inflate: that would round the
      // corners of a sharp box.
      final grow = _focusRingGap + _focusRingWidth / 2;
      final corner = outer.tlRadiusX;
      final rest = offset & size;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rest.expandToInclude(rest.shift(_shadowOffset)).inflate(grow),
          Radius.circular(corner == 0 ? 0 : corner + grow),
        ),
        _ringPaint
          ..strokeWidth = _focusRingWidth
          ..color = focusColor,
      );
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color))
      ..add(ColorProperty('borderColor', borderColor))
      ..add(DoubleProperty('borderWidth', borderWidth))
      ..add(DoubleProperty('radius', radius))
      ..add(ColorProperty('shadowColor', shadowColor))
      ..add(DiagnosticsProperty<Offset>('shadowOffset', shadowOffset))
      ..add(DoubleProperty('press', _pressValue))
      ..add(ColorProperty('focusColor', focusColor, defaultValue: null))
      ..add(EnumProperty<Clip>('clipBehavior', clipBehavior));
  }
}
