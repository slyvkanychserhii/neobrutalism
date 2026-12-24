// Flutter 3.50 deprecates package:flutter/material.dart for the
// material_ui package; the bridge keeps it while it supports Flutter 3.35.
// ignore_for_file: deprecated_member_use, migrate_design_widgets

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// A Material shape in the kit's look: a rectangle, its corners rounded
/// by [radius], with a [side] border inside it and a hard shadow, offset
/// by [shadowOffset] and not blurred, outside it.
///
/// Material widgets paint their shape's border over their content and do
/// not clip what is drawn outside it, so the shadow shows without a
/// soft elevation. As in any shape, the border is part of the widget's
/// size and the shadow is not: unlike the kit's own widgets, leave room
/// for it, as margin.
@immutable
class NeoMaterialBorder extends OutlinedBorder {
  /// Creates the shape.
  const NeoMaterialBorder({
    super.side,
    this.radius = 0,
    this.shadowColor = const Color(0xFF000000),
    this.shadowOffset = Offset.zero,
  }) : assert(radius >= 0, 'radius must not be negative');

  /// Corner radius; square at zero.
  final double radius;

  /// Color of the shadow.
  final Color shadowColor;

  /// Offset of the shadow; none at zero.
  final Offset shadowOffset;

  RRect _box(Rect rect) =>
      RRect.fromRectAndRadius(rect, Radius.circular(radius));

  @override
  EdgeInsetsGeometry get dimensions =>
      EdgeInsets.all(math.max(side.strokeInset, 0));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_box(rect).deflate(side.strokeInset));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_box(rect));

  @override
  bool get preferPaintInterior => true;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => canvas.drawRRect(_box(rect), paint);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final box = _box(rect);
    if (shadowOffset != Offset.zero && shadowColor.a > 0) {
      // Only the part outside the box, which may be see-through.
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRRect(box.shift(shadowOffset)),
          Path()..addRRect(box),
        ),
        Paint()..color = shadowColor,
      );
    }
    if (side.style == BorderStyle.solid && side.width > 0) {
      canvas.drawDRRect(
        box.inflate(side.strokeOutset),
        box.deflate(side.strokeInset),
        Paint()..color = side.color,
      );
    }
  }

  @override
  NeoMaterialBorder copyWith({
    BorderSide? side,
    double? radius,
    Color? shadowColor,
    Offset? shadowOffset,
  }) => NeoMaterialBorder(
    side: side ?? this.side,
    radius: radius ?? this.radius,
    shadowColor: shadowColor ?? this.shadowColor,
    shadowOffset: shadowOffset ?? this.shadowOffset,
  );

  @override
  NeoMaterialBorder scale(double t) => NeoMaterialBorder(
    side: side.scale(t),
    radius: radius * t,
    shadowColor: shadowColor,
    shadowOffset: shadowOffset * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is NeoMaterialBorder) return _lerp(a, this, t);
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is NeoMaterialBorder) return _lerp(this, b, t);
    return super.lerpTo(b, t);
  }

  static NeoMaterialBorder _lerp(
    NeoMaterialBorder a,
    NeoMaterialBorder b,
    double t,
  ) => NeoMaterialBorder(
    side: BorderSide.lerp(a.side, b.side, t),
    radius: lerpDouble(a.radius, b.radius, t)!,
    shadowColor: Color.lerp(a.shadowColor, b.shadowColor, t)!,
    shadowOffset: Offset.lerp(a.shadowOffset, b.shadowOffset, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is NeoMaterialBorder &&
      other.side == side &&
      other.radius == radius &&
      other.shadowColor == shadowColor &&
      other.shadowOffset == shadowOffset;

  @override
  int get hashCode => Object.hash(side, radius, shadowColor, shadowOffset);

  @override
  String toString() =>
      'NeoMaterialBorder($side, radius: $radius, shadow: $shadowOffset)';
}
