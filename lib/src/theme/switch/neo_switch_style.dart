import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoSwitch`.
///
/// Every property is optional. A switch resolves each one, for its current
/// [WidgetState]s ([WidgetState.selected] while on, hovered, pressed,
/// disabled...), from the first source that gives a non-null value: the
/// `style` passed to it, `NeoThemeData.switchStyle`, then the built-in
/// defaults derived from `NeoColors` and `NeoMetrics`.
@immutable
class NeoSwitchStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoSwitchStyle({
    this.trackColor,
    this.thumbColor,
    this.markColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.labelColor,
    this.borderWidth,
    this.radius,
    this.width,
    this.height,
    this.gap,
    this.textStyle,
  });

  /// Fill of the track.
  final WidgetStateProperty<Color?>? trackColor;

  /// Fill of the thumb.
  final WidgetStateProperty<Color?>? thumbColor;

  /// Color of the cross (off) and check mark (on) on the thumb.
  final WidgetStateProperty<Color?>? markColor;

  /// Color of the borders of track and thumb.
  final WidgetStateProperty<Color?>? borderColor;

  /// Color of the hard shadow.
  final WidgetStateProperty<Color?>? shadowColor;

  /// Offset of the hard shadow; [Offset.zero] for none.
  final WidgetStateProperty<Offset?>? shadowOffset;

  /// Color of the label.
  final WidgetStateProperty<Color?>? labelColor;

  /// Width of the borders of track and thumb.
  final double? borderWidth;

  /// Corner radius of track and thumb.
  final double? radius;

  /// Width of the track, border included.
  final double? width;

  /// Height of the track, border included; the thumb is a square as high.
  final double? height;

  /// Space between the track and the label.
  final double? gap;

  /// Style of the label; its color is replaced by [labelColor].
  final TextStyle? textStyle;

  /// Returns a copy with the given properties replaced.
  NeoSwitchStyle copyWith({
    WidgetStateProperty<Color?>? trackColor,
    WidgetStateProperty<Color?>? thumbColor,
    WidgetStateProperty<Color?>? markColor,
    WidgetStateProperty<Color?>? borderColor,
    WidgetStateProperty<Color?>? shadowColor,
    WidgetStateProperty<Offset?>? shadowOffset,
    WidgetStateProperty<Color?>? labelColor,
    double? borderWidth,
    double? radius,
    double? width,
    double? height,
    double? gap,
    TextStyle? textStyle,
  }) {
    return NeoSwitchStyle(
      trackColor: trackColor ?? this.trackColor,
      thumbColor: thumbColor ?? this.thumbColor,
      markColor: markColor ?? this.markColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      labelColor: labelColor ?? this.labelColor,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      width: width ?? this.width,
      height: height ?? this.height,
      gap: gap ?? this.gap,
      textStyle: textStyle ?? this.textStyle,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoSwitchStyle merge(NeoSwitchStyle? other) {
    if (other == null) return this;
    return NeoSwitchStyle(
      trackColor: trackColor ?? other.trackColor,
      thumbColor: thumbColor ?? other.thumbColor,
      markColor: markColor ?? other.markColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      labelColor: labelColor ?? other.labelColor,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      width: width ?? other.width,
      height: height ?? other.height,
      gap: gap ?? other.gap,
      textStyle: textStyle ?? other.textStyle,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoSwitchStyle? lerp(NeoSwitchStyle? a, NeoSwitchStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    WidgetStateProperty<T?>? states<T extends Object>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T? Function(T, T, double) f,
    ) => lerpStates(x, y, t, f);
    return NeoSwitchStyle(
      trackColor: states(a.trackColor, b.trackColor, Color.lerp),
      thumbColor: states(a.thumbColor, b.thumbColor, Color.lerp),
      markColor: states(a.markColor, b.markColor, Color.lerp),
      borderColor: states(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: states(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: states(a.shadowOffset, b.shadowOffset, Offset.lerp),
      labelColor: states(a.labelColor, b.labelColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      width: both(a.width, b.width, lerpDouble),
      height: both(a.height, b.height, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoSwitchStyle &&
        other.trackColor == trackColor &&
        other.thumbColor == thumbColor &&
        other.markColor == markColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.labelColor == labelColor &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.width == width &&
        other.height == height &&
        other.gap == gap &&
        other.textStyle == textStyle;
  }

  @override
  int get hashCode => Object.hash(
    trackColor,
    thumbColor,
    markColor,
    borderColor,
    shadowColor,
    shadowOffset,
    labelColor,
    borderWidth,
    radius,
    width,
    height,
    gap,
    textStyle,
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
          'thumbColor',
          thumbColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'markColor',
          markColor,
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
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'labelColor',
          labelColor,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      );
  }
}
