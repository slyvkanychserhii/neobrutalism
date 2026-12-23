import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shapes of [NeoGlyph].
enum NeoGlyphShape {
  /// A check mark.
  check,

  /// A cross, for close and delete.
  close,

  /// A horizontal dash, e.g. for a partly checked checkbox.
  dash,
}

/// A small painted glyph with hard square line ends.
///
/// The kit draws the few marks its components need instead of relying on
/// an icon font, so it works without `MaterialIcons`. Like [Icon], it takes
/// its size and color from the nearest [IconTheme] unless given, and is
/// hidden from screen readers unless [semanticLabel] is set.
class NeoGlyph extends StatelessWidget {
  /// Creates a glyph of [shape].
  const NeoGlyph(
    this.shape, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// A check mark.
  const NeoGlyph.check({super.key, this.size, this.color, this.semanticLabel})
    : shape = NeoGlyphShape.check;

  /// A cross.
  const NeoGlyph.close({super.key, this.size, this.color, this.semanticLabel})
    : shape = NeoGlyphShape.close;

  /// A horizontal dash.
  const NeoGlyph.dash({super.key, this.size, this.color, this.semanticLabel})
    : shape = NeoGlyphShape.dash;

  /// What to draw.
  final NeoGlyphShape shape;

  /// Width and height. Defaults to the [IconTheme] size, then 24.
  final double? size;

  /// Line color. Defaults to the [IconTheme] color.
  final Color? color;

  /// Label for screen readers; none when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 24;
    final paint = color ?? theme.color ?? const Color(0xFF000000);
    final glyph = SizedBox.square(
      dimension: side,
      child: CustomPaint(painter: _GlyphPainter(shape, paint)),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: glyph);
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(child: glyph),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<NeoGlyphShape>('shape', shape))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.shape, this.color);

  final NeoGlyphShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s / 7
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final path = switch (shape) {
      NeoGlyphShape.check =>
        Path()
          ..moveTo(p(0.2, 0.52).dx, p(0.2, 0.52).dy)
          ..lineTo(p(0.4, 0.72).dx, p(0.4, 0.72).dy)
          ..lineTo(p(0.8, 0.3).dx, p(0.8, 0.3).dy),
      NeoGlyphShape.close =>
        Path()
          ..moveTo(p(0.28, 0.28).dx, p(0.28, 0.28).dy)
          ..lineTo(p(0.72, 0.72).dx, p(0.72, 0.72).dy)
          ..moveTo(p(0.72, 0.28).dx, p(0.72, 0.28).dy)
          ..lineTo(p(0.28, 0.72).dx, p(0.28, 0.72).dy),
      NeoGlyphShape.dash =>
        Path()
          ..moveTo(p(0.25, 0.5).dx, p(0.25, 0.5).dy)
          ..lineTo(p(0.75, 0.5).dx, p(0.75, 0.5).dy),
    };
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.shape != shape || old.color != color;
}
