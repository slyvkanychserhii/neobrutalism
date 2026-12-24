import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoTimeline`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.timeline`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`.
@immutable
class NeoTimelineStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoTimelineStyle({
    this.markerSize,
    this.doneColor,
    this.onDoneColor,
    this.currentColor,
    this.onCurrentColor,
    this.upcomingColor,
    this.upcomingBorderColor,
    this.borderColor,
    this.borderWidth,
    this.shadowColor,
    this.shadowOffset,
    this.lineColor,
    this.doneLineColor,
    this.lineWidth,
    this.titleColor,
    this.upcomingTitleColor,
    this.titleStyle,
    this.subtitleColor,
    this.subtitleStyle,
    this.gap,
    this.spacing,
  });

  /// Side of a step's square marker.
  final double? markerSize;

  /// Fill of a done step's marker.
  final Color? doneColor;

  /// Color of the check on a done step's marker.
  final Color? onDoneColor;

  /// Fill of the current step's marker.
  final Color? currentColor;

  /// Color of the arrow on the current step's marker.
  final Color? onCurrentColor;

  /// Fill of an upcoming step's marker.
  final Color? upcomingColor;

  /// Color of an upcoming step's marker's border.
  final Color? upcomingBorderColor;

  /// Color of the current step's marker's border.
  final Color? borderColor;

  /// Width of the markers' borders.
  final double? borderWidth;

  /// Color of the current step's marker's shadow.
  final Color? shadowColor;

  /// Offset of the current step's marker's shadow.
  final Offset? shadowOffset;

  /// Color of the line from a step not done to the next.
  final Color? lineColor;

  /// Color of the line from a done step to the next.
  final Color? doneLineColor;

  /// Width of the line between the markers.
  final double? lineWidth;

  /// Color of a done or current step's title.
  final Color? titleColor;

  /// Color of an upcoming step's title.
  final Color? upcomingTitleColor;

  /// Style of a step's title.
  final TextStyle? titleStyle;

  /// Color of a step's subtitle.
  final Color? subtitleColor;

  /// Style of a step's subtitle.
  final TextStyle? subtitleStyle;

  /// Space between a marker and its texts.
  final double? gap;

  /// Space between a step's texts and the next step.
  final double? spacing;

  /// Returns a copy with the given properties replaced.
  NeoTimelineStyle copyWith({
    double? markerSize,
    Color? doneColor,
    Color? onDoneColor,
    Color? currentColor,
    Color? onCurrentColor,
    Color? upcomingColor,
    Color? upcomingBorderColor,
    Color? borderColor,
    double? borderWidth,
    Color? shadowColor,
    Offset? shadowOffset,
    Color? lineColor,
    Color? doneLineColor,
    double? lineWidth,
    Color? titleColor,
    Color? upcomingTitleColor,
    TextStyle? titleStyle,
    Color? subtitleColor,
    TextStyle? subtitleStyle,
    double? gap,
    double? spacing,
  }) {
    return NeoTimelineStyle(
      markerSize: markerSize ?? this.markerSize,
      doneColor: doneColor ?? this.doneColor,
      onDoneColor: onDoneColor ?? this.onDoneColor,
      currentColor: currentColor ?? this.currentColor,
      onCurrentColor: onCurrentColor ?? this.onCurrentColor,
      upcomingColor: upcomingColor ?? this.upcomingColor,
      upcomingBorderColor: upcomingBorderColor ?? this.upcomingBorderColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      lineColor: lineColor ?? this.lineColor,
      doneLineColor: doneLineColor ?? this.doneLineColor,
      lineWidth: lineWidth ?? this.lineWidth,
      titleColor: titleColor ?? this.titleColor,
      upcomingTitleColor: upcomingTitleColor ?? this.upcomingTitleColor,
      titleStyle: titleStyle ?? this.titleStyle,
      subtitleColor: subtitleColor ?? this.subtitleColor,
      subtitleStyle: subtitleStyle ?? this.subtitleStyle,
      gap: gap ?? this.gap,
      spacing: spacing ?? this.spacing,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoTimelineStyle merge(NeoTimelineStyle? other) {
    if (other == null) return this;
    return NeoTimelineStyle(
      markerSize: markerSize ?? other.markerSize,
      doneColor: doneColor ?? other.doneColor,
      onDoneColor: onDoneColor ?? other.onDoneColor,
      currentColor: currentColor ?? other.currentColor,
      onCurrentColor: onCurrentColor ?? other.onCurrentColor,
      upcomingColor: upcomingColor ?? other.upcomingColor,
      upcomingBorderColor: upcomingBorderColor ?? other.upcomingBorderColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      lineColor: lineColor ?? other.lineColor,
      doneLineColor: doneLineColor ?? other.doneLineColor,
      lineWidth: lineWidth ?? other.lineWidth,
      titleColor: titleColor ?? other.titleColor,
      upcomingTitleColor: upcomingTitleColor ?? other.upcomingTitleColor,
      titleStyle: titleStyle ?? other.titleStyle,
      subtitleColor: subtitleColor ?? other.subtitleColor,
      subtitleStyle: subtitleStyle ?? other.subtitleStyle,
      gap: gap ?? other.gap,
      spacing: spacing ?? other.spacing,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoTimelineStyle? lerp(
    NeoTimelineStyle? a,
    NeoTimelineStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    return NeoTimelineStyle(
      markerSize: both(a.markerSize, b.markerSize, lerpDouble),
      doneColor: both(a.doneColor, b.doneColor, Color.lerp),
      onDoneColor: both(a.onDoneColor, b.onDoneColor, Color.lerp),
      currentColor: both(a.currentColor, b.currentColor, Color.lerp),
      onCurrentColor: both(a.onCurrentColor, b.onCurrentColor, Color.lerp),
      upcomingColor: both(a.upcomingColor, b.upcomingColor, Color.lerp),
      upcomingBorderColor: both(
        a.upcomingBorderColor,
        b.upcomingBorderColor,
        Color.lerp,
      ),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      shadowColor: both(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: both(a.shadowOffset, b.shadowOffset, Offset.lerp),
      lineColor: both(a.lineColor, b.lineColor, Color.lerp),
      doneLineColor: both(a.doneLineColor, b.doneLineColor, Color.lerp),
      lineWidth: both(a.lineWidth, b.lineWidth, lerpDouble),
      titleColor: both(a.titleColor, b.titleColor, Color.lerp),
      upcomingTitleColor: both(
        a.upcomingTitleColor,
        b.upcomingTitleColor,
        Color.lerp,
      ),
      titleStyle: both(a.titleStyle, b.titleStyle, TextStyle.lerp),
      subtitleColor: both(a.subtitleColor, b.subtitleColor, Color.lerp),
      subtitleStyle: both(a.subtitleStyle, b.subtitleStyle, TextStyle.lerp),
      gap: both(a.gap, b.gap, lerpDouble),
      spacing: both(a.spacing, b.spacing, lerpDouble),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoTimelineStyle &&
        other.markerSize == markerSize &&
        other.doneColor == doneColor &&
        other.onDoneColor == onDoneColor &&
        other.currentColor == currentColor &&
        other.onCurrentColor == onCurrentColor &&
        other.upcomingColor == upcomingColor &&
        other.upcomingBorderColor == upcomingBorderColor &&
        other.borderColor == borderColor &&
        other.borderWidth == borderWidth &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.lineColor == lineColor &&
        other.doneLineColor == doneLineColor &&
        other.lineWidth == lineWidth &&
        other.titleColor == titleColor &&
        other.upcomingTitleColor == upcomingTitleColor &&
        other.titleStyle == titleStyle &&
        other.subtitleColor == subtitleColor &&
        other.subtitleStyle == subtitleStyle &&
        other.gap == gap &&
        other.spacing == spacing;
  }

  @override
  int get hashCode => Object.hashAll([
    markerSize,
    doneColor,
    onDoneColor,
    currentColor,
    onCurrentColor,
    upcomingColor,
    upcomingBorderColor,
    borderColor,
    borderWidth,
    shadowColor,
    shadowOffset,
    lineColor,
    doneLineColor,
    lineWidth,
    titleColor,
    upcomingTitleColor,
    titleStyle,
    subtitleColor,
    subtitleStyle,
    gap,
    spacing,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('markerSize', markerSize, defaultValue: null))
      ..add(ColorProperty('doneColor', doneColor, defaultValue: null))
      ..add(ColorProperty('onDoneColor', onDoneColor, defaultValue: null))
      ..add(ColorProperty('currentColor', currentColor, defaultValue: null))
      ..add(ColorProperty('onCurrentColor', onCurrentColor, defaultValue: null))
      ..add(ColorProperty('upcomingColor', upcomingColor, defaultValue: null))
      ..add(
        ColorProperty(
          'upcomingBorderColor',
          upcomingBorderColor,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(ColorProperty('shadowColor', shadowColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<Offset>(
          'shadowOffset',
          shadowOffset,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('lineColor', lineColor, defaultValue: null))
      ..add(ColorProperty('doneLineColor', doneLineColor, defaultValue: null))
      ..add(DoubleProperty('lineWidth', lineWidth, defaultValue: null))
      ..add(ColorProperty('titleColor', titleColor, defaultValue: null))
      ..add(
        ColorProperty(
          'upcomingTitleColor',
          upcomingTitleColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'titleStyle',
          titleStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('subtitleColor', subtitleColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'subtitleStyle',
          subtitleStyle,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(DoubleProperty('spacing', spacing, defaultValue: null));
  }
}
