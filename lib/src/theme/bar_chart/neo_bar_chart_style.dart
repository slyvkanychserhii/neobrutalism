import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoBarChart`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.barChart`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`.
@immutable
class NeoBarChartStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoBarChartStyle({
    this.barColor,
    this.highlightColor,
    this.barBorderColor,
    this.barBorderWidth,
    this.valueColor,
    this.valueStyle,
    this.labelColor,
    this.labelStyle,
    this.baselineColor,
    this.baselineWidth,
    this.barSpacing,
    this.minBarHeight,
    this.valueGap,
    this.labelGap,
  });

  /// Fill of a bar.
  final Color? barColor;

  /// Fill of a highlighted bar.
  final Color? highlightColor;

  /// Color of a bar's border.
  final Color? barBorderColor;

  /// Width of a bar's border.
  final double? barBorderWidth;

  /// Color of the value over a bar.
  final Color? valueColor;

  /// Style of the value over a bar.
  final TextStyle? valueStyle;

  /// Color of the label under a bar.
  final Color? labelColor;

  /// Style of the label under a bar.
  final TextStyle? labelStyle;

  /// Color of the line the bars stand on.
  final Color? baselineColor;

  /// Width of the line the bars stand on; none at zero.
  final double? baselineWidth;

  /// Space between two bars.
  final double? barSpacing;

  /// Least height of a bar, so a zero still shows.
  final double? minBarHeight;

  /// Space between a bar and its value.
  final double? valueGap;

  /// Space between the baseline and the labels.
  final double? labelGap;

  /// Returns a copy with the given properties replaced.
  NeoBarChartStyle copyWith({
    Color? barColor,
    Color? highlightColor,
    Color? barBorderColor,
    double? barBorderWidth,
    Color? valueColor,
    TextStyle? valueStyle,
    Color? labelColor,
    TextStyle? labelStyle,
    Color? baselineColor,
    double? baselineWidth,
    double? barSpacing,
    double? minBarHeight,
    double? valueGap,
    double? labelGap,
  }) {
    return NeoBarChartStyle(
      barColor: barColor ?? this.barColor,
      highlightColor: highlightColor ?? this.highlightColor,
      barBorderColor: barBorderColor ?? this.barBorderColor,
      barBorderWidth: barBorderWidth ?? this.barBorderWidth,
      valueColor: valueColor ?? this.valueColor,
      valueStyle: valueStyle ?? this.valueStyle,
      labelColor: labelColor ?? this.labelColor,
      labelStyle: labelStyle ?? this.labelStyle,
      baselineColor: baselineColor ?? this.baselineColor,
      baselineWidth: baselineWidth ?? this.baselineWidth,
      barSpacing: barSpacing ?? this.barSpacing,
      minBarHeight: minBarHeight ?? this.minBarHeight,
      valueGap: valueGap ?? this.valueGap,
      labelGap: labelGap ?? this.labelGap,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoBarChartStyle merge(NeoBarChartStyle? other) {
    if (other == null) return this;
    return NeoBarChartStyle(
      barColor: barColor ?? other.barColor,
      highlightColor: highlightColor ?? other.highlightColor,
      barBorderColor: barBorderColor ?? other.barBorderColor,
      barBorderWidth: barBorderWidth ?? other.barBorderWidth,
      valueColor: valueColor ?? other.valueColor,
      valueStyle: valueStyle ?? other.valueStyle,
      labelColor: labelColor ?? other.labelColor,
      labelStyle: labelStyle ?? other.labelStyle,
      baselineColor: baselineColor ?? other.baselineColor,
      baselineWidth: baselineWidth ?? other.baselineWidth,
      barSpacing: barSpacing ?? other.barSpacing,
      minBarHeight: minBarHeight ?? other.minBarHeight,
      valueGap: valueGap ?? other.valueGap,
      labelGap: labelGap ?? other.labelGap,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoBarChartStyle? lerp(
    NeoBarChartStyle? a,
    NeoBarChartStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    return NeoBarChartStyle(
      barColor: both(a.barColor, b.barColor, Color.lerp),
      highlightColor: both(a.highlightColor, b.highlightColor, Color.lerp),
      barBorderColor: both(a.barBorderColor, b.barBorderColor, Color.lerp),
      barBorderWidth: both(a.barBorderWidth, b.barBorderWidth, lerpDouble),
      valueColor: both(a.valueColor, b.valueColor, Color.lerp),
      valueStyle: both(a.valueStyle, b.valueStyle, TextStyle.lerp),
      labelColor: both(a.labelColor, b.labelColor, Color.lerp),
      labelStyle: both(a.labelStyle, b.labelStyle, TextStyle.lerp),
      baselineColor: both(a.baselineColor, b.baselineColor, Color.lerp),
      baselineWidth: both(a.baselineWidth, b.baselineWidth, lerpDouble),
      barSpacing: both(a.barSpacing, b.barSpacing, lerpDouble),
      minBarHeight: both(a.minBarHeight, b.minBarHeight, lerpDouble),
      valueGap: both(a.valueGap, b.valueGap, lerpDouble),
      labelGap: both(a.labelGap, b.labelGap, lerpDouble),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoBarChartStyle &&
        other.barColor == barColor &&
        other.highlightColor == highlightColor &&
        other.barBorderColor == barBorderColor &&
        other.barBorderWidth == barBorderWidth &&
        other.valueColor == valueColor &&
        other.valueStyle == valueStyle &&
        other.labelColor == labelColor &&
        other.labelStyle == labelStyle &&
        other.baselineColor == baselineColor &&
        other.baselineWidth == baselineWidth &&
        other.barSpacing == barSpacing &&
        other.minBarHeight == minBarHeight &&
        other.valueGap == valueGap &&
        other.labelGap == labelGap;
  }

  @override
  int get hashCode => Object.hash(
    barColor,
    highlightColor,
    barBorderColor,
    barBorderWidth,
    valueColor,
    valueStyle,
    labelColor,
    labelStyle,
    baselineColor,
    baselineWidth,
    barSpacing,
    minBarHeight,
    valueGap,
    labelGap,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('barColor', barColor, defaultValue: null))
      ..add(ColorProperty('highlightColor', highlightColor, defaultValue: null))
      ..add(ColorProperty('barBorderColor', barBorderColor, defaultValue: null))
      ..add(
        DoubleProperty('barBorderWidth', barBorderWidth, defaultValue: null),
      )
      ..add(ColorProperty('valueColor', valueColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'valueStyle',
          valueStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('labelColor', labelColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'labelStyle',
          labelStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('baselineColor', baselineColor, defaultValue: null))
      ..add(DoubleProperty('baselineWidth', baselineWidth, defaultValue: null))
      ..add(DoubleProperty('barSpacing', barSpacing, defaultValue: null))
      ..add(DoubleProperty('minBarHeight', minBarHeight, defaultValue: null))
      ..add(DoubleProperty('valueGap', valueGap, defaultValue: null))
      ..add(DoubleProperty('labelGap', labelGap, defaultValue: null));
  }
}
