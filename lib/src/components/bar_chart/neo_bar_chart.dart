import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/bar_chart/neo_bar_chart_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// One bar of a [NeoBarChart].
@immutable
class NeoBar {
  /// Creates a bar.
  const NeoBar({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  /// The text under the bar, such as a day.
  final String label;

  /// The bar's value, from zero.
  final double value;

  /// Whether it stands out, as today: in the accent, its texts bolder and
  /// its label underlined.
  final bool highlight;
}

/// A chart of vertical bars for a short series, as a week or a month, as
/// neo_ui's: bordered bars on a baseline, each with its value over it and
/// its label under the line.
///
/// The bars share the width; the tallest reaches the top of the room for
/// the bars in [height], or [maxValue] does when it is given. A bar of
/// zero shows as a thin one. Values are shown as [format] makes them: by
/// default, whole numbers without decimals and others with one. Screen
/// readers read the chart as [semanticLabel], then each bar as its label
/// and value.
class NeoBarChart extends StatelessWidget {
  /// Creates a bar chart.
  const NeoBarChart({
    required this.bars,
    super.key,
    this.height = 180,
    this.maxValue,
    this.format,
    this.semanticLabel,
    this.style,
  }) : assert(height > 0, 'height must be positive');

  /// The bars, from the start.
  final List<NeoBar> bars;

  /// The chart's height, its texts included.
  final double height;

  /// The value at the top of the chart; the greatest value when null.
  final double? maxValue;

  /// The text for a value.
  final String Function(double value)? format;

  /// The chart's name for screen readers.
  final String? semanticLabel;

  /// Overrides the theme's bar chart style.
  final NeoBarChartStyle? style;

  String _text(double value) =>
      format?.call(value) ??
      (value == value.roundToDouble()
          ? value.round().toString()
          : value.toStringAsFixed(1));

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoBarChartStyle>([
      style,
      neo.barChart,
      neoBarChartDefaults(neo),
    ]);
    final top = maxValue ?? bars.map((b) => b.value).fold<double>(0, math.max);
    final spacing = layers.value((s) => s.barSpacing);
    final borderWidth = layers.value((s) => s.barBorderWidth);
    final minBar = layers.value((s) => s.minBarHeight);
    final baseline = layers.value((s) => s.baselineWidth);
    // The chart keeps its shape: its texts grow a little, not more.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    TextStyle bold(TextStyle style, {required bool on}) => on
        ? style.copyWith(
            fontWeight: FontWeight.w800,
            fontVariations: const [FontVariation.weight(800)],
          )
        : style;
    final valueStyle = layers
        .value((s) => s.valueStyle)
        .copyWith(color: layers.value((s) => s.valueColor));
    final labelStyle = layers
        .value((s) => s.labelStyle)
        .copyWith(color: layers.value((s) => s.labelColor));

    // The values' line, measured as laid out: in bold, the taller.
    final direction = Directionality.of(context);
    final inherited = DefaultTextStyle.of(context);
    double lineHeight(TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: '0', style: inherited.style.merge(style)),
        textDirection: direction,
        textHeightBehavior: inherited.textHeightBehavior,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final valueHeight = math.max(
      lineHeight(valueStyle),
      lineHeight(bold(valueStyle, on: true)),
    );

    Widget column(NeoBar bar) => LayoutBuilder(
      builder: (context, constraints) {
        // Rounded down, so that sub-pixel layout never overflows.
        final room = math
            .max<double>(
              0,
              constraints.maxHeight -
                  valueHeight -
                  layers.value((s) => s.valueGap),
            )
            .floorToDouble();
        final share = top <= 0 ? 0.0 : (bar.value / top).clamp(0.0, 1.0);
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // A chart too low for its values clips them.
            Flexible(
              child: Text(
                _text(bar.value),
                maxLines: 1,
                overflow: TextOverflow.clip,
                textScaler: scaler,
                style: bold(valueStyle, on: bar.highlight),
              ),
            ),
            SizedBox(height: layers.value((s) => s.valueGap)),
            Container(
              height: math.min(math.max(share * room, minBar), room),
              decoration: BoxDecoration(
                color: bar.highlight
                    ? layers.value((s) => s.highlightColor)
                    : layers.value((s) => s.barColor),
                border: borderWidth > 0
                    ? Border(
                        top: BorderSide(
                          color: layers.value((s) => s.barBorderColor),
                          width: borderWidth,
                        ),
                        left: BorderSide(
                          color: layers.value((s) => s.barBorderColor),
                          width: borderWidth,
                        ),
                        right: BorderSide(
                          color: layers.value((s) => s.barBorderColor),
                          width: borderWidth,
                        ),
                      )
                    : null,
              ),
            ),
          ],
        );
      },
    );

    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < bars.length; i++) ...[
                    if (i > 0) SizedBox(width: spacing),
                    Expanded(
                      child: Semantics(
                        label: '${bars[i].label}: ${_text(bars[i].value)}',
                        child: ExcludeSemantics(child: column(bars[i])),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (baseline > 0)
              Container(
                height: baseline,
                color: layers.value((s) => s.baselineColor),
              ),
            SizedBox(height: layers.value((s) => s.labelGap)),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < bars.length; i++) ...[
                    if (i > 0) SizedBox(width: spacing),
                    Expanded(
                      child: Text(
                        bars[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        textAlign: TextAlign.center,
                        textScaler: scaler,
                        style: bold(labelStyle, on: bars[i].highlight).copyWith(
                          decoration: bars[i].highlight
                              ? TextDecoration.underline
                              : null,
                          decorationColor: labelStyle.color,
                          decorationThickness: 2,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('bars', bars.length))
      ..add(DoubleProperty('height', height, defaultValue: 180.0))
      ..add(DoubleProperty('maxValue', maxValue, defaultValue: null));
  }
}

/// The built-in bar chart style for [neo]: neo_ui's, primary bars with a
/// border, the highlighted one in the accent.
@visibleForTesting
NeoBarChartStyle neoBarChartDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final t = neo.typography;
  return NeoBarChartStyle(
    barColor: c.primary,
    highlightColor: c.accent,
    barBorderColor: c.border,
    barBorderWidth: m.borderWidthThin,
    valueColor: c.onBackground,
    valueStyle: t.label,
    labelColor: c.onBackground,
    labelStyle: t.caption,
    baselineColor: c.border,
    baselineWidth: m.borderWidth,
    barSpacing: s.xs,
    minBarHeight: m.borderWidth,
    valueGap: s.xxs,
    labelGap: s.xs,
  );
}
