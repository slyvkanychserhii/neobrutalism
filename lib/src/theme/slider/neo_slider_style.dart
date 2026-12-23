import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoSlider`.
///
/// Every property is optional. A slider resolves each one, for its current
/// [WidgetState]s (hovered, focused, pressed while dragged, disabled...),
/// from the first source that gives a non-null value: the `style` passed
/// to it, `NeoThemeData.slider`, then the built-in defaults derived from
/// `NeoColors` and `NeoMetrics`.
@immutable
class NeoSliderStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoSliderStyle({
    this.trackColor,
    this.activeTrackColor,
    this.tickColor,
    this.activeTickColor,
    this.thumbColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.valueIndicatorColor,
    this.valueIndicatorTextColor,
    this.rangeLabelColor,
    this.borderWidth,
    this.radius,
    this.trackHeight,
    this.thumbSize,
    this.valueIndicatorTextStyle,
    this.rangeLabelTextStyle,
  });

  /// Fill of the track beyond the thumb.
  final WidgetStateProperty<Color?>? trackColor;

  /// Fill of the track from its start to the thumb.
  final WidgetStateProperty<Color?>? activeTrackColor;

  /// Color of the step marks beyond the thumb, with `divisions`.
  final WidgetStateProperty<Color?>? tickColor;

  /// Color of the step marks from the start to the thumb.
  final WidgetStateProperty<Color?>? activeTickColor;

  /// Fill of the thumb.
  final WidgetStateProperty<Color?>? thumbColor;

  /// Color of the borders of track and thumb.
  final WidgetStateProperty<Color?>? borderColor;

  /// Color of the thumb's hard shadow.
  final WidgetStateProperty<Color?>? shadowColor;

  /// Offset of the thumb's hard shadow; [Offset.zero] for none.
  final WidgetStateProperty<Offset?>? shadowOffset;

  /// Fill of the label above the thumb while it is held.
  final Color? valueIndicatorColor;

  /// Color of the text of that label.
  final Color? valueIndicatorTextColor;

  /// Color of the labels of the ends, `minLabel` and `maxLabel`.
  final WidgetStateProperty<Color?>? rangeLabelColor;

  /// Width of the borders of track, thumb and label.
  final double? borderWidth;

  /// Corner radius of track, thumb and label.
  final double? radius;

  /// Height of the track, border included.
  final double? trackHeight;

  /// Width and height of the square thumb, border included.
  final double? thumbSize;

  /// Style of the label above the thumb; its color is replaced by
  /// [valueIndicatorTextColor].
  final TextStyle? valueIndicatorTextStyle;

  /// Style of the labels of the ends; its color is replaced by
  /// [rangeLabelColor].
  final TextStyle? rangeLabelTextStyle;

  /// Returns a copy with the given properties replaced.
  NeoSliderStyle copyWith({
    WidgetStateProperty<Color?>? trackColor,
    WidgetStateProperty<Color?>? activeTrackColor,
    WidgetStateProperty<Color?>? tickColor,
    WidgetStateProperty<Color?>? activeTickColor,
    WidgetStateProperty<Color?>? thumbColor,
    WidgetStateProperty<Color?>? borderColor,
    WidgetStateProperty<Color?>? shadowColor,
    WidgetStateProperty<Offset?>? shadowOffset,
    Color? valueIndicatorColor,
    Color? valueIndicatorTextColor,
    WidgetStateProperty<Color?>? rangeLabelColor,
    double? borderWidth,
    double? radius,
    double? trackHeight,
    double? thumbSize,
    TextStyle? valueIndicatorTextStyle,
    TextStyle? rangeLabelTextStyle,
  }) {
    return NeoSliderStyle(
      trackColor: trackColor ?? this.trackColor,
      activeTrackColor: activeTrackColor ?? this.activeTrackColor,
      tickColor: tickColor ?? this.tickColor,
      activeTickColor: activeTickColor ?? this.activeTickColor,
      thumbColor: thumbColor ?? this.thumbColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      valueIndicatorColor: valueIndicatorColor ?? this.valueIndicatorColor,
      valueIndicatorTextColor:
          valueIndicatorTextColor ?? this.valueIndicatorTextColor,
      rangeLabelColor: rangeLabelColor ?? this.rangeLabelColor,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      trackHeight: trackHeight ?? this.trackHeight,
      thumbSize: thumbSize ?? this.thumbSize,
      valueIndicatorTextStyle:
          valueIndicatorTextStyle ?? this.valueIndicatorTextStyle,
      rangeLabelTextStyle: rangeLabelTextStyle ?? this.rangeLabelTextStyle,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoSliderStyle merge(NeoSliderStyle? other) {
    if (other == null) return this;
    return NeoSliderStyle(
      trackColor: trackColor ?? other.trackColor,
      activeTrackColor: activeTrackColor ?? other.activeTrackColor,
      tickColor: tickColor ?? other.tickColor,
      activeTickColor: activeTickColor ?? other.activeTickColor,
      thumbColor: thumbColor ?? other.thumbColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      valueIndicatorColor: valueIndicatorColor ?? other.valueIndicatorColor,
      valueIndicatorTextColor:
          valueIndicatorTextColor ?? other.valueIndicatorTextColor,
      rangeLabelColor: rangeLabelColor ?? other.rangeLabelColor,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      trackHeight: trackHeight ?? other.trackHeight,
      thumbSize: thumbSize ?? other.thumbSize,
      valueIndicatorTextStyle:
          valueIndicatorTextStyle ?? other.valueIndicatorTextStyle,
      rangeLabelTextStyle: rangeLabelTextStyle ?? other.rangeLabelTextStyle,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoSliderStyle? lerp(NeoSliderStyle? a, NeoSliderStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    WidgetStateProperty<T?>? states<T extends Object>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T? Function(T, T, double) f,
    ) => lerpStates(x, y, t, f);
    return NeoSliderStyle(
      trackColor: states(a.trackColor, b.trackColor, Color.lerp),
      activeTrackColor: states(
        a.activeTrackColor,
        b.activeTrackColor,
        Color.lerp,
      ),
      tickColor: states(a.tickColor, b.tickColor, Color.lerp),
      activeTickColor: states(a.activeTickColor, b.activeTickColor, Color.lerp),
      thumbColor: states(a.thumbColor, b.thumbColor, Color.lerp),
      borderColor: states(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: states(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: states(a.shadowOffset, b.shadowOffset, Offset.lerp),
      valueIndicatorColor: both(
        a.valueIndicatorColor,
        b.valueIndicatorColor,
        Color.lerp,
      ),
      valueIndicatorTextColor: both(
        a.valueIndicatorTextColor,
        b.valueIndicatorTextColor,
        Color.lerp,
      ),
      rangeLabelColor: states(a.rangeLabelColor, b.rangeLabelColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      trackHeight: both(a.trackHeight, b.trackHeight, lerpDouble),
      thumbSize: both(a.thumbSize, b.thumbSize, lerpDouble),
      valueIndicatorTextStyle: both(
        a.valueIndicatorTextStyle,
        b.valueIndicatorTextStyle,
        TextStyle.lerp,
      ),
      rangeLabelTextStyle: both(
        a.rangeLabelTextStyle,
        b.rangeLabelTextStyle,
        TextStyle.lerp,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoSliderStyle &&
        other.trackColor == trackColor &&
        other.activeTrackColor == activeTrackColor &&
        other.tickColor == tickColor &&
        other.activeTickColor == activeTickColor &&
        other.thumbColor == thumbColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.valueIndicatorColor == valueIndicatorColor &&
        other.valueIndicatorTextColor == valueIndicatorTextColor &&
        other.rangeLabelColor == rangeLabelColor &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.trackHeight == trackHeight &&
        other.thumbSize == thumbSize &&
        other.valueIndicatorTextStyle == valueIndicatorTextStyle &&
        other.rangeLabelTextStyle == rangeLabelTextStyle;
  }

  @override
  int get hashCode => Object.hash(
    trackColor,
    activeTrackColor,
    tickColor,
    activeTickColor,
    thumbColor,
    borderColor,
    shadowColor,
    shadowOffset,
    valueIndicatorColor,
    valueIndicatorTextColor,
    rangeLabelColor,
    borderWidth,
    radius,
    trackHeight,
    thumbSize,
    valueIndicatorTextStyle,
    rangeLabelTextStyle,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'trackColor',
          trackColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'activeTrackColor',
          activeTrackColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'tickColor',
          tickColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'activeTickColor',
          activeTickColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'thumbColor',
          thumbColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'borderColor',
          borderColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'shadowColor',
          shadowColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Offset?>>(
          'shadowOffset',
          shadowOffset,
          defaultValue: null,
        ),
      )
      ..add(
        ColorProperty(
          'valueIndicatorColor',
          valueIndicatorColor,
          defaultValue: null,
        ),
      )
      ..add(
        ColorProperty(
          'valueIndicatorTextColor',
          valueIndicatorTextColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'rangeLabelColor',
          rangeLabelColor,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(DoubleProperty('trackHeight', trackHeight, defaultValue: null))
      ..add(DoubleProperty('thumbSize', thumbSize, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'valueIndicatorTextStyle',
          valueIndicatorTextStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'rangeLabelTextStyle',
          rangeLabelTextStyle,
          defaultValue: null,
        ),
      );
  }
}
