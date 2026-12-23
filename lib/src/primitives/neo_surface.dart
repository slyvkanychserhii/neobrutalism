import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/foundation/neo_metrics.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';

/// A neobrutalist box: a fill, a thick border and a hard shadow.
///
/// The shadow is part of the surface: its size is the box together with
/// the room for its shadow ([shadowSpace]), and it reacts to touches on
/// the whole of it. The box sits in that room away from the shadow side,
/// the border is inside the box, and the child is laid out inside the
/// border.
///
/// [pressed] moves the box toward its shadow by `NeoMetrics.pressDepth`
/// and hides the shadow. That only repaints. So does a [shadowOffset] that
/// differs from [shadowSpace], e.g. a longer shadow on hover; the room
/// never changes with state, so neighbours never move.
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
    this.shadowSpace,
    this.pressed = false,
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

  /// The shadow offset the surface makes room for. Defaults to
  /// [shadowOffset]. Give the resting offset here when [shadowOffset]
  /// changes with state, so the size stays the same.
  final Offset? shadowSpace;

  /// Whether the box is pressed into its shadow.
  final bool pressed;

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
    final offset = shadowOffset ?? neo.metrics.shadowOffset;
    return NeoSurfaceBox(
      color: color ?? neo.colors.surface,
      borderColor: borderColor ?? neo.colors.border,
      borderWidth: borderWidth ?? neo.metrics.borderWidth,
      radius: radius ?? neo.metrics.radius,
      shadowColor: shadowColor ?? neo.colors.shadow,
      shadowOffset: offset,
      shadowSpace: shadowSpace ?? offset,
      pressed: pressed,
      pressDepth: neo.metrics.pressDepth,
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
      ..add(
        DiagnosticsProperty<Offset>(
          'shadowSpace',
          shadowSpace,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('pressed', value: pressed, ifTrue: 'pressed'))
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
    Offset? shadowSpace,
    this.pressed = false,
    this.pressDepth = 1,
    this.focusColor,
    this.focusRingWidth = 3,
    this.focusRingGap = 3,
    this.clipBehavior = Clip.none,
    super.child,
  }) : shadowSpace = shadowSpace ?? shadowOffset;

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

  /// See [RenderNeoSurface.shadowSpace]. Defaults to [shadowOffset].
  final Offset shadowSpace;

  /// See [RenderNeoSurface.pressed].
  final bool pressed;

  /// See [RenderNeoSurface.pressDepth].
  final double pressDepth;

  /// See [RenderNeoSurface.focusColor].
  final Color? focusColor;

  /// See [RenderNeoSurface.focusRingWidth].
  final double focusRingWidth;

  /// See [RenderNeoSurface.focusRingGap].
  final double focusRingGap;

  /// See [RenderNeoSurface.clipBehavior].
  final Clip clipBehavior;

  static double _devicePixelRatio(BuildContext context) =>
      MediaQuery.maybeDevicePixelRatioOf(context) ??
      View.maybeOf(context)?.devicePixelRatio ??
      1;

  @override
  RenderNeoSurface createRenderObject(BuildContext context) {
    return RenderNeoSurface(
      color: color,
      borderColor: borderColor,
      borderWidth: borderWidth,
      radius: radius,
      shadowColor: shadowColor,
      shadowOffset: shadowOffset,
      shadowSpace: shadowSpace,
      pressed: pressed,
      pressDepth: pressDepth,
      devicePixelRatio: _devicePixelRatio(context),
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
      ..shadowSpace = shadowSpace
      ..pressed = pressed
      ..pressDepth = pressDepth
      ..devicePixelRatio = _devicePixelRatio(context)
      ..focusColor = focusColor
      ..focusRingWidth = focusRingWidth
      ..focusRingGap = focusRingGap
      ..clipBehavior = clipBehavior;
  }
}

/// Lays its child out inside a border, with room for a hard shadow, and
/// paints fill, border, shadow and focus ring.
///
/// Only [borderWidth] and [shadowSpace] affect layout. Everything else,
/// including [pressed] and [shadowOffset], only repaints.
class RenderNeoSurface extends RenderShiftedBox {
  /// Creates the render object.
  RenderNeoSurface({
    required Color color,
    required Color borderColor,
    required double borderWidth,
    required double radius,
    required Color shadowColor,
    required Offset shadowOffset,
    Offset? shadowSpace,
    bool pressed = false,
    double pressDepth = 1,
    double devicePixelRatio = 1,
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
       _shadowSpace = shadowSpace ?? shadowOffset,
       _pressed = pressed,
       _pressDepth = pressDepth,
       _devicePixelRatio = devicePixelRatio,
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

  /// Offset of the hard shadow from the box. Only repaints; the part
  /// beyond [shadowSpace] is painted outside the bounds.
  Offset get shadowOffset => _shadowOffset;
  Offset _shadowOffset;
  set shadowOffset(Offset value) {
    if (value == _shadowOffset) return;
    _shadowOffset = value;
    markNeedsPaint();
  }

  /// The shadow offset this surface makes room for: its size is the box
  /// plus `|shadowSpace|` on the shadow's sides, and the box sits on the
  /// opposite sides.
  Offset get shadowSpace => _shadowSpace;
  Offset _shadowSpace;
  set shadowSpace(Offset value) {
    if (value == _shadowSpace) return;
    _shadowSpace = value;
    markNeedsLayout();
  }

  /// Whether the box is pressed: painted moved by [shadowOffset] times
  /// [pressDepth], with no shadow. Only repaints.
  bool get pressed => _pressed;
  bool _pressed;
  set pressed(bool value) {
    if (value == _pressed) return;
    _pressed = value;
    markNeedsPaint();
  }

  /// How far a pressed box moves, as a fraction of [shadowOffset]: 1 lays
  /// it exactly where the shadow was. The move is rounded to whole device
  /// pixels, so edges stay sharp. Only repaints.
  double get pressDepth => _pressDepth;
  double _pressDepth;
  set pressDepth(double value) {
    if (value == _pressDepth) return;
    _pressDepth = value;
    markNeedsPaint();
  }

  /// Device pixels per logical pixel, for rounding the press move.
  double get devicePixelRatio => _devicePixelRatio;
  double _devicePixelRatio;
  set devicePixelRatio(double value) {
    if (value == _devicePixelRatio) return;
    _devicePixelRatio = value;
    markNeedsPaint();
  }

  /// Where a pressed box is painted relative to its resting place.
  Offset get pressShift {
    if (!_pressed) return Offset.zero;
    final r = _devicePixelRatio;
    double snap(double v) => (v * _pressDepth * r).roundToDouble() / r;
    return Offset(snap(_shadowOffset.dx), snap(_shadowOffset.dy));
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

  @override
  void dispose() {
    _clipLayer.layer = null;
    super.dispose();
  }

  // Layout: like RenderPadding with the border on every side plus the
  // room for the shadow.

  EdgeInsets get _space => NeoMetrics.insetsFor(_shadowSpace);

  EdgeInsets get _padding => _space + EdgeInsets.all(_borderWidth);

  @override
  double computeMinIntrinsicWidth(double height) {
    final p = _padding;
    return (child?.getMinIntrinsicWidth(math.max(0, height - p.vertical)) ??
            0) +
        p.horizontal;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final p = _padding;
    return (child?.getMaxIntrinsicWidth(math.max(0, height - p.vertical)) ??
            0) +
        p.horizontal;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final p = _padding;
    return (child?.getMinIntrinsicHeight(math.max(0, width - p.horizontal)) ??
            0) +
        p.vertical;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final p = _padding;
    return (child?.getMaxIntrinsicHeight(math.max(0, width - p.horizontal)) ??
            0) +
        p.vertical;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final p = _padding;
    final childSize = child?.getDryLayout(constraints.deflate(p)) ?? Size.zero;
    return constraints.constrain(
      Size(childSize.width + p.horizontal, childSize.height + p.vertical),
    );
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final p = _padding;
    final result = child?.getDryBaseline(constraints.deflate(p), baseline);
    return result == null ? null : result + p.top;
  }

  @override
  void performLayout() {
    final p = _padding;
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size(p.horizontal, p.vertical));
      return;
    }
    child.layout(constraints.deflate(p), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(p.left, p.top);
    size = constraints.constrain(
      Size(child.size.width + p.horizontal, child.size.height + p.vertical),
    );
  }

  /// The box at rest, in local coordinates: the bounds without the room
  /// for the shadow.
  Rect get boxRect {
    final space = _space;
    return Rect.fromLTWH(
      space.left,
      space.top,
      math.max(0, size.width - space.horizontal),
      math.max(0, size.height - space.vertical),
    );
  }

  // Hit testing covers the whole surface, box and shadow: both are what
  // the eye sees as the control.

  @override
  bool hitTestSelf(Offset position) => true;

  // Painting.

  RRect _outer(Rect box) => RRect.fromRectAndRadius(
    box,
    Radius.circular(math.min(_radius, box.shortestSide / 2)),
  );

  @override
  Rect get paintBounds {
    final box = boxRect;
    // A shadow beyond the room kept for it (e.g. longer on hover) is
    // painted outside the bounds.
    var bounds = (Offset.zero & size).expandToInclude(box.shift(_shadowOffset));
    if (_focusColor != null) {
      bounds = bounds.inflate(_focusRingGap + _focusRingWidth);
    }
    return bounds;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final shift = pressShift;
    final box = boxRect.shift(offset);
    final outer = _outer(box.shift(shift));
    final inner = outer.deflate(_borderWidth);

    final hasBorder = _borderWidth > 0 && _borderColor.a > 0;
    final opaque = _color.a == 1 && (_borderWidth == 0 || _borderColor.a == 1);

    // A pressed box has no shadow.
    if (!_pressed && _shadowOffset != Offset.zero && _shadowColor.a > 0) {
      final shadow = _outer(box.shift(_shadowOffset));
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
      // A fresh canvas: a child that pushed layers (a text field, a
      // repaint boundary) has ended the one painted on before it.
      context.canvas.drawRRect(
        RRect.fromRectAndRadius(
          (offset & size)
              .expandToInclude(box.shift(_shadowOffset))
              .inflate(grow),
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
      ..add(DiagnosticsProperty<Offset>('shadowSpace', shadowSpace))
      ..add(FlagProperty('pressed', value: pressed, ifTrue: 'pressed'))
      ..add(DoubleProperty('pressDepth', pressDepth))
      ..add(ColorProperty('focusColor', focusColor, defaultValue: null))
      ..add(EnumProperty<Clip>('clipBehavior', clipBehavior));
  }
}
