import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/toggle/toggle_core.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/slider/neo_slider_style.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// The track: a bordered bar filled from [from] to [to] of its length,
/// from its left, with a mark at each of [divisions] steps.
class NeoSliderTrackPainter extends CustomPainter {
  /// Creates a track painter.
  const NeoSliderTrackPainter({
    required this.from,
    required this.to,
    required this.divisions,
    required this.tickColor,
    required this.activeTickColor,
    required this.tickWidth,
    required this.color,
    required this.activeColor,
    required this.borderColor,
    required this.borderWidth,
    required this.radius,
  });

  /// Where the fill starts, as a share of the length from the left.
  final double from;

  /// Where the fill ends, as a share of the length from the left.
  final double to;

  /// The steps marked; none when null.
  final int? divisions;

  /// Color of the marks outside the fill.
  final Color tickColor;

  /// Color of the marks on the fill.
  final Color activeTickColor;

  /// Width of a mark.
  final double tickWidth;

  /// Color of the track.
  final Color color;

  /// Color of the fill.
  final Color activeColor;

  /// Color of the border.
  final Color borderColor;

  /// Width of the border.
  final double borderWidth;

  /// Corner radius.
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final inner = outer.deflate(borderWidth);
    canvas
      ..drawRRect(outer, Paint()..color = borderColor)
      ..drawRRect(inner, Paint()..color = color)
      ..save()
      ..clipRRect(inner);
    final left = size.width * from;
    final right = size.width * to;
    canvas.drawRect(
      Rect.fromLTRB(left, 0, right, size.height),
      Paint()..color = activeColor,
    );
    // A mark at each step between the ends, unless they would crowd.
    final divisions = this.divisions;
    if (divisions != null && size.width / divisions >= _minTickSpacing) {
      for (var i = 1; i < divisions; i++) {
        final x = size.width * i / divisions;
        final active = x >= left && x <= right;
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(x, size.height / 2),
            width: tickWidth,
            height: inner.height,
          ),
          Paint()..color = active ? activeTickColor : tickColor,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(NeoSliderTrackPainter old) =>
      old.from != from ||
      old.to != to ||
      old.divisions != divisions ||
      old.tickColor != tickColor ||
      old.activeTickColor != activeTickColor ||
      old.tickWidth != tickWidth ||
      old.color != color ||
      old.activeColor != activeColor ||
      old.borderColor != borderColor ||
      old.borderWidth != borderWidth ||
      old.radius != radius;
}

/// The least space between two step marks; closer, they are left out.
const double _minTickSpacing = 8;

/// The gap between the thumb and the label above it.
const double neoSliderLabelGap = 8;

/// The built-in slider style for [neo], of both sliders.
NeoSliderStyle neoSliderDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  return NeoSliderStyle(
    trackColor: EnabledOr(c.surface, c.disabled),
    activeTrackColor: EnabledOr(c.primary, c.onDisabled),
    tickColor: EnabledOr(c.border, c.onDisabled),
    activeTickColor: EnabledOr(c.onPrimary, c.disabled),
    thumbColor: EnabledOr(c.accent, c.disabled),
    borderColor: EnabledOr(c.border, c.onDisabled),
    shadowColor: WidgetStatePropertyAll(c.shadow),
    shadowOffset: neoToggleShadow(neo),
    // The label is the dark (light, in the dark theme) inverse of the page.
    valueIndicatorColor: c.inverse,
    valueIndicatorTextColor: c.onInverse,
    valueIndicatorTextStyle: neo.typography.button,
    rangeLabelColor: EnabledOr(c.onSurfaceMuted, c.onDisabled),
    rangeLabelTextStyle: neo.typography.caption,
    borderWidth: m.borderWidth,
    radius: m.radius,
    // The thumb is the kit's 32 px square, as on a checkbox.
    trackHeight: 16,
    thumbSize: 32,
  );
}

/// The label over a held thumb, its middle at the left of where it is
/// placed and its bottom at its top.
class NeoSliderValueLabel extends StatelessWidget {
  /// Creates a value label.
  const NeoSliderValueLabel({
    required this.text,
    required this.style,
    required this.borderColor,
    super.key,
  });

  /// The text, such as the value.
  final String text;

  /// The slider style layers.
  final NeoStyleLayers<NeoSliderStyle> style;

  /// Color of its border, the slider's.
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return IgnorePointer(
      // Its middle over the thumb's, its bottom above it.
      child: FractionalTranslation(
        translation: const Offset(-0.5, -1),
        child: NeoSurface(
          color: style.value((s) => s.valueIndicatorColor),
          borderColor: borderColor,
          borderWidth: style.value((s) => s.borderWidth),
          radius: style.value((s) => s.radius),
          shadowOffset: Offset.zero,
          padding: EdgeInsets.symmetric(
            horizontal: neo.spacing.xs,
            vertical: neo.spacing.xxs,
          ),
          child: Text(
            text,
            maxLines: 1,
            style: style
                .value((s) => s.valueIndicatorTextStyle)
                .copyWith(color: style.value((s) => s.valueIndicatorTextColor)),
          ),
        ),
      ),
    );
  }
}

/// The labels of a slider's ends under its track: [minLabel] from the
/// track's start, [maxLabel] to its end.
Widget neoSliderWithEndLabels({
  required BuildContext context,
  required Widget track,
  required double width,
  required double trackLeft,
  required double travel,
  required String? minLabel,
  required String? maxLabel,
  required TextStyle style,
}) => SizedBox(
  width: width,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      track,
      Padding(
        padding: EdgeInsets.only(
          left: trackLeft,
          right: math.max(0, width - trackLeft - travel),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(minLabel ?? '', style: style)),
            SizedBox(width: context.neo.spacing.xs),
            Expanded(
              child: Text(
                maxLabel ?? '',
                style: style,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);
